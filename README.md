# Morris Worm Original Source Code (1988) — Historical Archive

> **Historical & Educational Preservation Only.** This repository archives the original 1988 source code and SunOS 3.5 build artifacts of the Morris Internet Worm — **not** the 1988 reverse-engineered binary decompilations (`worm.c`/`hs.c`/`cracksome.c`) circulated for the last 38 years. The original source was publicly released on December 28, 2026 at the 40th Chaos Communication Congress (40C3) and preserved on the Internet Archive.

## Repository Branch Architecture

This repository is intentionally segmented into **two branches** rooted at the exact same immutable 18-file baseline commit (`archive-org-2026-12-28` / `v1988-original`):

| Branch | Purpose | Contents |
|---|---|---|
| **`archive`** | Pure archival preservation (immutable, single root commit) | **Only** the 17 unmodified 1988 primary-source files + the original 153,600-byte Internet Archive tarball (`morris_worm_source_code.tar`). No documentation, scripts, README, or added metadata. |
| **`main`** | Collaborative archival history & research | The 18 immutable baseline artifacts + cryptographic manifests (`archive/`), historical & forensic scholarship (`docs/`), read-only verification tooling (`scripts/`), `README.md`, and [`CONTRIBUTING.md`](CONTRIBUTING.md). |

To inspect or export the pure single-commit archival branch without added documentation:

```sh
git switch archive                  # or: git checkout refs/heads/archive
git archive refs/heads/archive      # exact 18-file baseline (17 original files + morris_worm_source_code.tar)
git archive archive-org-2026-12-28  # identical root commit as refs/heads/archive
```

*(Note: when using `git log` or `git ls-tree` from `main`, qualify the branch as `refs/heads/archive` because `main` also has an `archive/` metadata directory.)*

## Primary Sources & Release Credit

- **Internet Archive Release:** [`morris_worm_source_code_release`](https://archive.org/details/morris_worm_source_code_release) (`malwaremuseum` and `softwarehistory` collections; uploaded and curated by Jason Scott, `jscott@archive.org`, un-darked `2026-12-28 18:51:19 UTC` with curation note `"Revealed at CCC"`).
- **40C3 Presentation:** Sebastian Garcia (`eldraco`, [github.com/eldraco](https://github.com/eldraco/)), *"Hunting for the Worm: The Recovery of the Morris Worm's Original Source Code After 38 Years"*, 40C3 Day 2, Dec 28, 2026, 20:00–21:00 CET ([40C3 Fahrplan `40c3-3056`](https://fahrplan.events.ccc.de/congress/2026/fahrplan/event/40c3-3056-hunting-for-the-worm-the-recovery-of-the-morris-worm-s-original-source-code-after-38-years/)).
- **Recovery Context (40C3):** Sebastian Garcia (`eldraco`) reported recovering a tape source containing the original source code and binaries—including six historical versions of the worm—without disclosing the exact custodian or origin from which that tape was obtained. Recounting the 1988 historical context, the talk noted that Cornell University routinely backed up users' home directories onto tape and that Dean Krafft decrypted Morris's DES-encrypted backup files using Cryptoworkbench via a known-plaintext attack against `#include` headers.

## Archival Documentation (`main`)

- **[`docs/PROVENANCE.md`](docs/PROVENANCE.md)** — Chain of custody, 40C3 recovery notes (strictly separating the undisclosed 2026 tape custodian from 1988 backup context), Internet Archive curation timeline, exact cryptographic hashes for `morris_worm_source_code.tar` and all 17 files, approximate October 1988 Git attribution note, and preservation invariants.
- **[`docs/HISTORY.md`](docs/HISTORY.md)** — Complete 38-year chronology (1988–2026): ARPANET/BSD context, November 2, 1988 MIT launch, MIT/Berkeley/Purdue/Utah reverse-engineering marathon, CERT/CC creation, 1989 Cornell Commission & seminal papers, *United States v. Morris* (928 F.2d 504), 38 years of decompiled reconstructions, and the 40C3 release.
- **[`docs/FORENSIC_ANALYSIS.md`](docs/FORENSIC_ANALYSIS.md)** — File-by-file technical archaeology: `Makefile` `ld -x -r` cross-linking pipeline, SunOS 3.5 mc68020 `a.out` binary & SCCS forensics (`don.oo`, `mkwds`, `zs`), `zs(dumb.c) == tmp.c` proof, 432-word `wds.c` dictionary analysis, `#ifdef DEBUG`/`sun`/`h_addr` matrix, space-less C stylometry (`if(` vs. `if (`), and 14 verified original bugs.
- **[`docs/COMPARISON_WITH_DECOMPILATION.md`](docs/COMPARISON_WITH_DECOMPILATION.md)** — Six quantitative authenticity proofs against the live November 1988 wire capture (`x8113550.c`) and Sun-3 binary (`wormdes.c`), symbol rosetta stone, 38-year revelations, and 10 decompilation errors settled by the authentic source.
- **[`CONTRIBUTING.md`](CONTRIBUTING.md)** — Contribution guide for computer historians, archivists, and security researchers submitting citations, corrections, primary-source links (such as the forthcoming `media.ccc.de` 40C3 recording), or forensic analyses on `main`.

## Immutability & Preservation Invariants

The **17 original 1988 artifacts** and the verbatim **`morris_worm_source_code.tar`** container (153,600 bytes; SHA-256 `eb94231d66da001bab1c43dad5600b778048606fec68aca62aebf01d20a24a8e`) at the repository root are preserved **byte-for-byte identical** across both `archive` and `main`:

- **Single-Commit Baseline (`archive` branch, tags `archive-org-2026-12-28` & `v1988-original`):** All three refs point directly to the exact same root commit containing **only** the 18 unmodified Archive.org release files (17 original 1988 files + `morris_worm_source_code.tar`).
- **Historical Attribution Note:** The baseline commit attributes authorship to **Robert Tappan Morris** with an approximate October 1988 author date (`1988-10-15T12:00:00-0400`). Exact 1988 per-file filesystem timestamps were not preserved in `morris_worm_source_code.tar` (all 17 tar members carry the packaging timestamp `2026-12-24 15:27:34 UTC`), and `don.oo` is a precompiled Sun-3 mc68020 fast-DES `crypt(3)` object file whose original C source was not present in the release directory.
- **Original `Makefile` Preservation Invariant:** The root `Makefile` (`350 bytes`, SHA-256 `052ef3d15038375394aa22aafa2aa33eb245d55676646e4c1f0afadf533599cd`) is an immutable 1988 primary-source artifact and is intentionally never modified. Consequently, no modern `make install` target is added, and these historical artifacts should not be compiled or installed.

## Inventory of the 17 Original Artifacts

| File | Bytes | Type | Role |
|---|---:|---|---|
| `Makefile` | 350 | ASCII makefile | Builds `object.o` (`ld -x -r`) and `dumb`, invoking `zs` on `.c` files |
| `dumb.h` | 1,573 | C header | Core structs (`host`, `myif`, `object`, `up`), `#ifndef DEBUG` `perror` macro |
| `dumb.c` | 2,334 | C source | Entry point (`main`), scheduler (`sched`), XOR decoder (`XS`), `notifyucb` |
| `if.c` | 6,769 | C source | Network interface enumeration (`if_init`), routing (`rt_init`), `find_nearnets`, `a2in` |
| `hosts.c` | 1,481 | C source | Host linked list (`h_addr2host`, `h_name2host`, `h_clean`) |
| `hit.c` | 18,623 | C source | Target selection (`hg`/`ha`/`hl`/`hi`/`hitnet`), `rsh`, `gronk23` (`fingerd`), `gronk24` (`sendmail`), `gronk25` (`rexec`), `waithit` |
| `objects.c` | 1,469 | C source | Multi-architecture `.o` payload store (`loadobject`, self-code `xorbuf`) |
| `other.c` | 2,721 | C source | Localhost TCP `23357` deduplication handshake (`checkother`, `other_doit`) |
| `crack.c` | 4,638 | C source | Staged password cracker (`crack0`–`crack3`), `.forward`/`.rhosts` pivoting |
| `l1.c` | 1,542 | C source | Stage-1 bootstrap vector compiled on remote hosts |
| `wds.c` | 13,566 | C source | Built-in 432-word dictionary (`aaa`–`zimmerman`), high-bit (`0x80`) encoded |
| `mkwds.c` | 240 | C source | Utility generating `wds.c` from stdin (`buf[i] \| 0x80`) |
| `zs.c` | 772 | C source | Preprocessor filter rewriting string literals into `XS("\ooo...")` (`^ 0x81`) |
| `tmp.c` | 2,607 | C source | Leftover build intermediate: exact output of `zs < dumb.c` |
| `don.oo` | 10,248 | SunOS mc68020 OMAGIC `.o` | Precompiled fast DES `crypt(3)` (`_crypt`, `_mungE`, `_compkeys`, `_setupE`, `_des`, `_ipi`) |
| `mkwds` | 32,768 | SunOS mc68020 ZMAGIC bin | Compiled `mkwds.c` (SunOS 3.5 libc SCCS `doprnt.c 1.4 87/07/01 SMI`) |
| `zs` | 32,768 | SunOS mc68020 ZMAGIC bin | Compiled `zs.c` (SunOS 3.5 libc SCCS `doprnt.c 1.4 87/07/01 SMI`) |

## Read-Only Integrity Verification

Run the read-only verification script to check all 18 baseline checksums (17 primary-source files + `morris_worm_source_code.tar`), `zs(dumb.c) == tmp.c`, all 432 decoded `wds.c` entries, SunOS mc68020 `a.out` binary headers, and single-commit `archive` branch / baseline tag immutability:

```sh
./scripts/verify-archive.sh
```

Or verify SHA-256 hashes directly:

```sh
shasum -a 256 -c archive/SHA256SUMS
```

Machine-readable manifests and verbatim Archive.org metadata are archived in [`archive/SHA256SUMS`](archive/SHA256SUMS), [`archive/MANIFEST.json`](archive/MANIFEST.json), and [`archive/morris_worm_source_code_release_meta.xml`](archive/morris_worm_source_code_release_meta.xml).

## Copyright & Archival Notice

The 17 primary-source files from 1988 carry no open-source license in the Internet Archive release and are preserved strictly unmodified for historical, archival, and academic security research. Newly authored archival metadata, documentation, and the read-only verification script (`scripts/verify-archive.sh`) in this repository are dedicated under CC0-1.0 for public historical reference.
