# Morris Worm Original Source Code (1988) — Historical Archive

> **Historical & Educational Preservation Only.** This repository archives the original 1988 source code and SunOS 3.5 build artifacts of the Morris Internet Worm — **not** the 1988 reverse-engineered binary decompilations (`worm.c`/`hs.c`/`cracksome.c`) circulated for the last 38 years. The original source was publicly released on December 28, 2026 at the 40th Chaos Communication Congress (40C3) and preserved on the Internet Archive.

## Primary Sources & Release Credit

- **Internet Archive Item:** [`morris_worm_source_code_release`](https://archive.org/details/morris_worm_source_code_release) (`malwaremuseum` and `softwarehistory` collections; curated by Jason Scott, `jscott@archive.org`, un-darked `2026-12-28 18:51:19 UTC` with note `"Revealed at CCC"`).
- **40C3 Presentation:** Sebastian Garcia (`eldraco`, [github.com/eldraco](https://github.com/eldraco/)), *"Hunting for the Worm: The Recovery of the Morris Worm's Original Source Code After 38 Years"*, 40C3 Day 2, Dec 28, 2026 ([40C3 Fahrplan](https://fahrplan.events.ccc.de/congress/2026/fahrplan/event/40c3-3056-hunting-for-the-worm-the-recovery-of-the-morris-worm-s-original-source-code-after-38-years/)).

## Immutability & Git History

The **17 original 1988 artifacts** and the verbatim **`morris_worm_source_code.tar`** container (153,600 bytes; SHA-256 `eb94231d66da001bab1c43dad5600b778048606fec68aca62aebf01d20a24a8e`) at the repository root are preserved **byte-for-byte identical** to the Internet Archive release:

- **Single-Commit Baseline (`archive` branch, tags `archive-org-2026-12-28` & `v1988-original`):** All three refs point directly to the root commit containing **only** the 18 unmodified Archive.org release artifacts (the 17 original 1988 files + `morris_worm_source_code.tar`).
- **Historical Attribution Note:** The baseline commit attributes authorship to **Robert Tappan Morris** with an approximate October 1988 author date (`1988-10-15T12:00:00-0400`). Exact 1988 per-file filesystem timestamps were not preserved in the released `morris_worm_source_code.tar` (all 17 tar members carry the packaging timestamp `2026-12-24 15:27:34 UTC`), and `don.oo` is a precompiled Sun-3 mc68020 fast-DES `crypt(3)` object file whose original C source was not present in the release.
- **Original `Makefile` Preservation Invariant:** The root `Makefile` (`350 bytes`, SHA-256 `052ef3d15038375394aa22aafa2aa33eb245d55676646e4c1f0afadf533599cd`) is an immutable 1988 primary-source artifact and is intentionally never modified (consequently, no modern `make install` target is added, nor should historical malware binaries be compiled or installed).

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

## Checksum Verification

Verify all 18 unmodified baseline files (17 extracted 1988 files + `morris_worm_source_code.tar`) against the Archive.org release:

```sh
shasum -a 256 -c archive/SHA256SUMS
```

Full cryptographic checksums and Archive.org metadata are archived in [`archive/SHA256SUMS`](archive/SHA256SUMS), [`archive/MANIFEST.json`](archive/MANIFEST.json), and [`archive/morris_worm_source_code_release_meta.xml`](archive/morris_worm_source_code_release_meta.xml).

## Copyright & Archival Notice

The 17 primary-source files from 1988 carry no open-source license in the Internet Archive release and are preserved strictly unmodified for historical, archival, and academic security research. Newly authored archival metadata and documentation in this repository are provided under CC0-1.0 for public historical reference.
