#!/usr/bin/env sh
# SPDX-License-Identifier: CC0-1.0
# Read-only integrity verification for the 1988 Morris Worm archival release.

set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"

cd -- "$REPO_ROOT"

python3 -B - <<'PYEOF'
import hashlib
import json
import os
import re
import struct
import subprocess
import sys

manifest_path = os.path.join("archive", "MANIFEST.json")
sums_path = os.path.join("archive", "SHA256SUMS")

with open(manifest_path, "r", encoding="utf-8") as fh:
    manifest = json.load(fh)

files = manifest["files"]
tar_meta = manifest["source"]["tarball"]
tar_name = tar_meta["name"]

if len(files) != 17:
    sys.exit(f"FAIL: expected 17 baseline files in manifest, found {len(files)}")

# 1. Verify archive/SHA256SUMS matches manifest and disk (17 extracted files + original tarball = 18)
sums_entries = {}
with open(sums_path, "r", encoding="utf-8") as fh:
    for line in fh:
        line = line.strip()
        if not line:
            continue
        digest, name = line.split(None, 1)
        sums_entries[name] = digest

if len(sums_entries) != 18:
    sys.exit(f"FAIL: expected 18 entries in {sums_path}, found {len(sums_entries)}")

all_entries = list(files) + [
    {
        "name": tar_name,
        "size": tar_meta["size"],
        "md5": tar_meta["md5"],
        "sha1": tar_meta["sha1"],
        "sha256": tar_meta["sha256"],
    }
]

for entry in all_entries:
    name = entry["name"]
    if not os.path.isfile(name):
        sys.exit(f"FAIL: missing baseline file: {name}")
    with open(name, "rb") as fh:
        data = fh.read()
    if len(data) != entry["size"]:
        sys.exit(f"FAIL: {name} size {len(data)} != expected {entry['size']}")
    md5 = hashlib.md5(data).hexdigest()
    sha1 = hashlib.sha1(data).hexdigest()
    sha256 = hashlib.sha256(data).hexdigest()
    if md5 != entry["md5"]:
        sys.exit(f"FAIL: {name} MD5 mismatch")
    if sha1 != entry["sha1"]:
        sys.exit(f"FAIL: {name} SHA-1 mismatch")
    if sha256 != entry["sha256"]:
        sys.exit(f"FAIL: {name} SHA-256 mismatch")
    if sums_entries.get(name) != sha256:
        sys.exit(f"FAIL: {name} mismatch in {sums_path}")

print("OK: all 18 baseline files (17 original 1988 files + morris_worm_source_code.tar) match Archive.org size, MD5, SHA-1, and SHA-256.")

# 2. Verify zs(dumb.c) == tmp.c byte-for-byte
with open("dumb.c", "r", encoding="ascii") as fh:
    dumb_src = fh.read()
with open("tmp.c", "r", encoding="ascii") as fh:
    tmp_src = fh.read()

out = []
i = 0
sharp = 0
n = len(dumb_src)
while i < n:
    c = dumb_src[i]
    i += 1
    if c != '"' or sharp:
        out.append(c)
        if c == "#":
            sharp = 1
        elif c == "\n":
            sharp = 0
        continue
    buf = []
    while True:
        c = dumb_src[i]
        i += 1
        if c == "\\":
            c = dumb_src[i]
            i += 1
            if c == '"':
                buf.append('"')
            elif c == "n":
                buf.append("\n")
            else:
                sys.exit(f"FAIL: unexpected escape \\{c} while simulating zs")
        elif c == '"':
            break
        else:
            buf.append(c)
    out.append('XS("' + "".join(f"\\{ord(ch) ^ 0x81:03o}" for ch in buf) + '")')

if "".join(out) != tmp_src:
    sys.exit("FAIL: simulated zs < dumb.c does not match tmp.c")
print("OK: zs < dumb.c reproduces tmp.c byte-for-byte.")

# 3. Verify wds.c decodes to 432 words (aaa..zimmerman)
with open("wds.c", "r", encoding="ascii") as fh:
    wds_src = fh.read()
words = [
    bytes(int(o, 8) & 0x7F for o in re.findall(r"\\([0-7]{3})", m.group(1))).decode("ascii")
    for m in re.finditer(r'"([^"]+)"', wds_src)
]
if len(words) != 432 or words[0] != "aaa" or words[-1] != "zimmerman":
    sys.exit(f"FAIL: wds.c decoded {len(words)} words ({words[0] if words else None}..{words[-1] if words else None})")
print("OK: wds.c decodes to exactly 432 ASCII words (aaa..zimmerman).")

# 4. Verify SunOS mc68020 a.out headers for don.oo, mkwds, zs
expected_bins = {
    "don.oo": (0x02, 0o407, 2324, 5744),
    "mkwds": (0x02, 0o413, 16384, 8192),
    "zs": (0x02, 0o413, 16384, 8192),
}
for bname, (exp_mach, exp_magic, exp_text, exp_data) in expected_bins.items():
    with open(bname, "rb") as fh:
        hdr = struct.unpack(">BBHIIIIIII", fh.read(32))
    mach, magic, text_sz, data_sz = hdr[1], hdr[2], hdr[3], hdr[4]
    if (mach, magic, text_sz, data_sz) != (exp_mach, exp_magic, exp_text, exp_data):
        sys.exit(f"FAIL: {bname} unexpected a.out header {(mach, oct(magic), text_sz, data_sz)}")
print("OK: don.oo (OMAGIC 0407), mkwds (ZMAGIC 0413), and zs (ZMAGIC 0413) SunOS mc68020 headers valid.")

# 5. If inside a Git repo, verify single-commit root baseline across tags, refs/heads/archive, and HEAD
if os.path.isdir(".git"):
    expected_root_names = sorted(e["name"] for e in all_entries)
    head_roots = subprocess.check_output(
        ["git", "rev-list", "--max-parents=0", "HEAD"],
        text=True,
    ).strip().splitlines()
    if len(head_roots) != 1:
        sys.exit(f"FAIL: expected exactly 1 root commit for HEAD, found {head_roots}")
    root_commit = head_roots[0]

    def tree_blobs(ref_spec, paths=None):
        cmd = ["git", "ls-tree", "-r", ref_spec]
        if paths is not None:
            cmd += ["--"] + paths
        rows = subprocess.check_output(cmd, text=True).strip().splitlines()
        blobs = {}
        for row in rows:
            meta, path = row.split("\t", 1)
            blobs[path] = meta.split()[2]
        return blobs

    root_blobs = tree_blobs(root_commit)
    if sorted(root_blobs.keys()) != expected_root_names:
        sys.exit("FAIL: root commit does not contain strictly the 18 unmodified baseline files (17 original files + tarball)")

    head_blobs = tree_blobs("HEAD", expected_root_names)
    if head_blobs != root_blobs:
        sys.exit("FAIL: one or more of the 18 baseline files diverged between the root commit and HEAD")

    for tag in ("archive-org-2026-12-28", "v1988-original"):
        tag_ref = f"refs/tags/{tag}"
        tag_check = subprocess.run(
            ["git", "rev-parse", "--verify", "--quiet", tag_ref],
            capture_output=True,
            text=True,
        )
        if tag_check.returncode == 0:
            tag_commit = subprocess.check_output(
                ["git", "rev-parse", f"{tag_ref}^{{commit}}"],
                text=True,
            ).strip()
            if tag_commit != root_commit:
                sys.exit(f"FAIL: tag {tag} ({tag_commit}) does not point to root commit ({root_commit})")
    print("OK: Git baseline tags (archive-org-2026-12-28, v1988-original) point to the exact 18-file root commit, identical to HEAD.")

    arch_check = subprocess.run(
        ["git", "rev-parse", "--verify", "--quiet", "refs/heads/archive"],
        capture_output=True,
        text=True,
    )
    if arch_check.returncode == 0:
        arch_commit = subprocess.check_output(
            ["git", "rev-parse", "refs/heads/archive"],
            text=True,
        ).strip()
        if arch_commit != root_commit:
            sys.exit(f"FAIL: refs/heads/archive ({arch_commit}) does not match single root commit ({root_commit})")
        arch_count = int(
            subprocess.check_output(
                ["git", "rev-list", "--count", "refs/heads/archive"],
                text=True,
            ).strip()
        )
        if arch_count != 1:
            sys.exit(f"FAIL: expected refs/heads/archive to have exactly 1 commit, found {arch_count}")
        tar_bytes = subprocess.check_output(
            ["git", "cat-file", "blob", f"refs/heads/archive:{tar_name}"]
        )
        if len(tar_bytes) != tar_meta["size"]:
            sys.exit(f"FAIL: {tar_name} on refs/heads/archive size {len(tar_bytes)} != {tar_meta['size']}")
        if hashlib.sha256(tar_bytes).hexdigest() != tar_meta["sha256"]:
            sys.exit(f"FAIL: {tar_name} on refs/heads/archive SHA-256 mismatch")
        if hashlib.sha1(tar_bytes).hexdigest() != tar_meta["sha1"]:
            sys.exit(f"FAIL: {tar_name} on refs/heads/archive SHA-1 mismatch")
        if hashlib.md5(tar_bytes).hexdigest() != tar_meta["md5"]:
            sys.exit(f"FAIL: {tar_name} on refs/heads/archive MD5 mismatch")
        print("OK: Git branch refs/heads/archive is the single 18-file root commit with verified Archive.org tarball.")
PYEOF
