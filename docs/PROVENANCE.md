# Archival Provenance & Chain of Custody

This document records the archival origin, chain of custody, cryptographic integrity manifests, and repository preservation invariants for the 17 primary-source files of the 1988 Morris Worm ("Internet Worm") preserved in this repository.

## 1. Primary Release Source

| Field | Value |
| --- | --- |
| **Internet Archive Item** | [`morris_worm_source_code_release`](https://archive.org/details/morris_worm_source_code_release) |
| **Title** | Morris Worm Source Code |
| **Attributed Creator** | Robert Tappan Morris (1988) |
| **Internet Archive Collections** | `malwaremuseum`, `softwarehistory` |
| **Media Type** | `software` |
| **Uploader / Curator** | Jason Scott (`jscott@archive.org`), Internet Archive |
| **Upload Timestamp (`addeddate` / `publicdate`)** | `2026-12-27 03:43:32 UTC` (staged dark prior to disclosure) |
| **Public Un-Dark Timestamp (`curation`)** | `2026-12-28 18:51:19 UTC` — `[curator]Jason Scott[/curator][date]20261228185119[/date][state]un-dark[/state][comment]Revealed at CCC[/comment]` |
| **Public Release Venue** | 40th Chaos Communication Congress (40C3), Hamburg — Day 2, `2026-12-28`, `20:00–21:00 CET` (`19:00–20:00 UTC`), Track: Science, Hall: `distribute` |
| **40C3 Presentation** | [*Hunting for the Worm: The Recovery of the Morris Worm's Original Source Code After 38 Years*](https://fahrplan.events.ccc.de/congress/2026/fahrplan/event/40c3-3056-hunting-for-the-worm-the-recovery-of-the-morris-worm-s-original-source-code-after-38-years/) |
| **Lead Researcher / Speaker** | Sebastian Garcia ([`eldraco`](https://github.com/eldraco/)), Stratosphere Laboratory, Czech Technical University in Prague |

The raw Internet Archive XML metadata record retrieved directly from `https://archive.org/download/morris_worm_source_code_release/morris_worm_source_code_release_meta.xml` is preserved verbatim in [`archive/morris_worm_source_code_release_meta.xml`](../archive/morris_worm_source_code_release_meta.xml). Machine-readable checksums and metadata are recorded in [`archive/SHA256SUMS`](../archive/SHA256SUMS) and [`archive/MANIFEST.json`](../archive/MANIFEST.json).

### Recovery Provenance Reported at 40C3

As presented by Sebastian Garcia (`eldraco`) at 40C3 (per live presentation notes; official `media.ccc.de` recording URL pending publication):

- **Limits of earlier binary artifacts:** Earlier attempts to recover complete original artifacts from 1988 host dumps encountered technical obstacles such as VAX `gcore` dumps, which omit the executable text segment.
- **1988 historical backup & decryption context:** In recounting how Morris's files originally existed on backup media in 1988, the talk noted that Cornell University routinely backed up users' home directories onto tape, and that **Dean Krafft** decrypted Morris's DES-encrypted backup files using **Cryptoworkbench** via a **known-plaintext attack** exploiting standard C `#include` header text—exposing programs, articles, letters, and **six distinct versions** of the worm preserved from Morris's own backups.
- **Undisclosed 2026 tape custodian:** Sebastian Garcia reported locating a **tape source** containing the original source code and binaries for the 2026 recovery, **without disclosing the exact custodian or origin from which that tape was obtained**. This provenance record therefore does not assert that Cornell University supplied or disclosed the recovered tape.
- **Scope of this Internet Archive release:** The 17-file set published in `morris_worm_source_code_release` represents the released source directory from that recovery; the broader six-version developmental archive (including earlier standalone modules such as `fhack.c` and version-by-version findings) was summarized in Garcia's 40C3 talk.

## 2. Tarball Container Provenance (`morris_worm_source_code.tar`)

In addition to the 17 loose files hosted on the Internet Archive item, the release includes a canonical POSIX/GNU `tar` bundle containing all 17 primary-source artifacts under a single `morris_worm_source_code/` directory:

| Property | Value |
| --- | --- |
| **Archive Filename** | `morris_worm_source_code.tar` |
| **Download URL** | `https://archive.org/download/morris_worm_source_code_release/morris_worm_source_code.tar` |
| **Size** | `153,600` bytes |
| **Format** | GNU `tar` (`ustar  \0`), 18 entries (1 directory + 17 regular files) |
| **SHA-256** | `eb94231d66da001bab1c43dad5600b778048606fec68aca62aebf01d20a24a8e` |
| **SHA-1** | `7136df8a5719c696c5be6eb419471e7729b7161e` |
| **MD5** | `837df0339b4244b3cb8a1570e46d19ba` |
| **CRC32** | `303b8401` |
| **Directory Entry** | `morris_worm_source_code/` — mode `0755`, `uid=0 (root)`, `gid=0 (root)`, `mtime=1798390279` (`2026-12-27 16:51:19 UTC`) |
| **Member Entries (all 17 files)** | mode `0644`, `uid=501`, `gid=50 (staff)`, `mtime=1798126054` (`2026-12-24 15:27:34 UTC`) |

> **Timestamp Integrity Note:** Every member inside `morris_worm_source_code.tar` carries the packaging timestamp `2026-12-24 15:27:34 UTC` rather than original 1988 Unix filesystem `mtime` values. Original per-file 1988 modification dates were not preserved in the distributed tarball and are therefore not fabricated anywhere in this repository.

## 3. Complete Cryptographic Inventory of the 17 Primary Artifacts

All 17 files at the repository root (total payload: `134,469` bytes across 14 ASCII text files and 3 SunOS `mc68020` `a.out` binary files) are byte-for-byte identical to both the loose files and the contents of `morris_worm_source_code.tar` published on Internet Archive.

| File | Bytes | Lines | File Type (`file(1)`) | SHA-256 | SHA-1 | MD5 | CRC32 |
| --- | ---: | ---: | --- | --- | --- | --- | --- |
| [`Makefile`](../Makefile) | 350 | 23 | `makefile script text, ASCII text` | `052ef3d15038375394aa22aafa2aa33eb245d55676646e4c1f0afadf533599cd` | `b76cea05d47dbf705a8318b3c2af199350ec75de` | `cb69b6d02a39f40bf0e5738cc75d0b34` | `c2881ec4` |
| [`crack.c`](../crack.c) | 4,638 | 288 | `c program text, ASCII text` | `7cb94508265304d3dca6912b908fc564e558fe76186b0bb93067dda1b78f69b9` | `4ce1477e1b3d1ad1c9041094050ac129a37d3f6f` | `29f2999af8b8cde7e85a84a27b62320f` | `4b2da2c5` |
| [`don.oo`](../don.oo) | 10,248 | — | `a.out SunOS mc68020 executable not stripped` (OMAGIC `0407`) | `bf093a1cdda9f63500032d0c97c37ff1af3b1c72bd9381294b2ec75f3bbbf1e5` | `8c31020edd371b71261223822fa57bdcfdeb2bcf` | `6c56ee011022a762c7a82aa78a911b43` | `ef028359` |
| [`dumb.c`](../dumb.c) | 2,334 | 157 | `c program text, ASCII text` | `e58b03426a4ee1e5e615300b14abb9ee604df82a8a56fbf691c2f28bb4cfeb05` | `6d3ed0bf3b10ba87b5feaf502fc850eae2d0ee12` | `ecb75a23d0cbc9d6012395bb632f6f33` | `1251a509` |
| [`dumb.h`](../dumb.h) | 1,573 | 81 | `c program text, ASCII text` | `613224d5f831579bf3d58da3f250d35b88e67eacb3673f140a6f5b3d159b4e06` | `a71f739355321d8e9df3f24a6f7901469a3be96c` | `bf79163786b752d56065123cc1787617` | `5f9bd3a6` |
| [`hit.c`](../hit.c) | 18,623 | 1,031 | `c program text, ASCII text` | `8e9c9c3ad5bf891a17b88e665905030686b35712135817de4ef9d334dfe917ac` | `542148336fbc8bf6849907f625880144ee281fe3` | `55cede1964faec51e0a5f5922590b110` | `26302d56` |
| [`hosts.c`](../hosts.c) | 1,481 | 104 | `c program text, ASCII text` | `6909a218a7238472c6b6efeb4a02b6647a3cf17a29b6c360cd851f61fb34ca9d` | `46e4e82558f0a6a4d5fa9053cfcf093222c8e432` | `462ab3c3885a9ec6eb78eb847ae209f4` | `f5d0b308` |
| [`if.c`](../if.c) | 6,769 | 331 | `c program text, ASCII text` | `33a0716e39f1316e0e86ed6112ab8d6569c1e27f2d575e55d2539ab43fba3591` | `dacdf2e96ff85a70f93566651b39e4cc0c293a88` | `43daa62fe6a63a63b902de50d1889ce0` | `8d1c7ce1` |
| [`l1.c`](../l1.c) | 1,542 | 99 | `c program text, ASCII text` | `a9d613f5c7899fc14d08dc12723c75bed7587669f3874b27a6dde95277d61279` | `cbd7b9bb6cff3c8ce0fe728edbe671b0b22ad279` | `e49ac1f680ad385b48bda4dabbc594c5` | `b6f38c99` |
| [`mkwds`](../mkwds) | 32,768 | — | `a.out SunOS mc68020 demand paged executable not stripped` (ZMAGIC `0413`) | `1cc62a018b7153d327437efc300bd0896b378728b579b818c7ab9ff92f06a9e5` | `020b15fa092570d7e26fdc11c63656ae8a15c466` | `5036fb6204132d7416f8f21ef52b4dd8` | `037dd000` |
| [`mkwds.c`](../mkwds.c) | 240 | 18 | `c program text, ASCII text` | `80bcdc18b34e5f80e053e8d44aa84fb6a9a70bc272d603edcce9277ebfac4b19` | `898da7043b8329e8ff55a3fea13dc7c770aae73f` | `8b79a59b443561378ddde85bbce91c42` | `c834df52` |
| [`objects.c`](../objects.c) | 1,469 | 90 | `c program text, ASCII text` | `d127816a33d71bd5bb71a582120a67dd8b2b5eb67c15ce31caf9930f58a91e2b` | `3e04ae40bdb8b5ca475316fe4ecdf0dc0768c1ca` | `1995f53c30d3fad519d7258fd4c8fcf1` | `1216e959` |
| [`other.c`](../other.c) | 2,721 | 197 | `c program text, ASCII text` | `fb8ab3a2212120d9397c19f70eeacad504789d1f4d1aef732c0d363b979e28ca` | `d67a55187d43cfd6452fe5f96104459a7cd49dee` | `a257f3ed00a366b242830be6b1ca31b4` | `e7d60f8a` |
| [`tmp.c`](../tmp.c) | 2,607 | 157 | `c program text, ASCII text` | `b73c1f2de02a0cda7e4a5c1d8ee2c20934a89b3e2a64cea8c85987c3ae71d8a3` | `70f12786ff77ba99ba268dad3677a801db1a5dc0` | `966cafedb011b312242663341055f21f` | `54aff42a` |
| [`wds.c`](../wds.c) | 13,566 | 435 | `ASCII text` (C array of 432 bit-7-encoded words) | `9f0f1bdd81a80718031406ce55e07180d015346eb0287d259b639841613f0d50` | `68ed78fdc12526642c536426c46d40ea7619e84e` | `3494debc9bda98836dd4a0525503feec` | `d00eadca` |
| [`zs`](../zs) | 32,768 | — | `a.out SunOS mc68020 demand paged executable not stripped` (ZMAGIC `0413`) | `438c4a8b2844e974cf2fe9bafa42ed4a8d6644c39cbff1ce3b3eb011cbf68bff` | `e36797b0bae17ecb24d41493931d1e57db8768c3` | `13a94ee999c2c0e9f3c3656e0f9cc733` | `b843b9ab` |
| [`zs.c`](../zs.c) | 772 | 51 | `c program text, ASCII text` | `b5249af7a4ff836ab363fab19f1c43443e0d391b164c45ef931960c77aabbdd1` | `c9bbca0ded96b6d886299fdc7356db4d11445d08` | `fc46e41f1f892b20ca4c5426df6505ac` | `15b90f2a` |

### Manual Cryptographic Verification

From the repository root, anyone can independently verify all 18 baseline artifacts (the 17 extracted 1988 files plus `morris_worm_source_code.tar`) against the recorded SHA-256 checksums without executing or compiling any binary:

```sh
shasum -a 256 -c archive/SHA256SUMS
```

On GNU/Linux systems:

```sh
sha256sum -c archive/SHA256SUMS
```

## 4. Git History Structure & Historical Attribution Policy

This repository constructs a clean, auditable Git lineage around the 2026 Internet Archive release without mutating the 1988 files:

1. **Immutable Baseline Commit (`archive` branch, tagged `archive-org-2026-12-28` / `v1988-original`):**
   - Contains **exclusively** the 18 unmodified Archive.org release artifacts—the 17 original 1988 files plus the verbatim `morris_worm_source_code.tar` container—with zero added documentation, scripts, or modified bytes.
   - Branch `archive` points directly to this single root commit (zero extra commits). Checking out or exporting `refs/heads/archive`, `archive-org-2026-12-28`, or `v1988-original` (`git archive archive-org-2026-12-28`) reproduces the exact 18-file Archive.org release bit-for-bit.
   - **Author attribution:** Set to `Robert Tappan Morris <rtm@users.noreply.github.com>` with an approximate authoring date of `1988-10-15T12:00:00-0400` (mid-October 1988, EDT). This date is a **transparent historical approximation** reflecting the Fall 1988 development window prior to the November 2, 1988 launch, because `morris_worm_source_code.tar` did not preserve original 1988 filesystem timestamps.
   - **Committer timestamp:** Set to `2026-12-28T18:51:19Z`, matching the exact UTC curation timestamp when Jason Scott un-darked `morris_worm_source_code_release` on the Internet Archive for the 40C3 presentation.
   - **Distinct Provenance Caveat for `don.oo`:** While the Internet Archive item lists Robert Tappan Morris as creator of the release as a whole, [`Makefile`](../Makefile) links [`don.oo`](../don.oo) as a precompiled SunOS `mc68020` relocatable object (`machtype=0x2`, OMAGIC `0407`, copied via `cp don.oo don.o`) with no corresponding `don.c` source file in this 17-file directory. `don.oo` implements a fast table-driven DES `crypt(3)` routine (containing `_crypt`, `_mungE`, `_compkeys`, `_setupE`, `_des`, `_ipi`). According to live notes from Sebastian Garcia's 40C3 presentation summarizing the broader six-version recovered tape investigation (whose 2026 custodian was not disclosed), a precompiled `don.o` fast DES binary first appeared on **October 14, 1988**, and a recovered `don` source file from November 2 exhibited a distinct coding style (`if (x)` with a space after `if`, contrasting with Morris's consistent `if(x)` style without a space), raising "second coder" authorship questions for that module. Attribution of the baseline commit to Robert Tappan Morris reflects the Archive.org item metadata and overall assembly of the worm codebase, without asserting sole authorship of `don.oo`.
2. **Subsequent Archival Commits (`main` branch):**
   - Branch `main` descends directly from the 18-file baseline commit; all provenance manifests, historical documentation, and archival tooling live in separate directories (`archive/`, `docs/`, `scripts/`) and never alter or remove any of the 18 root baseline artifacts.

## 5. Archival Preservation, Copyright & Safety Invariants

- **Strict Immutability of Primary Sources:** None of the 17 files from 1988 (`Makefile`, `*.c`, `*.h`, `don.oo`, `mkwds`, `zs`) are modified, reformatted, annotated with license headers, or patched. `core.autocrlf` is disabled so line endings remain exact.
- **No `make install` Target (Archival Invariant):** The root [`Makefile`](../Makefile) is one of the 17 immutable 1988 primary-source artifacts (`350` bytes, SHA-256 `052ef3d15038375394aa22aafa2aa33eb245d55676646e4c1f0afadf533599cd`). Modifying it to add modern install targets would corrupt a primary historical artifact, and historical self-replicating worm code must never be packaged or installed as host software.
- **Copyright & Licensing Status:** The Internet Archive release `morris_worm_source_code_release` does not attach an open-source license to the 1988 source files or binaries. This repository makes no claim of ownership or license grant over the 17 historical artifacts; they are mirrored unmodified strictly for historical preservation, digital archaeology, and cybersecurity education.
- **Safety Notice:** Although the 1988 exploits target obsolete 4.2/4.3BSD VAX and SunOS 3.x Sun-3 daemons (`fingerd`, `sendmail` `DEBUG`, `rsh`/`rexec`, DES `crypt(3)`), the repository contains authentic historical worm source code and binaries. Treat all 17 primary artifacts as read-only historical specimens and never compile or execute them outside isolated, air-gapped historical emulation environments.
