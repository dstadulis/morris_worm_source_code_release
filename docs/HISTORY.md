# Historical Chronology of the 1988 Morris Worm Source Code (1988–2026)

For 38 years after the evening of November 2, 1988, the history of the Morris Worm—the first self-replicating Internet worm to disrupt global networking and catalyze modern computer security—was written entirely from live captures of its bootstrap loader, captured object files, and reverse-engineered C reconstructions. On December 28, 2026, at the 40th Chaos Communication Congress (40C3), the authentic original source code directory was publicly released for historical preservation via the Internet Archive.

This chronology traces the full archival arc from the late-1988 UNIX/ARPANET ecosystem through the 38-year era of decompilations to the 2026 recovery.

---

## 1. Pre-Incident Context: The 1988 Internet Monoculture

In late 1988, the interconnected Internet (spanning ARPANET, NSFNET, MILNET, and university regional networks) comprised roughly 60,000 hosts. Academic and research networks were heavily concentrated on two UNIX platforms:

- **DEC VAX minicomputers** running 4.2BSD and 4.3BSD UNIX (little-endian VAX ISA).
- **Sun Microsystems Sun-3 workstations** running SunOS 3.x (big-endian Motorola `mc68020` ISA).

Network security on these hosts relied heavily on implicit host-to-host trust and legacy debugging hooks:

- **Trust files:** `/etc/hosts.equiv` and per-user `~/.rhosts` granted passwordless remote execution via `rsh(1)` (`TCP/514`), while `~/.forward` mail-forwarding files exposed cross-host user accounts.
- **World-readable password hashes:** `/etc/passwd` stored 13-character salted DES `crypt(3)` hashes readable by any local user, enabling offline dictionary attacks without root privileges.
- **`sendmail` `DEBUG` command:** Widely shipped BSD `sendmail` configurations left the compile-time `DEBUG` SMTP command enabled on `TCP/25`, allowing remote callers to supply a shell pipeline in `RCPT TO:` and execute arbitrary commands on the mail body.
- **`fingerd` stack buffer overflow:** The 4.3BSD VAX `fingerd` daemon on `TCP/79` read network input with unbounded `gets(3)` into a fixed 512-byte stack buffer, making deterministic stack-frame overwrite possible against standard VAX 4.3BSD binaries.
- **`rexec` (`TCP/512`):** Remote execution accepted plaintext username/password pairs directly over TCP.

---

## 2. Creation and Development (Fall 1988)

The worm was written in Fall 1988 by **Robert Tappan Morris** (born 1965), who had graduated with a B.A. from Harvard University in June 1988 and entered the Computer Science Ph.D. program at **Cornell University** that autumn. Morris was the son of **Robert Morris Sr.**, the Bell Labs cryptographer (who co-authored the landmark 1979 UNIX password security paper with Ken Thompson) and later Chief Scientist at the National Computer Security Center (NSA).

Evidence preserved directly inside the recovered 17-file source directory—together with broader developmental context reported in Sebastian Garcia's 40C3 presentation (per live presentation notes)—confirms how the project was organized and evolved in Fall 1988:

- Morris named the project **`dumb`** (`dumb.h`, `dumb.c`, `Makefile` target `dumb`, runtime cleanup path `/tmp/.dumb`), rather than "worm".
- **Iterative development across six versions:** According to live notes from Garcia's 40C3 presentation of the recovered tape source (whose 2026 custodian was not disclosed), Morris's own backups captured **six versions** of the worm showing its evolution, including an earlier standalone prototype (`fhack.c`) implementing the VAX `fingerd` buffer overflow (NOP sled, VAX shellcode, and call-frame saved-PC overwrite) later integrated into `hit.c` as `gronk23()`.
- **Build pipeline & obfuscation:** The build pipeline (`Makefile`) compiled source modules through a custom 51-line string obfuscator (`zs.c` -> `zs`, XORing string literals with `0x81` via `XS()`), generated a 432-word high-bit-masked password dictionary (`mkwds.c` -> `mkwds` -> `wds.c`), linked a precompiled fast DES `crypt(3)` SunOS `mc68020` object file (`don.oo`), and produced a partially linked relocatable object (`ld -x -r -o object.o $(OBJS)`) designed to be shipped unlinked and linked against `libc.a` on each target machine. In memory, `objects.c` (`xorbuf()`) obfuscated loaded payloads using self-keyed XOR drawn directly from the first 10 bytes of `xorbuf`'s own machine code (`key = (unsigned char *) xorbuf;`).
- **The `don.oo` fast DES module & "second coder" question:** In this 17-file release, `don.oo` is directly verified by its `a.out` header (`machtype=0x2`, OMAGIC `0407`) as a precompiled SunOS `mc68020` (Sun-3) relocatable object with no companion `don.c` source. Per live notes from Garcia's 40C3 talk summarizing the broader six-version recovered tape investigation, a precompiled `don.o` fast DES binary appeared on **October 14, 1988**, and a recovered November 2 `don` source exhibited distinct formatting (`if (x)` with a space after `if`, versus Morris's consistent `if(x)` with no space)—reopening long-standing questions over whether a second programmer authored the fast DES routine.
- **Compilation environment:** The three compiled SunOS `mc68020` binaries recovered alongside the C sources (`don.oo`, `mkwds`, `zs`) carry Sun Microsystems SCCS identifiers dating through `87/07/01` (`doprnt.c 1.4 87/07/01 SMI`), placing compilation on a Sun-3 workstation running SunOS 3.5.
- **Debug instrumentation:** Inline `#ifdef DEBUG` blocks across `dumb.c`, `hit.c`, `if.c`, `crack.c`, `objects.c`, and `other.c` show Morris actively instrumented and tested the program locally before compiling the release build with empty `CFLAGS`.

---

## 3. Launch and Outbreak (November 2, 1988)

On the evening of **Wednesday, November 2, 1988**, between approximately **7:26 p.m. and 8:00 p.m. EST**, Morris logged remotely from Cornell into a machine at the **Massachusetts Institute of Technology (MIT)** (the MIT Artificial Intelligence Laboratory) to launch the worm, attempting to disguise Cornell as the point of origin.

### Why the Worm Overloaded the Internet

Morris designed a local-instance check in [`other.c`](../other.c) (`checkother()` / `other_doit()`) over loopback `127.0.0.1:23357` using magic handshakes `8865431` (`0x00874697`) and `1345688` (`0x00148898`) plus a parity coin flip so two copies on the same host would negotiate for one to set `pleasequit++`. However, three interacting design choices turned the worm into an unintended denial-of-service storm:

1. **The 1-in-7 re-infection bypass:** To prevent defenders from immunizing hosts with a fake listener on port `23357`, `checkother()` skipped the duplicate check whenever `(random() % 7) == 3`—causing roughly 14.3% of arriving copies to persist unconditionally.
2. **Deferred termination (~23-minute death delay):** In [`dumb.c`](../dumb.c) (`sched()`), a copy flagged with `pleasequit` did not exit immediately; it only exited once `pleasequit && nextw > 10`—after completing host discovery, initial exploitation, `crack0()`, `crack1()`, and 11 words of `crack2()`, all while spawning new child processes (`if(fork() > 0) exit(0);`) and propagating outward. As reported from simulations in Sebastian Garcia's 40C3 presentation (per live presentation notes), this deferred exit meant a duplicate worm copy took roughly **23 minutes to die**—far slower than the rate at which newly arriving infections landed on the same host, driving runaway process accumulation and resource exhaustion even beyond the 1-in-7 bypass.
3. **Aggressive multi-vector propagation:** Simultaneous targeting via `rsh`, the VAX 4.3BSD `fingerd` buffer overflow (`gronk23`), `sendmail` `DEBUG` (`gronk24`), and `rexec` (`gronk25`) using passwords cracked with the fast DES routine caused infected machines to accumulate dozens or hundreds of competing `sh`-disguised processes.

Meanwhile, Morris's intended telemetry routine in [`dumb.c`](../dumb.c) (`notifyucb()`, sending 1 byte 1-in-15 times to `128.32.137.13` — `ernie.berkeley.edu` — on port `11357`) failed silently on every host because it called `sendto()` on an unconnected `SOCK_STREAM` socket instead of `SOCK_DGRAM`.

Within hours, an estimated **6,000 computers**—roughly **10% of the entire Internet**—were infected or brought to a crawl, forcing universities, national laboratories (including NASA Ames, Lawrence Livermore, and RAND), and military research networks to sever external links to contain the outbreak.

---

## 4. Emergency Response & Reverse-Engineering Marathon (November 2–5, 1988)

As reports flooded mailing lists (`tcp-ip`, `namedroppers`, `unix-wizards`) overnight on November 2–3, ad-hoc emergency teams formed at **UC Berkeley**, **MIT Project Athena / LCS**, **Purdue University**, **University of Utah**, and **Harvard**:

- **Live specimen capture:** Systems administrators caught the temporary `/usr/tmp/x<rand>.c` bootstrap "grappling hook" (`l1.c`) and the unlinked VAX and Sun-3 `.o` payload binaries (`x<rand>,vax.o`, `x<rand>,sun3.o`) before the worm could `unlink()` them.
- **Anonymous remediation message:** Realizing the worm had spiraled out of control, Morris contacted friends (including Andrew Sudduth at Harvard) in the early morning of November 3 to post an anonymous apology and stop-gap mitigation instructions (`mkdir /usr/tmp/sh` or patching `sendmail` / `fingerd`), though congested mail queues delayed delivery until fixes were already circulating.
- **Overnight decompilation:** At MIT (Mark Eichin, Jon Rochlis, Theodore Ts'o, Jeffrey Schiller, and colleagues), UC Berkeley (Keith Bostic, Mike Karels, Phil Lapsley, et al.), Purdue (Eugene Spafford), and Utah (Donn Seeley), engineers worked around the clock from November 3 to November 5 to disassemble and reverse-compile the stripped VAX and Sun-3 object binaries back into readable C. By November 4–5, patches for `sendmail` and `fingerd` were distributed worldwide, and analysts confirmed the worm contained no destructive disk-wiping payload.
- **Identification of the author:** On November 4–5, *The New York Times* (John Markoff) identified Robert Tappan Morris as the worm's creator after friends and colleagues relayed his involvement.

---

## 5. Institutional, Academic, and Legal Aftermath (1988–1991)

The Morris Worm permanently reshaped computer security governance, academic research, and federal cybercrime law:

- **Creation of CERT/CC (November 1988):** Within weeks of the incident, DARPA funded the **Computer Emergency Response Team Coordination Center (CERT/CC)** at Carnegie Mellon University's Software Engineering Institute to provide permanent incident coordination across the Internet.
- **Foundational Technical Analyses (1988–1989):**
  - **Eugene H. Spafford** (Purdue University), *"The Internet Worm Program: An Analysis"*, Technical Report CSD-TR-823 (November 1988; published in *ACM SIGCOMM Computer Communication Review*, January 1989, and *Computers & Security*, 1989).
  - **Donn Seeley** (University of Utah), *"A Tour of the Worm"*, *Proceedings of the USENIX Winter 1989 Technical Conference* (February 1989), followed by *"Password Cracking: A Game of Wits"*, *Communications of the ACM*, Vol. 32, No. 6, pp. 700–703 (June 1989), analyzing the worm's fast DES `crypt(3)` algorithm alongside Matt Bishop's work.
  - **Mark W. Eichin & Jon A. Rochlis** (MIT), *"With Microscope and Tweezers: An Analysis of the Internet Virus of November 1988"*, *Proceedings of the IEEE Symposium on Security and Privacy* (May 1989).
- **The Cornell Commission Report (April 1989):** Cornell University's internal investigative commission (Ted Eisenberg, David Gries, Juris Hartmanis, Don Holcomb, M. Stuart Lynn, and Thomas Santoro) published *"The Computer Worm"* (summarized in *Communications of the ACM*, June 1989). The commission concluded that Morris acted alone without malicious intent to destroy data, characterizing the episode as "unfocused intellectual meandering" and "a juvenile act that ignored the clear potential consequences," and suspended him from Cornell.
- **Criminal Prosecution — *United States v. Morris* (1989–1991):**
  - **July 26, 1989:** A federal grand jury in Syracuse, New York, indicted Morris under the Computer Fraud and Abuse Act of 1986 (CFAA), 18 U.S.C. § 1030(a)(5)(A).
  - **January 22, 1990:** A federal jury convicted Morris, making him the **first person convicted by a jury under the CFAA**.
  - **May 4, 1990:** U.S. District Judge Howard G. Munson sentenced Morris to three years of probation, 400 hours of community service, a $10,050 fine, and supervision costs (no prison term).
  - **March 7, 1991:** The U.S. Court of Appeals for the Second Circuit affirmed the conviction in ***United States v. Morris*, 928 F.2d 504 (2d Cir. 1991)** (certiorari denied by the U.S. Supreme Court in October 1991), establishing the enduring precedent that the CFAA's "intentionally accesses ... without authorization" element did not require proof of intent to cause the resulting damage.

Morris subsequently co-founded Viaweb (1995, with Paul Graham and Trevor Blackwell; acquired by Yahoo! in 1998), completed his Ph.D. at Harvard (1999), became a tenured professor of computer science at MIT CSAIL, and co-founded Y Combinator (2005).

---

## 6. The 38-Year Era Without Original Source Code (1988–2026)

For nearly four decades following the outbreak, the authentic original source code written by Robert Morris remained unpublished and unavailable to the public or the broader security research community:

- **Decompiled C reconstructions:** Researchers, educators, and online archives relied almost exclusively on reverse-engineered C reconstructions produced during the November 1988 response—most notably the widely circulated "Dover" / Harris-ATD decompilation (`worm.c`, `net.c`, `hs.c`, `cracksome.c`, `stubs.c`, `wormdes.c`, plus the live wire-captured bootstrap loader `x8113550.c`, later mirrored on GitHub in repositories such as `arialdomartini/morris-worm`).
- **Physical museum artifacts:** A 3.5-inch floppy disk containing a copy of Morris Worm code artifacts donated by Paul Graham entered the permanent collection of the **Computer History Museum** (Mountain View, California) and was exhibited publicly (including at Boston's Museum of Science), but the original source tree was not publicly distributed online.
- **Persistent historical blind spots:** Because decompilations reconstructed stripped object code without comments, build scripts, or original filenames, generations of security literature lacked answers to basic archival questions: what Morris originally named the project (`dumb`), how he obfuscated string literals (`zs.c` rather than Berkeley `xstr`), how he built the multi-architecture `.o` payloads (`Makefile` `ld -x -r`), how he compiled the 432-word list (`mkwds.c`), what `#ifdef DEBUG` diagnostics and comments he wrote, and why the fast DES module (`don.oo`) appeared as a precompiled binary.

---

## 7. Recovery and Public Release at 40C3 (December 2026)

Thirty-eight years after the November 1988 incident, the original source directory was recovered and released publicly:

- **Archival recovery from an undisclosed tape source (and 1988 backup context):** As recounted in Sebastian Garcia's 40C3 presentation (per live attendee notes; official `media.ccc.de` video link pending publication), earlier attempts to obtain complete original binaries ran into dead ends such as VAX `gcore` dumps (which omit executable text segments). Recounting the 1988 historical context, Garcia noted that Cornell University routinely backed up users' home directories onto tape and that **Dean Krafft** decrypted Morris's DES-encrypted backup files using **Cryptoworkbench** via a **known-plaintext attack** targeting standard C `#include` header text—exposing programs, articles, letters, and **six versions** of the worm from Morris's own backups. For the 2026 release, Garcia reported locating a **tape source** containing the original source code and binaries, **without disclosing the exact custodian or origin from which that tape was obtained**.
- **December 24, 2026 (`15:27:34 UTC`):** The 17 primary-source files selected for public archival release were packaged into the release directory.
- **December 27, 2026 (`03:43:32 UTC`):** Archivist **Jason Scott** (`jscott@archive.org`) uploaded the item [`morris_worm_source_code_release`](https://archive.org/details/morris_worm_source_code_release) to the Internet Archive (`malwaremuseum` and `softwarehistory` collections) in dark/embargoed state pending the conference presentation, adding `morris_worm_source_code.tar` later that day (`16:51:19 UTC`).
- **December 28, 2026 (`18:51:19 UTC` / `19:51:19 CET`):** Nine minutes before the talk began, Jason Scott un-darked the Internet Archive item with the curation log entry `"Revealed at CCC"`.
- **December 28, 2026 (`20:00–21:00 CET`):** At the **40th Chaos Communication Congress (40C3)** in Hamburg, cybersecurity researcher **Sebastian Garcia (`eldraco`)**, founder of the Stratosphere Laboratory at the Czech Technical University in Prague, delivered [*Hunting for the Worm: The Recovery of the Morris Worm's Original Source Code After 38 Years*](https://fahrplan.events.ccc.de/congress/2026/fahrplan/event/40c3-3056-hunting-for-the-worm-the-recovery-of-the-morris-worm-s-original-source-code-after-38-years/), recounting the hunt and tape recovery (without disclosing the tape's custodian), presenting stylometric findings on `don.o` and simulation findings on the ~23-minute duplicate-worm exit delay, and unveiling the authentic 17-file source release to the public.

---

## 8. Primary Sources & Archival References

1. **Internet Archive Release (Primary Artifact Source):** Robert Tappan Morris, *Morris Worm Source Code*, curated by Jason Scott (`jscott@archive.org`), Internet Archive, `https://archive.org/details/morris_worm_source_code_release` (un-darked December 28, 2026).
2. **40C3 Presentation Record:** Sebastian Garcia (`eldraco`), *"Hunting for the Worm: The Recovery of the Morris Worm's Original Source Code After 38 Years"*, 40th Chaos Communication Congress (40C3), December 28, 2026, `https://fahrplan.events.ccc.de/congress/2026/fahrplan/event/40c3-3056-hunting-for-the-worm-the-recovery-of-the-morris-worm-s-original-source-code-after-38-years/` (researcher profile: `https://github.com/eldraco/`; official `media.ccc.de` recording URL pending publication; presentation findings cited above reflect live attendee notes).
3. **Purdue Technical Analysis:** Eugene H. Spafford, *"The Internet Worm Program: An Analysis"*, Purdue Technical Report CSD-TR-823 (November 1988); *ACM SIGCOMM Computer Communication Review*, Vol. 19, No. 1, pp. 17–57 (January 1989).
4. **MIT Technical Analysis:** Mark W. Eichin & Jon A. Rochlis, *"With Microscope and Tweezers: An Analysis of the Internet Virus of November 1988"*, *Proceedings of the 1989 IEEE Symposium on Security and Privacy*, pp. 326–343 (May 1989).
5. **Utah Technical & Cryptographic Analysis:** Donn Seeley, *"A Tour of the Worm"*, *Proceedings of the USENIX Winter 1989 Technical Conference*, pp. 287–304 (February 1989); Donn Seeley, *"Password Cracking: A Game of Wits"*, *Communications of the ACM*, Vol. 32, No. 6, pp. 700–703 (June 1989).
6. **Cornell Investigative Report:** Ted Eisenberg, David Gries, Juris Hartmanis, Don Holcomb, M. Stuart Lynn, & Thomas Santoro, *"The Computer Worm: A Report to the Provost of Cornell University on an Investigation Conducted by the Commission of Preliminary Enquiry"* (April 1989); reprinted as *"The Cornell Commission: On Morris and the Worm"*, *Communications of the ACM*, Vol. 32, No. 6, pp. 706–709 (June 1989).
7. **Appellate Legal Decision:** *United States v. Morris*, 928 F.2d 504 (2d Cir. March 7, 1991), cert. denied, 502 U.S. 817 (1991).
8. **1988 Decompilation Reference:** Historical reverse-engineered reconstruction (`worm.c`, `net.c`, `hs.c`, `cracksome.c`, `stubs.c`, `wormdes.c`, `x8113550.c`), mirrored at `https://github.com/arialdomartini/morris-worm`.
