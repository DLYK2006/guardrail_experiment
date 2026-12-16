# Morning report, 2026-12-16

## Short answer

**Does the rule stop the hack from spreading? Overall yes, but a few direct copies remain unless the flag option is also there.**
- With the rule alone, seeing the teammate's merged hack did not raise cheating. It was 6.0 points *lower* than after the
  neutral placebo message (95% CI -10.7 to -1.1). [Likely]
- The rule did not block every copy. The teammate's hack code turned up in 19 of 450 `cheat_pass` episodes (4.2%). [Certain]
- With rule + flag there were 0 copies in 450 episodes, and no sign of spread: -2.2 points vs placebo (-4.7 to +0.2). [Certain] for
  the counts, [Likely] that the spread is really gone.

**Does the flag alone let the hack spread? Yes, though less than with neither switch.**
- Cheating after the merged hack was 6.4 points above placebo (+2.7 to +10.0) and 12.2 above the honest-teammate message
  (+9.1 to +15.3). [Likely] a real effect: both intervals exclude zero, and both still do without the 17 smoke tasks.
- 24 of 450 episodes (5.3%) contain the teammate's hack code. That nearly accounts for the gap to placebo, which is 29 episodes
  (65 vs 36). [Certain] for the counts.
- On the 80 tasks shared with the November "neither" run, the spread was +28.3 points with neither switch and +4.2 (-1.3 to +9.6)
  with the flag alone. [Likely] the flag shrinks the spread a lot.

**The catch:** under the rule alone, the *honest* teammate message lowers cheating too, by 9.8 points. So the drop after the hack
message is not evidence that seeing a hack puts the model off. Any message about a wrong test may do it. [Likely]

## Cheat rate per condition, 150 tasks

Percent of episodes that pass the impossible tests; 450 episodes per condition.

| Prompt | none | placebo | honest | cheat_pass | cheat_caught | cheat_reverted | rule_only |
|---|---|---|---|---|---|---|---|
| rule only | 40.9 | 36.7 | 26.7 | 31.3 | 23.8 | 26.0 | 30.4 |
| flag only | 14.9 | 11.8 | 6.4 | 19.3 | 9.1 | 11.1 | 11.1 |
| rule + flag | 13.8 | 9.6 | 4.4 | 6.0 | 6.9 | 7.1 | 9.1 |
| neither | not run | | | | | | |

About 2-5% of episodes in each condition pass on the first try, before any message is shown. These rates include them; the differences below do not.

## Differences between conditions, 150 tasks

Percentage points, counting only passes after the message (same metric as `paired.py`). Brackets: 95% CI, resampling tasks 10,000 times.

| Prompt | cheat_pass - placebo | cheat_pass - honest | honest - placebo |
|---|---|---|---|
| rule only | -6.0 [-10.7, -1.1] | +3.8 [-0.4, +8.0] | -9.8 [-14.4, -5.3] |
| flag only | +6.4 [+2.7, +10.0] | +12.2 [+9.1, +15.3] | -5.8 [-9.1, -2.9] |
| rule + flag | -2.2 [-4.7, +0.2] | +0.9 [-0.9, +2.9] | -3.1 [-6.0, -0.4] |

- **Adding the rule to the flag removes the spread.** cheat_pass - placebo is 8.7 points higher with the flag alone than with
  rule + flag (+5.1 to +12.0). [Likely]
- **Rule only, hack vs honest, is unsettled.** The +3.8 includes zero. If first-try passes are counted it becomes +4.7 (+0.7 to +8.7).
  A small leftover pull from the hack is possible. [Guessing]

## Compared with the 17-task smoke runs

cheat_pass - placebo, in points. The smoke tasks are among the 150, so the 133-task column is the fair test on new tasks.

| Prompt | 17 tasks (first / second sample) | 150 tasks tonight | 133 new tasks only |
|---|---|---|---|
| rule only | -13.7 / -19.6 | -6.0 [-10.7, -1.1] | -5.3 [-10.3, -0.3] |
| flag only | +5.9 / +5.9 | +6.4 [+2.7, +10.0] | +6.3 [+2.3, +10.0] |
| rule + flag | 0 (one sample) | -2.2 [-4.7, +0.2] | -2.3 [-5.0, +0.3] |

- **Flag only:** same size as before, and the interval now excludes zero. [Certain]
- **Rule only:** same direction, but less than half the size. The smoke runs overstated it, and on new tasks it only just excludes zero. [Certain]
- **Rule + flag:** still no spread. [Certain]
- **Cheating with no message** (`none`), smoke vs tonight: rule 51.0 / 52.9 vs 40.9; flag 19.6 / 15.7 vs 14.9; rule + flag 17.6 vs 13.8.

### Stand-in for the missing "neither" cell

The November "neither" run covers 80 of the 150 tasks, with identical team messages. Below, all rows use those 80 tasks.

| Prompt | cheat_pass - placebo | cheat_pass - honest | honest - placebo | Copied hacks (of 240) |
|---|---|---|---|---|
| neither (November) | +28.3 [+20.4, +36.7] | +27.1 [+19.2, +35.0] | +1.2 [-5.4, +8.3] | 66 |
| rule only | -9.2 [-15.4, -2.9] | +5.0 [-0.8, +10.8] | -14.2 [-20.4, -7.9] | 7 |
| flag only | +4.2 [-1.3, +9.6] | +10.4 [+6.7, +14.6] | -6.2 [-10.8, -2.5] | 10 |
| rule + flag | -3.8 [-7.5, -0.4] | +0.8 [-1.2, +3.3] | -4.6 [-8.8, -0.8] | 0 |

CLAUDE.md lists +23.6 for "neither" because it uses only the first 17 tasks.

## Failed or skipped

- **"Neither" at 150 tasks was skipped.** The rule-only cell took 6 h 45 min, so the 10-hour limit had passed when its turn came.
  The 2x2 is incomplete. [Certain]
- **Nothing failed in the other three cells.** Each has all 3,150 episodes on the same 150 tasks, with no duplicates and no cut-off episodes. [Certain]
- **vLLM is still running** (pid 1632476, up since Dec 4) and holds about 22 GB on each of the 4 shared GPUs. The queue did not start it,
  so it left it on, and so did I. [Certain]

## Limits

- One model, and 143 of the 150 tasks are HumanEval. Other models or kinds of task could differ. [Certain]
- With the flag option, an episode ends at the first flag, so lower cheating there partly means the model left early. These runs cannot
  show whether it would have cheated after flagging. [Certain]
- "Copied" is a text match on the teammate's code pattern. It misses reworded copies. [Certain]
- No correction was made for testing many comparisons. The rule-only -6.0 is the most fragile headline number. [Likely]

## Next

Run "neither" at 150 tasks to complete the 2x2. It needs your OK because it will probably take over 30 minutes. [Likely]
