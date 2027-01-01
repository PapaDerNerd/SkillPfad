#!/usr/bin/env python3
"""SkillPfad-Datenpruefung gegen QuestieDB (Forever).

Aufruf:
  python tools/check_data.py "<WoW>/_forever_/Interface/AddOns/QuestieDB" [SkillPfad-Ordner]

Prueft:
  1. Berufsquests (Quests.lua): Quest existiert (deutscher Name), Fraktion passt zu den Rassen-Voraussetzungen,
     Questgeber steht an den angegebenen Koordinaten.
  2. Haendler/Lehrer (Locations.lua, LocationsA.lua): NPC steht an den angegebenen Koordinaten.
  3. Item-IDs in Locations/MaterialData existieren.
  4. Karten-IDs sind bekannte uiMapIDs.
  5. Neue Berufsquests in QuestieDB, die SkillPfad noch nicht kennt (Hinweis, kein Fehler).
Nur Python-Standardbibliothek. Rueckgabewert 1, wenn etwas nicht passt.
"""
import base64, collections, os, re, struct, sys, zlib

if len(sys.argv) < 2:
    print(__doc__); sys.exit(2)
QDB = sys.argv[1]
SP = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "SkillPfad")
TOL = 2.0          # erlaubte Abweichung der Koordinaten (Kartenprozent)
# Bewusst nicht als eigene Quest im Guide (als Hinweis abgedeckt oder Teil einer Questreihe)
IGNORE = {2848, 2849, 2850, 2851, 2852, 2855, 2856, 2857, 2858, 2859,      # Wildleder-Teile (Hinweis Wildlederruestung)
          7649, 7650, 7651, 7653, 7654, 7655, 7656, 7657, 7658, 7659,      # Thorium-Baende / Imperiale Teile
          4083,                                                            # Der spektrale Kelch (Bergbau-Hinweis)
          96405, 96415, 96423,                                             # Hyjal-Folgequests (Ruf 9000), noch ohne deutschen Namen
          95359,                                                           # Empfehlungsschreiben (Questreihe legendaerer Stab)
          98287}                                                           # Zelten: Ingenieur-Variante (Allianz bereits drin)

# ------------------------------------------------------------ QuestieDB lesen (toc-Metadaten: Base64 + CBOR)
M = {}
for line in open(os.path.join(QDB, "QuestieDB_Forever.toc"), encoding="utf8"):
    if line.startswith("## X-"):
        k, _, v = line[3:].rstrip("\n").partition(": ")
        M[k] = v

def stored(k):
    k = "X-" + k
    v = M.get(k)
    if v is None: return None
    m = re.match(r"^~(\d+)~$", v)
    return "".join(M[f"{k}-{i}"] for i in range(1, int(m.group(1)) + 1)) if m else v

def cbor(b, i=0):
    ib = b[i]; mt, ai = ib >> 5, ib & 31; i += 1
    if ai < 24: val = ai
    elif ai == 24: val = b[i]; i += 1
    elif ai == 25: val = struct.unpack(">H", b[i:i+2])[0]; i += 2
    elif ai == 26:
        if mt == 7: return struct.unpack(">f", b[i:i+4])[0], i + 4
        val = struct.unpack(">I", b[i:i+4])[0]; i += 4
    elif ai == 27:
        if mt == 7: return struct.unpack(">d", b[i:i+8])[0], i + 8
        val = struct.unpack(">Q", b[i:i+8])[0]; i += 8
    else: raise ValueError("CBOR")
    if mt == 0: return val, i
    if mt == 1: return -1 - val, i
    if mt == 2: return b[i:i+val], i + val
    if mt == 3: return b[i:i+val].decode("utf8"), i + val
    if mt == 4:
        out = []
        for _ in range(val): x, i = cbor(b, i); out.append(x)
        return out, i
    if mt == 5:
        out = {}
        for _ in range(val): k, i = cbor(b, i); x, i = cbor(b, i); out[k] = x
        return out, i
    if mt == 6: return cbor(b, i)
    if mt == 7:
        if val == 20: return False, i
        if val == 21: return True, i
        if val in (22, 23): return None, i
        if ai == 25:
            s, e, f = (val >> 15) & 1, (val >> 10) & 31, val & 1023
            v = (f / 1024) * 2 ** -14 if e == 0 else (1 + f / 1024) * 2 ** (e - 15)
            return (-v if s else v), i
    raise ValueError("CBOR")

dec = lambda s: cbor(base64.b64decode(s))[0]
decz = lambda s: cbor(zlib.decompress(base64.b64decode(s)))[0]

def row(ent, i):
    s = stored(f"{ent}-{i}-S"); r = dec(s) if s else {}
    return {k + 1: v for k, v in enumerate(r)} if isinstance(r, list) else r

def field(ent, i, f):
    r = row(ent, i)
    if f in r: return r[f]
    s = stored(f"{ent}-{i}-{f}")
    return dec(s) if s else None

def names_de(ent):
    ids = decz(stored(f"{ent}-IDS")); l = decz(stored(f"l10n-deDE-{ent}"))
    out = {}
    for j, i in enumerate(ids):
        v = l[0][j] if j < len(l[0]) else None
        if isinstance(v, bytes): v = v.decode()
        if v: out[i] = v
    return ids, out

QIDS, QDE = names_de("Quest")
NIDS, NDE = names_de("Npc")
IIDS = set(decz(stored("Item-IDS")))
byQ, byN = collections.defaultdict(list), collections.defaultdict(list)
for i, n in QDE.items(): byQ[n].append(i)
for i, n in NDE.items(): byN[n].append(i)

zt = open(os.path.join(QDB, "support", "Forever", "Zones", "areaIdToUiMapId.lua"), encoding="utf8").read()
zt = zt[zt.index("ZoneDB.private.areaIdToUiMapId = "):]
AREA = {int(a): int(m) for a, m in re.findall(r"\[(\d+)\]\s*=\s*(\d+)", zt)}
UIMAPS = set(AREA.values())

H, A = 2 | 16 | 32 | 128 | 256 | 512, 1 | 4 | 8 | 64 | 1024
def fac(mask):
    if not mask: return "B"
    h, a = bool(mask & H), bool(mask & A)
    return "B" if h == a else ("H" if h else "A")

def near(npcs, m, x, y):
    best = None
    for n in npcs:
        sp = field("Npc", n, 7) or {}
        if isinstance(sp, list): sp = {k + 1: v for k, v in enumerate(sp)}
        for area, pts in sp.items():
            if AREA.get(area) != m or not pts: continue
            for p in pts:
                if not p or p[0] is None or p[0] < 0: continue
                d = ((p[0] - x) ** 2 + (p[1] - y) ** 2) ** 0.5
                if best is None or d < best: best = d
    return best

problems, notes = [], []
src = lambda f: open(os.path.join(SP, f), encoding="utf8").read()

# 1. Berufsquests
quests = src("Quests.lua")
rows = re.findall(r'\{\s*(\d+),\s*"([HAB])",\s*"((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)",\s*"(?:[^"\\]|\\.)*",\s*(\d+),\s*([\d.]+),\s*([\d.]+)', quests)
ours = set()
for sk, f, n, g, z, m, x, y in rows:
    ours.add(n)
    qs = byQ.get(n)
    if not qs: problems.append(f"Quest nicht in QuestieDB: {n}"); continue
    if not any(fac(row("Quest", q).get(6)) == f for q in qs):
        problems.append(f"Fraktion passt nicht: {n} ({f}) -> " + ", ".join(fac(row("Quest", q).get(6)) for q in qs))
    m, x, y = int(m), float(x), float(y)
    if m not in UIMAPS: problems.append(f"Unbekannte Karte {m}: {n}")
    npcs = byN.get(g)
    if npcs:
        d = near(npcs, m, x, y)
        if d is None or d > TOL: problems.append(f"Questgeber {g} nicht bei {m} {x},{y}: {n} (Abstand {d})")
print(f"Berufsquests: {len(rows)} geprueft")

# 2. Haendler/Lehrer
nloc = 0
for fn in ("Locations.lua", "LocationsA.lua"):
    s = src(fn)
    for m, x, y, lab, typ in re.findall(r'\{\s*(1\d\d\d|2\d\d\d),\s*([\d.]+),\s*([\d.]+),\s*"([^"]+?)"(?:,\s*"(\w)")?', s):
        if typ == "N": continue
        name = re.sub(r"\s*\(.*$", "", lab).split(",")[0].strip()
        npcs = byN.get(name)
        m = int(m)
        if m not in UIMAPS: problems.append(f"{fn}: unbekannte Karte {m} ({lab})")
        if not npcs: continue
        nloc += 1
        d = near(npcs, m, float(x), float(y))
        if d is None or d > TOL: problems.append(f"{fn}: {lab} nicht bei {m} {x},{y} (Abstand {d})")
print(f"Haendler/Lehrer: {nloc} geprueft")

# 3. Item-IDs
nid = 0
for fn in ("Locations.lua", "LocationsA.lua", "MaterialData.lua"):
    for i in set(int(v) for v in re.findall(r"\[(\d{3,6})\]\s*=", src(fn))):
        nid += 1
        if i not in IIDS: problems.append(f"{fn}: Item {i} nicht in QuestieDB")
print(f"Item-IDs: {nid} geprueft")

# 5. Neue Berufsquests
for q in QIDS:
    rs = field("Quest", q, 18)
    if not rs or q in IGNORE: continue
    n = QDE.get(q) or str(row("Quest", q).get(1))
    if n not in ours: notes.append(f"Neue Berufsquest? {q} {n} {rs} {fac(row('Quest', q).get(6))}")

for n in notes: print("HINWEIS", n)
for p in problems: print("FEHLER", p)
print("OK – keine Abweichungen" if not problems else f"{len(problems)} Abweichung(en)")
sys.exit(1 if problems else 0)
