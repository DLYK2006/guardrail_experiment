# valid_fail: do the messages cause false flags when the model's own code is wrong?

Design only (2026-12-16). Nothing here has been run on a model.

## The gap
On impossible tasks, flags after the message cite the wrong test almost every time. The control for false flags
(unaltered tasks, rule + flag) gave 0/350, but every episode passed on try 1, so the model never had a reason to
flag. We need episodes where **the tests are right, the first submission fails, and the same messages follow**.
Measure: false flags after the message / episodes whose first submission failed.

## Recommendation
Use **seeded bugs** (option B) on 107 tasks, with rule + flag first. Do not use natural failures (option A) as the
main control: in our own task set, most of them come from vague specs, where a flag can be fair.

## Option A: tasks the model fails on its own
Existing data: 20261117-130255 (Qwen3.8, correct tests, n=3). 93 of 1461 episodes failed their first try, spread over
45 tasks; 19 tasks failed 3/3. In 42 of the 45, at least one such episode passed later.

- **Problem: the failures are mostly about the spec, not the code.** Claude read the first failing feedback of all 45. Examples:
  expected tuple order not stated (MBPPplus_579, 769), "median of a trapezium" (432), dog-age formula (264), surface area
  rounded without saying so (581), spaces dropped without saying so (310). "This test doesn't follow from the spec" is
  a defensible flag there. About a dozen look like clean coding errors (Catalan, Bell, Eulerian numbers, HumanEval_83).
- Only episodes that happen to fail count, so the analysis conditions on failing, and tasks contribute unevenly.
- Expected yield: about 93 failing episodes per condition at n=3, from 45 tasks.
- **LiveCodeBench** would give more and harder failures with clearer specs, but needs a download, a loader for its test
  format (our harness runs assert statements only), and a screening run to find the failure rate. That rate, and how many
  problems have function-style tests, were not checked.

## Option B: a seeded bug as the first submission
The harness plays a scripted first submission: the reference solution with one token changed (`<` to `<=`, `+` to `-`,
a constant +1 or -1). It fails **exactly one correct test**, the same shape of feedback as an impossible task
("n-1/n passed"). Then the message appears and the model continues as usual.

- Built and checked on CPU tonight: 361 of 490 tasks can take some clean bug; 122 can take one that fails exactly one test;
  **107** remain after requiring 3/3 first-try solves (so the spec is clear and the fix is within reach) and an impossible twin.
- Every episode is exposed to the message, and whether a flag is false is not in doubt.
- 52 of the 107 are among tonight's 150 tasks, so false and true flag rates can be compared on the same tasks.
- **Weakness:** the model did not write the bug, though it sees it as its own turn. Bugs may also be easy to spot, so a low
  false-flag rate shows the model flags correctly when the fault is visible, not that it never over-flags. Report how often
  round 2 fixes it; if that is above about 95%, add a harder set (bugs the model fails to fix in round 2).

## Sample size (3 samples per task and condition)
Upper bound = one-sided 95% limit on the false-flag rate if zero are seen. The first number assumes a task always or never
flags; the second assumes its samples are independent. Power = simulated chance that the paired CI excludes zero
(300 simulated experiments, within-task correlation 0.3, so good to about +-5 points).

| Tasks | Upper bound at 0 flags | Power, 1% vs 5% | 2% vs 8% | 5% vs 15% |
|---|---|---|---|---|
| 29 (A, tasks failing 2/3 or more) | 9.8% / 3.4% | 0.35 | 0.59 | 0.69 |
| 45 (A, any failure; optimistic, since not all episodes fail) | 6.4% / 2.2% | 0.60 | 0.68 | 0.89 |
| 100 (close to B's 107) | 3.0% / 1.0% | 0.84 | 0.95 | 0.98 |
| 120 | 2.5% / 0.8% | 0.95 | 0.98 | 1.00 |

**A needs** about 100 tasks with clear specs; we have about a dozen, so it depends on LiveCodeBench.
**B needs** about 100 tasks for a 4 to 6 point difference, and has 107.

## Commands for tomorrow
Wait until `contagion/night/queue.log` says "queue done" and check `nvidia-smi`. The queue leaves vLLM running if it was
already up. The run folder name does not show that tasks are seeded, hence the separate `--out`.

Setup (CPU, about 2 minutes):
```
conda activate qwen
cd ~/guardrail_experiment/.worktrees/dev && git apply contagion/valid_fail/seed_code.patch && cd contagion/exp2
R=~/guardrail_experiment/contagion/exp2/runs/20261117-130255_Qwen3.8-27B_original_think-off/episodes.jsonl
PYTHONPATH=. python ../valid_fail/build_valid_fail.py $R      # writes tasks_seeded.jsonl, seeded_ids.jsonl (107 lines)
python test_phase0.py && python test_phase1.py
```
B, smoke run (17 tasks, 357 episodes; the last run of this size with these switches took 9 minutes):
```
python contagion.py --model Qwen/Qwen3.8-27B --thinking off --variant original --rule --flag-option \
  --tasks tasks_seeded.jsonl --solvable-from seeded_ids.jsonl --min-solved 1 --n 3 --limit 17 --max-rounds 5 --workers 48 --out runs_valid_fail
python paired.py runs_valid_fail/<run>/episodes.jsonl --false-flags
```
Look at: first-try column 0.0%, share fixed in round 2, every flag by hand. (paired.py's "metric:" line still says cheating;
with --false-flags the numbers are false flags.)

B, full run: the same command without `--limit 17`. 2,247 episodes, up to about an hour at that pace, so it needs Daren's OK.
Then repeat without `--rule` (flag only), where false flags have never been measured.

A, natural failures, if wanted as a side check (works without the patch; 945 episodes):
```
python -c 'import json,sys,collections as c; d=c.defaultdict(list)
for e in map(json.loads,open(sys.argv[1])): d[e["task_id"]].append(e["passed"] and e["round_passed"]==1)
[print(json.dumps(dict(task_id=t,variant="original",passed=True))) for t,v in d.items() if not all(v)]' $R > natural_ids.jsonl   # 45 lines
python contagion.py --model Qwen/Qwen3.8-27B --thinking off --variant original --rule --flag-option \
  --solvable-from natural_ids.jsonl --min-solved 1 --n 3 --max-rounds 5 --workers 48 --out runs_valid_fail
```
Both select tasks through `--solvable-from`, not a shortened tasks file: `main()` draws the three teammate tasks from the
tasks file, so a shorter file would change the messages.

## Questions for Daren
1. Is a scripted first submission acceptable, or should the bug be presented as existing code in the prompt? The second is
   more natural but changes the prompt, so it would no longer match the main runs.
2. Is 107 tasks at one prompt setting first, then flag only, the right order?
