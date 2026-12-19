#!/usr/bin/env python3
"""State-machine simulation for the T2 DFU session ladder.

States: DFU | PWND | PONGO | IBRIDGE | ABSENT | OTHER
After a method: success -> PWND/PONGO; failure -> DFU (continue) or DFU lost.
P(success) per method comes from simulate_t2_priority.py (same Beta model).
P(DFU stays after failure) is the empirical 'DFU survival' observed in logs.
"""
import numpy as np

rng = np.random.default_rng(20261219)
N = 200_000

# (name, p_session_success, p_dfu_survives_after_failure, source)
LADDER = [
    ('palera1n',       0.400, 0.80, 'prior (HoolockLinux guide)'),
    ('achilles',       0.420, 0.97, '0 PWND/15 gate; 30 attempts/session, DFU 유지 관측'),
    ('svc64_original', 0.273, 0.90, 'prior (original T2 payload)'),
    ('gaster_good',    0.223, 0.90, '0 PWND/13 attempts'),
    ('t2fix',          0.222, 0.90, '0 PWND/179 PATCH'),
    ('checkra1n',      0.183, 0.50, '0 PWND/100 Checkmate; 600s 후 8600 관측'),
    ('gaster_main',    0.125, 0.90, 'hang after PATCH'),
]

# --- deterministic state coverage: which states can each step leave? -------
STATE_RULES = {
    'PWND':   '-> post_pwn(): checkm9 t2 run (heap-fix + image4 sigcheck patch)',
    'PONGO':  '-> success (PongoOS 05ac:4141)',
    'DFU':    '-> next method in ladder',
    'IBRIDGE':'-> stop; ask user to re-enter DFU (05ac:8600)',
    'ABSENT': '-> stop; ask user to re-enter DFU',
    'OTHER':  '-> stop; unknown USB state',
}
print('state coverage: 모든 state -> handler 매핑')
for k, v in STATE_RULES.items():
    print('  %-8s %s' % (k, v))

# --- Monte Carlo -----------------------------------------------------------
success = np.zeros(N, bool); lost_at = np.full(N, -1, int); steps = np.zeros(N, int)
for i, (name, p, keep, src) in enumerate(LADDER):
    active = ~success & (lost_at < 0)
    if not active.any(): break
    steps[active] += 1
    u = rng.random(N)
    win = active & (u < p)
    success |= win
    fail = active & ~win
    lost = fail & (rng.random(N) >= keep)
    lost_at[lost] = i

print('\n== Monte-Carlo %d sessions ==' % N)
print('P(success in one DFU session)          : %.1f%%' % (100 * success.mean()))
print('final state distribution (simulated):')
print('  success  : %.1f%%' % (100*success.mean()))
print('  DFU lost : %.1f%%' % (100*(lost_at>=0).mean()))
print('  exhausted: %.1f%%' % (100*(~success & (lost_at<0)).mean()))

# per-step reach / contribution
prev = 1.0
cum = 0.0
for i,(name,p,keep,src) in enumerate(LADDER):
    contrib = prev * p
    cum += contrib
    print('  step %-16s reach=%5.1f%% contrib=%5.1f%% cum=%5.1f%%' %
          (name, 100*prev, 100*contrib, 100*cum))
    prev *= (1-p)*keep
