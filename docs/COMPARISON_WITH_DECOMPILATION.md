# Comparative Lineage: Original 1988 Source vs. 1988–2026 Decompiled Reconstructions

For 38 years following the November 2, 1988 Internet Worm outbreak, researchers and historians had no access to Robert Tappan Morris's original source tree. All public study relied on three foundational 1988–1989 analyses—Eugene H. Spafford (*The Internet Worm Program: An Analysis*), Mark W. Eichin & Jon A. Rochlis (*With Microscope and Tweezers*), and Donn Seeley (*A Tour of the Worm* / *Password Cracking: A Game of Wits*)—and on the widely circulated 1988 reverse-engineered C reconstruction (the "Dover" / MIT / Harris-ATD decompilation archived on GitHub as `arialdomartini/morris-worm`: `worm.h`, `worm.c`, `net.c`, `hs.c`, `cracksome.c`, `stubs.c`, `wormdes.c`, `x8113550.c`, and `makefile`).

This document presents a ground-truth, byte- and line-level comparison between the **17 authentic recovered artifacts** in this repository and those 1988–2026 decompiled reconstructions.

---

## 1. Six Quantitative Authenticity Proofs

Comparing the recovered 1988 artifacts directly against live November 1988 wire captures and binary disassemblies yields six independent mathematical proofs that this release is the authentic source tree from which the November 2, 1988 worm binaries were built:

### Proof 1 — `l1.c` vs. Live November 1988 Wire Capture (`x8113550.c`)
- Diffing [`l1.c`](../l1.c) (99 lines, 1,542 bytes) against `x8113550.c` (100 lines, 1,550 bytes—the raw C bootstrap file captured off the wire from an infected victim in November 1988) shows **100% byte-for-byte identity across all 99 lines**.
- The sole 8-byte difference is the single appended trailing line `int zz;\n`, which [`hit.c:314`](../hit.c) (`interstart()`) explicitly writes after transmitting `l1.c` so the remote `sed '/int zz;/q'` command terminates reading from stdin.

### Proof 2 — `don.oo` `.text` Function Offsets vs. Live Sun-3 Binary (`wormdes.c`)
- In the 1988 Sun-3 binary disassembly (`wormdes.c`), the fast-DES functions were recorded at exact link addresses `0x68f8` (`crypt`), `0x6b2a` (`mungE`), and `0x6c04` (`compkeys`).
- Computing their relative offsets from `crypt` (`0x68f8`) matches the symbol table of [`don.oo`](../don.oo) **to the exact byte**:

| Symbol | Live Sun-3 Binary (`wormdes.c`) | Delta from `crypt` | [`don.oo`](../don.oo) Symbol Offset | Exact Match |
|---|---:|---:|---:|:---:|
| `_crypt` | `0x68f8` | `+0x0000` | `0x0000` | Yes (0 B delta) |
| `_mungE` | `0x6b2a` | `+0x0232` | `0x0232` | Yes (0 B delta) |
| `_compkeys` | `0x6c04` | `+0x030c` | `0x030c` | Yes (0 B delta) |
| `_setupE` | (`0x6d72`) | `+0x047a` | `0x047a` | Yes (unreferenced in both) |
| `_des` | (`0x6ec6`) | `+0x05ce` | `0x05ce` | Yes |
| `_ipi` | (`0x70da`) | `+0x07e2` | `0x07e2` | Yes |

### Proof 3 — `don.oo` Initialized DES Tables vs. `wormdes.c`
- Extracting all 1,408 big-endian `uint32` words across `ip_L0`–`ip_Lf`, `ip_H0`–`ip_Hf`, `ipi_L0`–`ipi_Le`, `ipi_H1`–`ipi_Hf`, `SP0`–`SP7`, `PC1`, and `PC2` (`0x0984`–`0x1f83`, 5,632 bytes) from [`don.oo`](../don.oo) and comparing them against the 1,408 `uint32` constants reconstructed in `wormdes.c` yields **1,408 / 1,408 exact matches (0 mismatches)**, along with identical 48-byte `_e2` and 64-byte `_shift` tables.

### Proof 4 — `hit.c:gronk23` VAX 4.3BSD Stack-Frame Constants & `fhcode[]`
- [`hit.c:673-684,730-740`](../hit.c) defines `#define LINE 0x7fffe8d0`, `#define NNOP 400`, `#define PC (512 + 16)`, and computes:
  - `*(int *)(hackbuf+PC) = LINE + (NNOP/2 + NNOP/4)` → `0x7fffe8d0 + 300 = 0x7fffe9fc`
  - `*(int *)(hackbuf+PC-4) = 0x7fffe8a8`
  - `*(int *)(hackbuf+PC-8) = 0x7fffe8bc`
  - `*(int *)(hackbuf+PC-12) = 0x28000000`
  - `*(int *)(hackbuf+PC+4) = 0x0001c020`
- All five 32-bit stack-frame constants and all 28 bytes of the VAX `fhcode[]` shellcode match the decompiled `hs.c:try_finger` bit-for-bit.

### Proof 5 — Network Ports & Protocol Magic Numbers
- [`dumb.c:147-148`](../dumb.c): `128.32.137.13` port `11357` (`0x2c5d` = `REPORT_PORT` in `worm.h`).
- [`other.c:4,32,44,134,144`](../other.c): `127.0.0.1` port `23357` (`0x5b3d` in `hs.c`), magic constants `1345688` (`0x00148898` = `MAGIC_1`) and `8865431` (`0x00874697` = `MAGIC_2`) match bit-for-bit.

### Proof 6 — Built-in 432-Word Dictionary (`wds.c`)
- Decoding [`wds.c`](../wds.c) (`& 0x7f`) yields **exactly 432 words**, matching the canonical 432-word count documented independently by Spafford (1988) and Eichin & Rochlis (1989).

---

## 2. File & Identifier Rosetta Stone

Because the deployed worm binaries were partially stripped (`ld -x -r` in [`Makefile`](../Makefile))—preserving global symbols while stripping all `static` function names, local variable names, filenames, macros, and comments—1988 reverse-engineers had to invent names for files and `static` routines. The recovered source supplies the true original names:

### Source File Mapping

| Original 1988 File | 1988 Decompilation (`arialdomartini/morris-worm`) | Notes |
|---|---|---|
| [`Makefile`](../Makefile) | `makefile` (reconstructed) | Original builds 9 `.o` files + `object.o` (`ld -x -r`) + `dumb` |
| [`dumb.h`](../dumb.h) | `worm.h` | True project name was `dumb` |
| [`dumb.c`](../dumb.c) | `worm.c` | Main entry, `sched()`, `XS()`, `notifyucb()` |
| [`if.c`](../if.c) | `net.c` (partial stub) | Full `if_init`, `rt_init`, `find_nearnets`, `getaddrs`, `a2in` |
| [`hosts.c`](../hosts.c) | `stubs.c` + top of `hs.c` | `h_addr2host`, `h_name2host`, `h_addaddr`, `h_addname`, `h_clean` |
| [`hit.c`](../hit.c) | `hs.c` (first ~80%) | All attack & propagation logic |
| [`objects.c`](../objects.c) | `hs.c` (embedded) | `loadobject`, `getobjectbyname`, `xorbuf` |
| [`other.c`](../other.c) | `hs.c` (embedded) | `checkother`, `other_sleep`, `other_doit`, `xread` |
| [`crack.c`](../crack.c) | `cracksome.c` | Password cracking phases `crack0`–`crack3` |
| [`wds.c`](../wds.c) | `cracksome.c` (inlined `wds[]`) | Separate file generated by `mkwds`, compiled without `zs` |
| [`don.oo`](../don.oo) | `stubs.c` (stub) / `wormdes.c` (Sun-3 decomp) | Precompiled Sun-3 fast-DES object; no `don.c` present |
| [`l1.c`](../l1.c) | `x8113550.c` | Byte-for-byte identical minus wire-appended `int zz;` |
| [`zs.c`](../zs.c), [`zs`](../zs), [`tmp.c`](../tmp.c) | *(unknown; guessed as Berkeley `xstr`)* | Bespoke 51-line string obfuscator + build leftover |
| [`mkwds.c`](../mkwds.c), [`mkwds`](../mkwds) | *(unknown)* | 18-line dictionary encoder (`\| 0x80`) |

### Function & Struct Identifier Mapping

| Original Identifier (File) | 1988 Decompilation Name | Spafford / Eichin-Rochlis Name |
|---|---|---|
| `sched()` (`dumb.c`) | `mainloop()` | `doit()` |
| `notifyucb()` (`dumb.c`) | `report_breakin()` | `send_message()` |
| `find_nearnets()` (`if.c`) | `rt_init_plus_544()` | `rt_init` helper |
| `struct host` / `struct myif` / `struct up` (`dumb.h`) | `struct hst` / `struct ifses` / `struct usr` | host / interface / user structs |
| `hitnet()` (`hit.c`) | `hi_84()` | `hitnet` / net scanner |
| `isunix()` (`hit.c`) | `command_port_p()` | `rsh` port-514 probe |
| `isup()` (`hit.c`) | `try_telnet_p()` | `telnet` port-23 probe |
| `hit()` (`hit.c`) | `try_rsh_and_mail()` | `hit` / `attack_host` |
| `interstart()` (`hit.c`) | `talk_to_sh()` | `send_vector` / interactive loader |
| `xstart()` (`hit.c`) | `compile_slave()` | `sendmail` payload writer |
| `omsg()` (`hit.c`) | `send_text()` | string writer |
| `rsh()` (`hit.c`) | `fork_rsh()` | `rsh` spawner |
| `gotshell()` (`hit.c`) | `test_connection()` | echo handshake |
| `expect()` (`hit.c`) | `wait_for()` | line matcher |
| `readline()` (`hit.c`) | `x488e()` | timed line reader |
| `getword()` (`hit.c`) | `movstr()` | unreferenced tokenizer |
| `gronk23()` (`hit.c`) | `try_finger()` | `fingerd` exploit |
| `swapl()` (`hit.c`) | `byte_swap()` | 32-bit endian swapper |
| `gronk24()` (`hit.c`) | `try_mail()` | `sendmail` `DEBUG` exploit |
| `resp24()` (`hit.c`) | `x50bc()` | SMTP response reader |
| `gronk25()` (`hit.c`) | `x538e()` | `rexec` (port 512) login |
| `other_doit()` (`other.c`) | `answer_other()` | loopback listener handler |
| `crack0`–`crack3()` (`crack.c`) | `strat_0`, `strat_1`, `try_words`, `dict_words` | phases 0–3 |
| `try()` / `hituser()` (`crack.c`) | `try_passwd()` / `attack_user()` | password tester / `.forward`+`.rhosts` attacker |

---

## 3. Major Historical Revelations (New After 38 Years)

1. **True project name (`dumb`)**: The 1988 decompilers noticed `unlink("/tmp/.dumb")` in `worm.c` (and even mis-transcribed it as `"/tmp/.dump"` in `hs.c`), without knowing why. [`Makefile`](../Makefile), [`dumb.h`](../dumb.h), and [`dumb.c`](../dumb.c) prove Morris literally named the project and executable **`dumb`**.
2. **Disproving the 38-year Berkeley `xstr` hypothesis**: `hs.c` explicitly speculated: *"The person that wrote the program probably used the Berkeley 'xstr' program to extract and encypher the strings."* The release disproves this: Morris wrote a custom 51-line C source filter, [`zs.c`](../zs.c), wired into `Makefile`'s `.c.o` rule to transform string literals into `XS("\ooo...")` via `tmp.c`.
3. **True modular layout (9 `.o` files, not 5)**: `net.c` claimed *"This is the second of five source files linked together."* [`Makefile`](../Makefile) establishes there were **9 object files** (`dumb.o`, `if.o`, `hosts.o`, `hit.o`, `objects.o`, `other.o`, `crack.o`, `don.o`, `wds.o`) partially linked with `ld -x -r -o object.o`.
4. **Precompiled `don.oo` without source & stylometric "second coder" evidence**: Rather than compiling a `don.c` alongside the worm modules, [`Makefile`](../Makefile) copies a precompiled Sun-3 mc68020 object (`cp don.oo don.o`, verified directly via `a_machtype = 0x02`, `OMAGIC = 0407`). In Sebastian Garcia's 40C3 analysis of the wider six-version recovered tape archive (whose 2026 custodian was not disclosed), a precompiled `don.o` fast-DES binary first appeared on October 14, 1988, and a recovered November 2 `don` source file wrote `if (x)` with a space—contrasting sharply with the **480 / 480 (100.0%) strictly space-less** control-flow style (`if(` 274/0, `for(` 73/0, `while(` 22/0, `switch(` 1/0, `return(` 110/0) measured directly across all 10 hand-written Morris `.c` files in this release.
5. **The `#ifndef DEBUG` `perror(s) 1` macro**: Explains the mysterious empty `if (...) ;` statements (`worm.c` lines 46 & 153, `hs.c` line 183) where reverse-engineers guessed `#define error()`. In production builds (`CFLAGS =`), `perror(...)` simply expanded to `1`.
6. **Rich `#ifdef DEBUG` test harness**: 23 `#ifdef DEBUG` blocks across 7 files reveal how Morris interactively debugged the worm on `stderr` (printing cracked `username password` pairs, gateway lists, `gronk23`/`gronk24` outcomes, and `checkother` coin-flip decisions) before stripping them for release.
7. **The `a2in()` mystery solved**: `worm.h` puzzled over `struct bar {int baz;}; /* Only used for a2in(). Why? I don't know. */`. [`if.c:324-331`](../if.c) shows it simply returns a `struct in_addr` by value so `inet_ntoa(a2in(addr))` compiles cleanly on 4.3BSD/SunOS 3.x.
8. **Unimplemented feature clue (`aliases`) & exploit evolution (`fhack.c` → `hit.c`)**: [`dumb.h:31`](../dumb.h) comments `#define HF_INTERESTING 0x8 /* mentioned in .forward or aliases */`, revealing an intended mail-aliases host-harvesting source never coded into `crack0()`. Meanwhile, [`hit.c:660-684`](../hit.c) preserves the original VAX assembly comment and `fhcode[]` shellcode—evolved, per Garcia's 40C3 presentation of the six-version recovered tape archive, from an earlier standalone `fhack.c` buffer-overflow prototype.
9. **Root cause of the Internet outage (`~23 min` death delay)**: While 1988 reports often blamed the `1/7` bypass in `other.c` alone, combining [`other.c:11,64-73`](../other.c) with [`dumb.c:109`](../dumb.c) (`if(pleasequit && nextw > 10) exit(0);`) shows why even *losing* duplicates lingered: Garcia's 40C3 simulation demonstrated that a duplicate instance took **~23 minutes to reach `nextw > 10` and exit**, allowing new arrivals to outpace dying copies.
10. **Candid engineering commentary**: Morris's 36 inline comments reveal a rushed, pragmatic prototype—from *"moderate portability, maybe. the idea is that all are shipped over to a new system, and hopefully one will work"* (`objects.c`) to *"which is sort of bad because we would like to be able to tell whether non-tcp gateways are up"* (`hit.c`) and *"what's really needed is adjacent nets..."* (`if.c`).

---

## 4. Decompilation Errors in `arialdomartini/morris-worm` Definitively Settled

The widely cited 1988 Dover / Harris-ATD C reconstruction (`arialdomartini/morris-worm`) was assembled under extreme time pressure during the November 1988 emergency. Side-by-side verification against the authentic source identifies **10 significant decompilation errors** in that reconstruction:

| # | Decompiled File | Decompilation Error | Authentic 1988 Original Source |
|---:|---|---|---|
| 1 | `cracksome.c` | Only **421 words** in `wds[]`—all **11 three-letter words** (`aaa`, `ama`, `bob`, `cat`, `dog`, `fun`, `gnu`, `lee`, `pam`, `sal`, `zap`) were omitted (consistent with `strings` default minimum length of 4) | [`wds.c`](../wds.c) contains all **432 words** (matching Spafford 1988 & Eichin/Rochlis 1989) |
| 2 | `worm.c` | `if (pleasequit && nextw > 0) exit(0);` | [`dumb.c:109`](../dumb.c): `if(pleasequit && nextw > 10) exit(0);` (confirmed by Spafford & Eichin/Rochlis) |
| 3 | `worm.c` | Placed first `cracksome(); other_sleep(30);` *outside* `while (1)` | [`dumb.c:91-94`](../dumb.c): `cracksome(); other_sleep(30); cracksome();` are all *inside* `while(1)` |
| 4 | `cracksome.c` | `dict_words()` checked `if (x27f30 != NULL)` (inverted—would never open `/usr/dict/words`) | [`crack.c:269`](../crack.c): `if(fp == 0)` |
| 5 | `cracksome.c` | `strat_0()` checked `if (strlen(host->hostname) > 11)` (wrong variable) and unconditionally copied `"x"` to `user->passwd` | [`crack.c:90-96`](../crack.c): checks `strlen(pw->pw_name) > 11`, copies `pw->pw_passwd` if `strlen == 13`, else `"x"` |
| 6 | `hs.c` | `hi_84()` inverted host flag checks (`if (host == NULL \|\| (host->flag & 0x02) == 0) continue;`), garbled `permute` args (`3*sizeof(netaddrs[0])` and `netaddrs` instead of `hnos+6`), and used `0x0000ffff` instead of `0xffffff` | [`hit.c:96-123`](../hit.c): Class A check `hostmask == 0xffffff`; Class B/C shuffles `permute(hnos, 12, ...)` then `permute(hnos+6, nh-6, ...)`; skips `if(h && (h->h_flags & HF_STARTED))` or `HF_HITFAILED` |
| 7 | `hs.c` | `waithit()` installed `signal(SIGPIPE, justreturn)` and `quit:` closed `l24` (byte count) instead of the listening socket | [`hit.c:390,470-472`](../hit.c): `signal(SIGALRM, justreturn)` and `close(s); close(fd);` |
| 8 | `hs.c` | `x488e()` swapped `timeout.tv_usec = maxtime; timeout.tv_sec = 0;` and returned `i > 0 && l8 > 0` | [`hit.c:624-637`](../hit.c): `tv.tv_sec = tmo; tv.tv_usec = 0;` and `return(i > 0 \|\| nread > 0);` |
| 9 | `hs.c` | `try_finger()` string constant overran the 28-byte VAX shellcode by 12 bytes (`\344\371\344\342\241\256\343\350\357\256\362\351` = XOR `0x81` of `"exec /bin/sh"` sitting adjacent in `.data`!) | [`hit.c:678-684`](../hit.c): `fhcode[]` is cleanly 28 bytes |
| 10 | `hs.c`, `net.c`, `stubs.c` | `try_mail()` inverted `if (i < 6) return 0;` and sent `"data\n"` twice; `net.c` (`if_init`, `rt_init`, `find_nearnets`, `getaddrs`), `stubs.c` (`crypt`, `h_addr2host`, `h_name2host`), and `hs.c` (`x50bc` / `resp24`) were left incomplete stubs | All routines are complete and unambiguous in [`hit.c`](../hit.c), [`if.c`](../if.c), [`hosts.c`](../hosts.c), and [`don.oo`](../don.oo) |

---

## 5. Famous Bugs Confirmed Authentic in Robert Morris's Original Code

Conversely, the recovered source proves that virtually all of the worm's notorious logic defects documented in 1988 were **genuinely written by Robert Morris** rather than artifacts of disassembly:

- **`notifyucb()` TCP `sendto()` bug** ([`dumb.c:150-154`](../dumb.c)) — confirmed identical in `worm.c`.
- **Unupdated `lastclean` timer** ([`dumb.c:106-107`](../dumb.c)) — confirmed identical in `worm.c`.
- **`checkother()` 1-in-7 bypass + `pleasequit++` fallthrough into `gronk:` bind** ([`other.c:11,64-73`](../other.c)) — confirmed identical in `hs.c`.
- **`crack0()` invalid `fscanf(fp, "%.100s", buf)`** ([`crack.c:33`](../crack.c)) — confirmed identical in `cracksome.c`.
- **`crack1()` unincremented loop counter `n < 50`** ([`crack.c:119-121`](../crack.c)) — confirmed identical in `cracksome.c`.
- **`hituser()` misplaced `buf` argument (`h_name2host(p, 1, buf); hu1(up, h);`)** ([`crack.c:210-211`](../crack.c)) — confirmed identical in `cracksome.c`, where the 1988 decompiler famously commented: *"Here there appears to be a bug!!! It works correctly by coincidence of pushing things on the stack."*
- **`hitnet()` aborting on own interface net (neutralizing `hl()`)** ([`hit.c:52,89-91`](../hit.c)) — confirmed identical in `hs.c`.
- **`readline()` returning `i > 0 || nread > 0` with uninitialized `nread`** ([`hit.c:618,637`](../hit.c)) — confirmed identical in `hs.c` (`x488e` with uninitialized `l8`).
- **`gronk24()` leftover `i = random() & 0xffffff` and unused `i, i` in `sprintf`** ([`hit.c:852-855`](../hit.c)) — confirmed identical in `hs.c`.
- **`xorbuf()` using its own machine code as a 10-byte XOR key** ([`objects.c:84`](../objects.c)) — confirmed identical in `hs.c`.
- **`don.oo` unreferenced `_setupE` function** ([`don.oo`](../don.oo) `0x047a`) — confirmed identical in `wormdes.c` and Spafford (1988).
