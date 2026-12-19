#!/usr/bin/env python3
"""Monte-Carlo (Beta-binomial) priority model for T2 checkm8 attempts.
Unit = one DFU session.  p(per attempt) ~ Beta(alpha, beta).
 - tried method: Jeffreys prior Beta(0.5,0.5) + observed 0 PWND / N attempts reaching the furthest gate
 - untried: judgement prior (documented-working 2/3 / theoretical 1.5/4)
 - n = attempts actually possible in one DFU session (from our logs)
 P(success in a session) = E[1-(1-p)^n], 200k samples.
"""
import numpy as np
rng = np.random.default_rng(20261219); N = 200_000

# (name, alpha, beta, n_per_session, basis)
S = [
 ("Achilles -s 반복",        0.5,  15.5,  30, "0 PWND / 15 Exploit succeeded (33 attempts, 21min); 30 attempts/session"),
 ("palera1n 2.4 -l -p -k Pongo.bin", 2.0, 3.0, 1, "untried; HoolockLinux T2 guide: palera1n -lp -k Pongo.bin boots PongoOS"),
 ("svc64 원조 T2 payload",    1.5,   4.0,   1, "untried; original e482231 T2 config (disable_wxn, +0x2000000 callbacks)"),
 ("gaster t2fix (PATCH loop)", 0.5, 179.5, 117, "0 PWND / 179 PATCH (117 in 240s + 62 in 120s)"),
 ("gaster good commit (7ffffff236)", 0.5, 15.5, 10, "0 PWND / 13 attempts (10 IOKit + 3 libusb)"),
 ("checkra1n 0.12.4",        0.5, 100.5,  50, "0 PWND / 100 Checkmate (71 in 180s + 29 in 600s)"),
 ("gaster main (unfixed)",   0.5,   3.5,   1, "0 PWND / 3 sessions, hangs after PATCH (#53)"),
]
rows=[]
for name,a,b,n,basis in S:
    p=rng.beta(a,b,N); ok=1.0-(1.0-p)**n
    rows.append((name,a,b,n,ok.mean(),np.percentile(ok,5),np.percentile(ok,95),basis))

print(f"{'rank':>4} {'method':34} {'n/session':>9} {'P(1 session)':>12} {'5%':>6} {'95%':>6}")
for i,(name,a,b,n,m,lo,hi,basis) in enumerate(sorted(rows,key=lambda r:-r[4]),1):
    print(f"{i:4} {name:34} {n:9} {m*100:11.1f}% {lo*100:5.1f}% {hi*100:5.1f}%   {basis}")
print("\nExcluded from ranking:")
print(" ipwndfu8012 async: 0/5 on the cancel gate -> never reached payload; cannot be scored as a PWND method.")
print(" checkra1n 0.11.0: SIGSEGV 2/2 at 'Stalled input endpoint' -> deterministic crash.")
print("\nOne-attempt probability (before multiplying by attempts):")
for name,a,b,n,m,lo,hi,basis in sorted(rows,key=lambda r:-r[4]):
    print(f" {name:34} mean p={a/(a+b)*100:5.1f}%")
