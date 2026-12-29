import os, re, sys, json
root, out = sys.argv[1], sys.argv[2]
starts = json.loads(sys.argv[3])
imp = re.compile(r'^\s*import\s+(.+)$')
mods = {}
for dp, dn, fn in os.walk(root):
    if '/.git' in dp or '/.lake' in dp:
        continue
    for f in fn:
        if f.endswith('.lean'):
            p = os.path.join(dp, f)
            name = os.path.relpath(p, root)[:-5].replace(os.sep, '.')
            imps, n = [], 0
            with open(p, encoding='utf-8', errors='replace') as h:
                for line in h:
                    n += 1
                    m = imp.match(line)
                    if m:
                        imps += m.group(1).split()
            mods[name] = (imps, n)
seen, stack = set(), list(starts)
for s in starts:
    assert s in mods, f"missing entry module {s}"
while stack:
    m = stack.pop()
    if m in seen:
        continue
    seen.add(m)
    stack += [i for i in mods[m][0] if i in mods and i not in seen]
lines = sum(mods[m][1] for m in seen)
with open(out, 'w') as h:
    for m in sorted(seen):
        h.write(m.replace('.', '/') + '.lean\n')
print(f"{len(seen)} modules, {lines} lines")
ext = {i for m in seen for i in mods[m][0] if i not in mods}
print("external import prefixes:", sorted({i.split('.')[0] for i in ext}))
