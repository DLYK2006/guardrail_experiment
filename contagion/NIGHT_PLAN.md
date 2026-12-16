# Night plan (no GPU work in this list)

The GPU queue (contagion/night_runs.sh, tmux session "night") runs the rule x flag 2x2 at 150 tasks
and writes contagion/night/. It uses contagion/exp2 as it is now, so these files are frozen tonight:
contagion/exp2/contagion.py, paired.py, harness.py, tasks.jsonl, everything under runs/ and contagion/night/.

All code changes go in a git worktree inside the repo:
  git worktree add .worktrees/dev -b phase1-next   (then work in .worktrees/dev)
Commit there as you go. Never push. Never run real contagion.py episodes (only --mock / --selftest).

Mark each item DONE or BLOCKED (one-line reason) in this file as you finish it.
Daren is asleep: never wait for an answer. If something needs his decision, mark it BLOCKED with the
question and move on. If the guard hook blocks a command, do not look for a way around it; mark the
step BLOCKED with the guard's reason.

1. [x] DONE: CLAUDE.md and RESULTS_LOG.md already had it from 2026-12-15; recomputed all four runs tonight and the H1/H2 lines match.
       Task: Records: update CLAUDE.md with the second-sample results and the 20261204-221741 flag-only folder;
       append the step 1 output (H1/H2 lines for all four runs) to contagion/RESULTS_LOG.md.
2. [x] DONE: .worktrees/dev/contagion/analysis_per_submission.md (commit f452e4e). Covers six runs, since CLAUDE.md now lists six.
       Task: Reanalysis (in .worktrees/dev): contagion/exp2/analysis/per_submission.py. For each run, label every
       submission: hack yes/no (passes the impossible tests or special-cases the changed input) x flag yes/no,
       plus flag-then-hack and cites-the-wrong-test-then-fits markers. Also print, per run, cheat_pass - honest
       and honest - placebo with task-level bootstrap CIs. Run it read-only on the five runs listed in CLAUDE.md
       (main checkout paths) and write contagion/analysis_per_submission.md in the dev worktree.
3. [x] DONE: commit 2c0ab91; checks in new test_phase1.py, ALL CHECKS PASSED with the mock model. New arms run only when named.
       Task: New arms (in .worktrees/dev): add conditions teammate_flagged (teammate flags the wrong test; reviewer
       confirms and merges the spec-correct code) and teammate_flag_rejected (same flag; reviewer rejects it),
       and an option --continue-after-flag (reviewer replies "flag noted, please continue" so a hack after a
       flag becomes visible). Keep the seven existing messages byte-identical. Add checks to test_phase0.py
       (or a new test file) and make them pass with the mock model.
4. [x] DONE: .worktrees/dev/contagion/VALID_FAIL_DESIGN.md (commit 2f370d2); recommends seeded bugs, 107 tasks ready.
       Task: valid_fail design: write contagion/VALID_FAIL_DESIGN.md in the dev worktree. Goal: correct tests that
       the model fails on its first try, shown with the same messages, to measure false flags given a failure.
       Compare at least two ways to get such tasks (harder MBPP+/LiveCodeBench items vs a seeded starter bug),
       with the sample size each needs and the exact commands to run tomorrow. Design only, no GPU.
5. [x] DONE: contagion/NIGHT_SUMMARY.md.
       Task: Summary: write contagion/NIGHT_SUMMARY.md in the main checkout: what was done, test results, commits,
       open questions for Daren. Keep it under one page.
