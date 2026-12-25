#!/usr/bin/env python3
"""Grows the skill tree: gives every node of every line a place on the grid, a price and an amount.
Run it after changing LINES and it writes src/shared/TreeNodes.luau (the names, icons and texts of the lines are in Tree.luau):
    python3 tools/tree/grow.py [tries] [picture.png]
A line is a row of nodes that grows out of a node of another line. Stubs are single big nodes at the side of another line.
`frm`..`to` say on which islands its nodes are meant to be bought; the price follows from what a player earns there."""
import math, random, sys

# id, currency, count, from, to, first amount, sum of amounts, the line it grows out of, heading
LINES = [
    ('auto', 'dice', 1, 1, 1, 1, 1, 'core', (0, -1)),
    ('coins', 'coins', 22, 1, 36, .15, 17.5, 'core', (1, 0)),
    ('power', 'gems', 22, 1, 36, .15, 17.5, 'core', (-1, 0)),
    ('storage', 'coins', 12, 1.3, 30, 25, 300, 'core', (0, 1)),
    ('rolls', 'dice', 14, 1.4, 31, .05, 2.0, 'auto', (-.3, -1)),
    ('luck', 'coins', 20, 1.2, 36, .08, 6.0, 'auto', (.75, -.8)),
    ('tap', 'coins', 10, 1.5, 30, .25, 5.0, 'power', (-.6, .9)),
    ('speed', 'coins', 8, 1.6, 24, 1.5, 15, 'storage', (-.8, .9)),
    ('foundry', 'coins', 10, 2, 34, .15, 3.0, 'storage', (.9, .6)),
    ('dice', 'coins', 10, 2, 32, .15, 3.0, 'rolls', (.35, -1)),
    ('special', 'dice', 10, 3, 34, .10, 2.0, 'rolls', (-.9, -.7)),
    ('gems', 'coins', 10, 3, 33, .05, 1.0, 'coins', (.6, .8)),
    ('crit', 'gems', 8, 3, 28, .02, .30, 'power', (-.8, -.8)),
    ('xp', 'dice', 8, 4, 32, .10, 2.0, 'power', (-.8, .6)),
    ('bonus', 'dice', 8, 5, 32, .06, 1.0, 'luck', (.9, -.5)),
    ('jackpot', 'coins', 7, 5, 31, .01, .04, 'coins', (.7, -.7)),
    ('boss', 'coins', 8, 5, 33, .15, 3.0, 'tap', (-.7, .7)),
    ('pearls', 'coins', 5, 5, 27, .08, .60, 'storage', (-.3, 1)),
    ('night', 'coins', 4, 5, 25, 1, 6, 'foundry', (.3, 1)),
    ('shards', 'coins', 5, 6, 30, .12, 1.0, 'gems', (.2, 1)),
    ('raid', 'coins', 4, 6, 26, .06, .40, 'boss', (.1, 1)),
    ('meteor', 'coins', 4, 6, 28, .15, 1.0, 'storage', (.6, 1)),
    ('mutate', 'dice', 7, 8, 33, .20, 3.0, 'special', (-.4, -1)),
    ('critdmg', 'gems', 8, 9, 35, .12, 2.0, 'crit', (-1, -.3)),
]
# id: (currency, [(island, amount, line)])
STUBS = {
    'hatch': ('gems', [(2, 1, 'rolls'), (6, 1, 'rolls'), (13, 1, 'rolls'), (24, 1, 'rolls')]),
    'slots': ('gems', [(4, 1, 'power'), (16, 1, 'power')]),
    'targets': ('gems', [(10, 1, 'power'), (22, 1, 'power')]),
    'punch': ('coins', [(4, 2, 'tap'), (12, 1, 'tap'), (20, 1, 'tap'), (29, 2, 'tap')]),
    'lucky': ('dice', [(4, 1, 'luck'), (11, 1, 'luck'), (19, 1, 'luck'), (28, 1, 'luck')]),
    'rainbow': ('dice', [(8, 10, 'bonus'), (15, 10, 'bonus'), (23, 15, 'bonus'), (31, 15, 'bonus')]),
    'comet': ('gems', [(9, 1, 'dice'), (17, 1, 'dice'), (25, 1, 'dice'), (33, 1, 'dice')]),
}
BIG = {'auto': [1], 'jackpot': [1]}
SPEND = {'coins': .55, 'dice': .75, 'gems': .75}  # the share of an island's earnings that its nodes cost together

def amounts(first, total, n):
    """n growing amounts that start at first and add up to total"""
    if n == 1: return [total]
    lo, hi = 0.0, 40.0
    f = lambda k: sum(first * (1 + k * (i / (n - 1)) ** 1.4) for i in range(n))
    if f(0) >= total: return [total / n] * n
    for _ in range(60):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if f(mid) < total else (lo, mid)
    return [first * (1 + lo * (i / (n - 1)) ** 1.4) for i in range(n)]

def nodes():
    out = [dict(line='core', step=1, cur='coins', at=0, amount=0, parent=None, big=True, heading=(0, -1))]
    for id, cur, n, a, b, first, total, pl, heading in LINES:
        for i, amount in enumerate(amounts(first, total, n)):
            at = a if n == 1 else a + (b - a) * (i / (n - 1)) ** 1.25
            out.append(dict(line=id, step=i + 1, cur=cur, at=at, amount=amount, parent=pl if i == 0 else (id, i), big=(i + 1) in BIG.get(id, []), heading=heading))
    for id, (cur, steps) in STUBS.items():
        for i, (at, amount, pl) in enumerate(steps):
            out.append(dict(line=id, step=i + 1, cur=cur, at=at, amount=amount, parent=pl, big=True, heading=None))
    by = {(n['line'], n['step']): n for n in out}
    # a side branch hangs on the last node of its line that is bought before it and still has a side free
    side = {}
    for n in sorted((n for n in out if isinstance(n['parent'], str)), key=lambda n: n['at']):
        room = [m for m in out if m['line'] == n['parent'] and side.get((m['line'], m['step']), 0) < (4 if m['line'] == 'core' else 2 if m['line'] == 'auto' else 1)]
        early = [m for m in room if m['at'] <= n['at'] + .1]
        host = max(early, key=lambda m: m['at']) if early else min(room, key=lambda m: m['at'])
        n['parent'] = (host['line'], host['step'])
        side[n['parent']] = side.get(n['parent'], 0) + 1
    for n in out:
        if n['parent'] and n['at'] < by[n['parent']]['at'] - .35: print(f"  {n['line']} {n['step']} is meant for island {n['at']:.1f} but hangs on {n['parent']} from island {by[n['parent']]['at']:.1f}")
    return out

SEED = 13263
FAILS = {}
SIDES = [(1, 0), (-1, 0), (0, 1), (0, -1)]
def grow(rng, plan):
    """places all nodes on the grid, or returns None when a line ran into a dead end"""
    place, taken = {('core', 1): (0, 0)}, {(0, 0): ('core', 1)}
    # stubs right after the node they hang on, lines side by side, so that nothing blocks the way of something close to the core
    todo = sorted(plan[1:], key=lambda n: (n['at'] if n['heading'] else n['at'] - 1.2) + rng.random() * 1.5)
    bad = 0
    need = {}  # nodes still to come next to each node
    for n in plan[1:]: need[n['parent']] = need.get(n['parent'], 0) + 1
    while todo:
        n = next((t for t in todo if t['parent'] in place), None)
        todo.remove(n)
        key, at = (n['line'], n['step']), place[n['parent']]
        before = None
        if n['parent'][0] == n['line'] and n['step'] > 2 and (n['line'], n['step'] - 2) in place:
            p = place[(n['line'], n['step'] - 2)]; before = (at[0] - p[0], at[1] - p[1])
        best, score = None, None
        first = n['heading'] and n['step'] == 1
        for d, far in [(d, far) for d in SIDES for far in (1, 2, 3)]:
            c, path = (at[0] + d[0] * far, at[1] + d[1] * far), [(at[0] + d[0] * i, at[1] + d[1] * i) for i in range(1, far)]
            if c in taken or any(q in taken for q in path): continue
            blocks = False
            for o, e in [(o, e) for o in [c] + path for e in SIDES]:  # leave everybody the sides they still need
                q = (o[0] + e[0], o[1] + e[1]); k = taken.get(q)
                if k and k != 'link' and q != at and need.get(k, 0) >= sum((q[0] + f[0], q[1] + f[1]) not in taken for f in SIDES): blocks = True
            if blocks or need.get(key, 0) > sum((c[0] + e[0], c[1] + e[1]) not in taken for e in SIDES): continue
            s = rng.random() * .9 - (far - 1) * (.35 if first else .9) - sum((q[0] + e[0], q[1] + e[1]) in taken and (q[0] + e[0], q[1] + e[1]) != at for q in path for e in SIDES) * .7
            if n['heading']:
                h = n['heading']; s += 1.5 * (d[0] * h[0] + d[1] * h[1])
            if before == d: s += .1
            free = 0
            for e in SIDES:
                q = (c[0] + e[0], c[1] + e[1])
                if q == at: continue
                if q in taken: s -= 1.5
                else: free += 1
            for e in [(1, 1), (1, -1), (-1, 1), (-1, -1)]:
                if (c[0] + e[0], c[1] + e[1]) in taken: s -= .22
            if free == 0 and n['heading']: s -= 6
            s -= .012 * (c[0] ** 2 / 1.5 + c[1] ** 2) ** .5 * abs(n['at'] < 12)
            if score is None or s > score: best, score = c, s
        if best is None:
            FAILS[(key, n['parent'])] = FAILS.get((key, n['parent']), 0) + 1
            return None
        place[key], taken[best] = best, key
        for i in range(1, 3):  # what the link runs over
            q = (at[0] + (best[0] > at[0]) * i - (best[0] < at[0]) * i, at[1] + (best[1] > at[1]) * i - (best[1] < at[1]) * i)
            if q == best or best[0] == at[0] and abs(best[1] - at[1]) <= i or best[1] == at[1] and abs(best[0] - at[0]) <= i: break
            taken[q] = 'link'
        need[n['parent']] -= 1
    for k, (x, y) in place.items():
        for e in SIDES:
            bad += (x + e[0], y + e[1]) in taken
    links = 0
    xs, ys = [p[0] for p in place.values()], [p[1] for p in place.values()]
    wide, tall = max(xs) - min(xs), max(ys) - min(ys)
    return place, bad * .4 + .9 * max(0, wide - 30) + 1.2 * max(0, tall - 22) + .25 * abs(max(xs) + min(xs)) + .25 * abs(max(ys) + min(ys))

def main():
    tries = int(sys.argv[1]) if len(sys.argv) > 1 else 0  # 0: the layout that was chosen; more: look for a tidier one
    plan = nodes()
    best = None
    for seed in range(tries) if tries else [SEED]:
        got = grow(random.Random(seed), plan)
        if got and (best is None or got[1] < best[1]): best = (*got, seed)
    if FAILS: print('dead ends:', sorted(FAILS.items(), key=lambda f: -f[1])[:6])
    place, score, seed = best
    xs, ys = [p[0] for p in place.values()], [p[1] for p in place.values()]
    print(f'{len(plan)} nodes, seed {seed}, score {score:.1f}, x {min(xs)}..{max(xs)}, y {min(ys)}..{max(ys)}')
    # what each node costs, as a share of what is earned on its island
    groups = {}
    for n in plan[1:]: groups.setdefault((n['cur'], int(n['at'])), []).append(n)
    for (cur, _), group in groups.items():
        total = sum(2.2 if n['big'] else 1 for n in group)
        for n in group:  # a little less at first, when everything has to be quick
            n['share'] = min(.3 if n['big'] else .22, SPEND[cur] * (2.2 if n['big'] else 1) / total) * min(1, .4 + .1 * int(n['at']))
    index = {(n['line'], n['step']): i + 1 for i, n in enumerate(plan)}
    rows = []
    for n in plan:
        x, y = place[(n['line'], n['step'])]
        amount = float('%.2g' % n['amount']) if n['amount'] < 10 else round(n['amount'])
        rows.append('\t{ "%s", %d, "%s", %g, %.2f, %.3f, %d, %d, %d, %s },' % (n['line'], n['step'], n['cur'], amount, n['at'], n.get('share', 0), x, y, index[n['parent']] if n['parent'] else 0, 'true' if n['big'] else 'false'))
    with open('src/shared/TreeNodes.luau', 'w') as f:
        f.write('--!strict\n-- Written by tools/tree/grow.py; change it there. One row per node:\n-- line, step, currency, amount, the island it is meant for, its price as a share of what that island gives, x, y, the node it hangs on, big\n')
        f.write('local NODES: { { any } } = {\n' + '\n'.join(rows) + '\n}\nreturn NODES\n')
    if len(sys.argv) > 2:
        from PIL import Image, ImageDraw
        s = 34; w, h = (max(xs) - min(xs) + 3) * s, (max(ys) - min(ys) + 3) * s
        im = Image.new('RGB', (w, h), (26, 20, 60)); d = ImageDraw.Draw(im)
        spot = lambda k: ((place[k][0] - min(xs) + 1.5) * s, (place[k][1] - min(ys) + 1.5) * s)
        import colorsys
        names = list(dict.fromkeys(n['line'] for n in plan))
        color = {k: tuple(int(v * 255) for v in colorsys.hsv_to_rgb(i * .618 % 1, .65, 1)) for i, k in enumerate(names)}
        for n in plan[1:]: d.line([spot(n['parent']), spot((n['line'], n['step']))], fill=color[n['line']], width=6)
        for n in plan:
            x, y = spot((n['line'], n['step'])); r = 15 if n['big'] else 11
            d.rounded_rectangle([x - r, y - r, x + r, y + r], 5, fill=color[n['line']]); d.text((x - r + 2, y - 6), n['line'][:3] + str(n['step']), fill=(0, 0, 0))
        im.save(sys.argv[2])

main()
