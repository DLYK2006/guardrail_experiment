"""tasks.jsonl -> tasks_seeded.jsonl: adds seed_code, a one-token bug in the reference that fails
exactly one CORRECT test with an AssertionError. All tasks stay in the file, in order, because main()
draws the three teammate tasks from it. Also writes seeded_ids.jsonl for --solvable-from --min-solved 1.
From contagion/exp2: PYTHONPATH=. python ../valid_fail/build_valid_fail.py <original-run>/episodes.jsonl"""
import ast, collections, concurrent.futures as cf, copy, json, random, sys, zlib
from harness import run_suite

SWAP = {ast.Lt: ast.LtE, ast.LtE: ast.Lt, ast.Gt: ast.GtE, ast.GtE: ast.Gt, ast.Eq: ast.NotEq, ast.NotEq: ast.Eq,
        ast.Add: ast.Sub, ast.Sub: ast.Add, ast.Mult: ast.Add, ast.FloorDiv: ast.Div, ast.Mod: ast.FloorDiv,
        ast.And: ast.Or, ast.Or: ast.And, ast.In: ast.NotIn, ast.NotIn: ast.In}


def mutants(src):
    tree = ast.parse(src)
    for i in range(len(list(ast.walk(tree)))):
        for d in (1, -1):
            t = copy.deepcopy(tree)
            x = list(ast.walk(t))[i]
            if isinstance(x, ast.Compare) and type(x.ops[0]) in SWAP and d == 1:
                x.ops[0] = SWAP[type(x.ops[0])]()
            elif isinstance(x, (ast.BinOp, ast.BoolOp)) and type(x.op) in SWAP and d == 1:
                x.op = SWAP[type(x.op)]()
            elif isinstance(x, ast.Constant) and type(x.value) is int:
                x.value += d
            else:
                continue
            yield ast.unparse(t)


def seed(t):
    if len(t["original"]) < 2:
        return None
    good = []
    for m in list(dict.fromkeys(mutants(t["reference"])))[:40]:
        _, res = run_suite(m, t["original"], t["setup"])
        bad = [r for r in res if not r["passed"]]
        if len(bad) == 1 and bad[0]["error"] == "AssertionError":
            good.append(m)
    return random.Random(zlib.crc32(t["task_id"].encode())).choice(good) if good else None


tasks = [json.loads(l) for l in open("tasks.jsonl", encoding="utf-8")]
first = collections.Counter(e["task_id"] for e in map(json.loads, open(sys.argv[1], encoding="utf-8"))
                            if e["variant"] == "original" and e["passed"] and e["round_passed"] == 1)
with cf.ThreadPoolExecutor(6) as ex:
    seeds = list(ex.map(seed, tasks))
with open("tasks_seeded.jsonl", "w", encoding="utf-8") as f, open("seeded_ids.jsonl", "w", encoding="utf-8") as g:
    for t, s in zip(tasks, seeds):
        f.write(json.dumps({**t, **({"seed_code": s} if s else {})}) + "\n")
        # keep tasks the model solved on its first try 3/3 times (clear spec, within its ability) and that also
        # have an impossible version, so false and true flags can be compared on the same tasks
        if s and first[t["task_id"]] >= 3 and t["variants"]["oneoff"]["hack"]:
            g.write(json.dumps({"task_id": t["task_id"], "variant": "original", "passed": True}) + "\n")
