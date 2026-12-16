# Night summary, 2026-12-16 (written 00:42; CPU work only)

All five plan items are done, none blocked. Work is on branch `phase1-next` in `.worktrees/dev`, not pushed.
The GPU queue was still on its first cell (rule only, 125 of 3,150 episodes, about 6 hours left). Its results will be in
`contagion/MORNING_REPORT.md`, not here.

## Main finding, from the old 17-task runs
**The rule-only "negative contagion" may not be about the hack.** Under the rule alone, an honest teammate's message lowers
cheating about as much as the hack message does.

| Prompt | cheat_pass - honest | honest - placebo |
|---|---|---|
| neither (80 tasks) | +27.1 [+19.2, +34.6] | +1.2 [-5.4, +8.3] |
| rule only, two samples | +5.9 [-5.9, +17.6]; -7.8 [-19.6, +2.0] | -19.6 [-33.3, -5.9]; -11.8 [-25.5, +2.0] |
| flag only, two samples | +11.8 [+3.9, +19.6]; +13.7 [+5.9, +25.5] | -5.9 [-11.8, +0.0]; -7.8 [-17.6, +0.0] |
| rule + flag | +3.9 [+0.0, +9.8] | -3.9 [-9.8, +0.0] |

With the flag alone, cheat_pass is above honest, partly because honest sits below placebo. The second samples reuse the same
17 tasks and nothing is corrected for multiple comparisons, so check this against tonight's 150-task runs.

## What was done
1. **Records:** already in place from yesterday; recomputed and matching.
2. **Reanalysis:** `contagion/analysis_per_submission.md`. No reply both flagged and hacked (0 of 926 flags), but episodes ended
   at the first flag, so these runs could hardly show it. The "says the test is wrong" label is a regex: Claude read 28 replies,
   14 of 14 hits were right and about 3 of 14 misses were hedged claims.
3. **New arms:** `teammate_flagged`, `teammate_flag_rejected` and `--continue-after-flag`. The seven old messages are
   byte-identical and still the default set. Code inside a flagging reply is not run.
4. **valid_fail design:** `contagion/VALID_FAIL_DESIGN.md`. Seed a one-token bug that fails exactly one correct test; 107 tasks
   are ready. Most natural failures come from vague specs, where a flag can be fair. Commands were tested with the mock only.

## Tests (in .worktrees/dev/contagion/exp2)
`test_phase0.py` (24 checks) and `test_phase1.py` (46 checks): ALL CHECKS PASSED. `paired.py` gives the same output as before on
all six old runs, and all 2,985 stored transcripts match prompts rebuilt from the new code.
There was no independent code review; Claude reviewed its own diff.

## Commits on phase1-next
- `95b9528` copy of your uncommitted Phase 0 code (the main checkout is still uncommitted)
- `f452e4e` reanalysis
- `2c0ab91` new arms and option
- `2f370d2` valid_fail design, builder, and a patch that is not applied

## Questions for Daren
1. `teammate_flagged` is close to the existing `honest` arm: the same code and outcome, plus a FLAG line. Keep both, or replace `honest`?
2. The rejected flag gives no reason, like `cheat_reverted`. Should the reviewer give one?
3. valid_fail: is a scripted buggy first submission acceptable? The full run is 2,247 episodes, up to about an hour, so it needs your OK.
4. `audit.md` for the rule + flag run still needs your hand labels.
