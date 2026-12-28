# Contributing to the 1988 Morris Worm Archival History

Contributions from computer historians, digital archivists, systems archaeologists, and security researchers are welcome on the **`main`** branch. This repository exists to preserve the authentic 1988 Morris Worm source release without alteration while building an accurate, verifiable, and openly cited historical record around it.

---

## 1. Two-Branch Architecture & Immutability Rules

This repository intentionally separates raw primary-source preservation from collaborative historical scholarship across two branches:

| Branch | Purpose | Contribution Policy |
| --- | --- | --- |
| **`archive`** | Pure primary-source preservation (single root commit, tagged `archive-org-2026-12-28` and `v1988-original`) containing **only** the 17 unmodified 1988 files and the verbatim Internet Archive tarball (`morris_worm_source_code.tar`, 153,600 bytes, SHA-256 `eb94231d66da001bab1c43dad5600b778048606fec68aca62aebf01d20a24a8e`). | **Strictly immutable.** Do not open pull requests against `archive` or propose rewriting its root commit or baseline tags (`archive-org-2026-12-28`, `v1988-original`). |
| **`main`** | Collaborative archival history, provenance manifests, forensic analyses, and read-only verification tooling stacked directly on top of the 18-file root commit. | **Open for pull requests** targeting `docs/`, `archive/`, `scripts/`, `README.md`, and `CONTRIBUTING.md`. |

### Non-Negotiable Primary-Source Invariant

The **18 baseline Archive.org files** at the repository root—the 17 original 1988 files (`Makefile`, `crack.c`, `don.oo`, `dumb.c`, `dumb.h`, `hit.c`, `hosts.c`, `if.c`, `l1.c`, `mkwds`, `mkwds.c`, `objects.c`, `other.c`, `tmp.c`, `wds.c`, `zs`, and `zs.c`) plus `morris_worm_source_code.tar`—are **strictly read-only historical specimens**:

- **Never** modify, reformat, patch, fix bugs in, delete, change line endings of, or prepend license/SPDX headers to any of the 18 baseline files.
- **Never** modify the root `Makefile` or add build/install targets (such as `make install`).
- **Never** submit patches intended to port, modernize, compile, or execute the 1988 worm on contemporary systems.

Any pull request that modifies even a single byte of any of the 18 baseline artifacts will be declined.

---

## 2. Welcome Contributions on `main`

We especially encourage well-sourced contributions in the following areas:

1. **Official 40C3 Recordings, Slides & Follow-Up Publications**
   - Adding verified `media.ccc.de` video URLs, published slide decks, transcripts, or official papers from Sebastian Garcia (`eldraco`) and the Stratosphere Laboratory once released, replacing interim "pending publication" notes in [`docs/PROVENANCE.md`](docs/PROVENANCE.md) and [`docs/HISTORY.md`](docs/HISTORY.md).
2. **Six-Version Developmental & Recovery Research**
   - Cited updates documenting the broader six-version evolution summarized at 40C3 (for example, earlier standalone `fhack.c` details, verified per-version dates or tape custodian provenance if later disclosed by the recovery researchers, or primary details of Dean Krafft's 1988 Cryptoworkbench known-plaintext decryption of Morris's DES-encrypted backups).
3. **Binary Archaeology, SunOS 3.5 / 4.3BSD ABI Notes & `don.oo` Stylometry**
   - Non-destructive disassembly commentary, VAX 4.3BSD / Sun-3 SunOS 3.5 architectural notes, and cited scholarship investigating the precompiled fast-DES `crypt(3)` object (`don.oo`), the October 14, 1988 `don.o` timeline, and the `if(x)` vs. `if (x)` stylometric evidence in [`docs/FORENSIC_ANALYSIS.md`](docs/FORENSIC_ANALYSIS.md).
4. **Cross-Checks Against Contemporary 1988–1991 Primary Sources**
   - Verified citations and errata cross-referencing Spafford (1988/1989), Eichin & Rochlis (1989), Seeley (1989), the Cornell Commission Report (1989), *United States v. Morris* (928 F.2d 504, 1991), museum holdings (such as the Computer History Museum artifacts), and historical decompilations in [`docs/COMPARISON_WITH_DECOMPILATION.md`](docs/COMPARISON_WITH_DECOMPILATION.md).
5. **Archival Verification & Link Longevity**
   - Improvements to read-only checks in [`scripts/verify-archive.sh`](scripts/verify-archive.sh), machine-readable metadata in [`archive/MANIFEST.json`](archive/MANIFEST.json), and permanent archival citations (Internet Archive, DOI, conference proceedings, or Wayback snapshots).

---

## 3. Scholarly & Evidentiary Standards

- **Separate Direct Observation from External Reports:** Clearly distinguish facts verified directly from the 17 files and `morris_worm_source_code.tar` (such as cryptographic digests, SunOS `mc68020` `a.out` headers, SCCS stamps, `zs(dumb.c) == tmp.c`, and exact code counts) from context drawn from conference presentations, attendee notes, or secondary literature.
- **Cite Primary Sources:** Back historical claims with verifiable references (URLs, bibliographic citations, archival identifiers, or reproducible read-only verification commands). Do not present speculation as established fact.
- **Preserve Honest Attribution & Timestamps:** Do not fabricate 1988 filesystem timestamps or rewrite the immutable baseline tags. If authoritative per-file 1988 metadata from the recovered tape archive is later published, document it cleanly in [`docs/PROVENANCE.md`](docs/PROVENANCE.md) and [`archive/MANIFEST.json`](archive/MANIFEST.json) with full citation.

---

## 4. Pull Request Checklist

Before opening a pull request against `main`, please verify all of the following locally:

1. **Run the read-only integrity check** from the repository root and confirm it exits `0`:
   ```sh
   ./scripts/verify-archive.sh
   ```
   This verifies all 18 baseline artifacts (17 primary files + `morris_worm_source_code.tar`) against [`archive/SHA256SUMS`](archive/SHA256SUMS) and [`archive/MANIFEST.json`](archive/MANIFEST.json), checks `zs(dumb.c) == tmp.c`, verifies the 432 decoded dictionary words in `wds.c`, validates the three SunOS `mc68020` `a.out` binary headers, and confirms single-commit `archive` branch and baseline tag immutability.
2. **Confirm zero mutation of the 18 baseline files:**
   ```sh
   shasum -a 256 -c archive/SHA256SUMS
   ```
3. **Keep commits atomic and self-contained:**
   - Avoid forward references to files introduced only in later commits so every commit remains cleanly auditable in isolation.
   - Verify all relative Markdown links resolve to existing files in the repository.
4. **Scrub local workstation artifacts and PII:**
   - Ensure no local home paths, personal hostnames, editor swap files, or untracked build artifacts appear in committed files or commit messages.

---

## 5. Safety & Licensing

- **Safety:** All analysis and verification tooling in this repository must remain strictly read-only and non-executable with respect to the 1988 worm code. Do not include weaponized scripts, exploit harnesses, or instructions for running the worm against live networks.
- **Licensing:** The 17 original 1988 artifacts carry no open-source license in the Internet Archive release and remain preserved strictly unmodified for historical and educational study. By submitting original archival documentation, metadata, or read-only verification tooling to `main`, you agree to dedicate your contributions under **CC0-1.0** for open public historical reference (with quoted primary-source excerpts clearly attributed to their original authors).
