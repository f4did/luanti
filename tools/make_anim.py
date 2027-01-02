# Turns the box characters (.obj) into animated .glb files: legs and arms swing when walking.
import os, json, struct, math
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/models/'
PEOPLE = ['player_m', 'player_f', 'villager_farmer', 'villager_mason', 'villager_trader', 'villager_doctor', 'villager_officer', 'villager_police', 'villager_policewoman', 'villager_firefighter', 'villager_nurse',
          'villager_teacher', 'villager_chef', 'villager_shopkeeper', 'villager_librarian', 'villager_banker', 'villager_petkeeper', 'villager_man', 'villager_worker',
          'villager_woman', 'villager_pilot', 'villager_air_hostess', 'villager_steward', 'villager_ground_crew', 'villager_astronaut', 'villager_scientist', 'villager_engineer', 'villager_painter', 'villager_singer', 'villager_gardener', 'villager_grandma', 'villager_grandpa', 'villager_boy', 'villager_girl', 'villager_clown', 'villager_ninja', 'villager_guard', 'villager_king', 'villager_queen', 'villager_butler', 'thief', 'watcher']
ANIMALS = ['woolly', 'woolly_m', 'clucker', 'clucker_m', 'gloom', 'zib', 'dog', 'cat', 'rabbit', 'parrot']

def boxes(path):
    V, VT, F = [], [], []
    for line in open(path):
        p = line.split()
        if not p: continue
        if p[0] == 'v': V.append(tuple(map(float, p[1:4])))
        elif p[0] == 'vt': VT.append(tuple(map(float, p[1:3])))
        elif p[0] == 'f': F.append([tuple(int(i) - 1 for i in c.split('/')[:2]) for c in p[1:]])
    assert len(F) % 6 == 0
    return [[[(V[a], VT[b]) for a, b in face] for face in F[i:i + 6]] for i in range(0, len(F), 6)]

def bounds(box):
    pts = [v for face in box for v, _ in face]
    return [min(p[i] for p in pts) for i in range(3)], [max(p[i] for p in pts) for i in range(3)]

def build(name):
    groups = {}  # limb name -> (pivot, faces)
    for n, box in enumerate(boxes(ROOT + 'af_' + name + '.obj')):
        lo, hi = bounds(box)
        cx, cz = (lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2
        key, pivot = 'body', (0, 0, 0)
        if lo[1] < 0.01 and hi[1] < 0.8 and abs(cx) > 0.02:
            key, pivot = 'leg%d_%d' % (cx > 0, cz > 0), (cx, hi[1], cz)
        elif name in PEOPLE and (lo[0] >= 0.25 or hi[0] <= -0.25) and lo[1] > 0.5:
            key, pivot = 'arm%d' % (cx > 0), (cx, hi[1], cz)
        groups.setdefault(key, (pivot, []))[1].extend(box)
    blob, views, accessors, meshes, nodes, channels, samplers = bytearray(), [], [], [], [], [], []
    def add(data, fmt, ctype, kind, minmax=False, target=None):
        while len(blob) % 4: blob.append(0)
        start = len(blob)
        flat = [x for row in data for x in (row if isinstance(row, (tuple, list)) else [row])]
        blob.extend(struct.pack('<%d%s' % (len(flat), fmt), *flat))
        views.append({'buffer': 0, 'byteOffset': start, 'byteLength': len(blob) - start, **({'target': target} if target else {})})
        a = {'bufferView': len(views) - 1, 'componentType': ctype, 'count': len(data), 'type': kind}
        if minmax:
            rows = [r if isinstance(r, (tuple, list)) else [r] for r in data]
            a['min'] = [min(c) for c in zip(*rows)]; a['max'] = [max(c) for c in zip(*rows)]
        accessors.append(a); return len(accessors) - 1
    times = add([0, .25, .5, .75, 1.0, 1.5, 2.0, 2.5, 2.75, 3.0, 3.25, 3.5], 'f', 5126, 'SCALAR', True)
    for key, (pivot, faces) in groups.items():
        pos, uv, idx = [], [], []
        for face in faces:
            k = len(pos)
            # the engine mirrors glTF along z, so mirror here to keep the front at +z
            for v, t in face:
                pos.append((v[0] - pivot[0], v[1] - pivot[1], -(v[2] - pivot[2]))); uv.append((t[0], 1 - t[1]))
            idx += [k, k + 2, k + 1, k, k + 3, k + 2]
        meshes.append({'primitives': [{'attributes': {'POSITION': add(pos, 'f', 5126, 'VEC3', True, 34962),
                       'TEXCOORD_0': add(uv, 'f', 5126, 'VEC2', False, 34962)},
                       'indices': add(idx, 'H', 5123, 'SCALAR', False, 34963), 'material': 0}]})
        nodes.append({'name': key, 'mesh': len(meshes) - 1, 'translation': [pivot[0], pivot[1], -pivot[2]]})
        swing = 0
        if key.startswith('leg'):
            side, front = key[3] == '1', key.endswith('1')
            swing = 0.6 if (side != front) else -0.6
        elif key.startswith('arm'):
            swing = -0.5 if key == 'arm1' else 0.5
        if swing:
            # 0..1 is the walk; 1.5..2 holds the sitting pose (legs forward, hands on lap)
            sit = 0 if name not in PEOPLE else (math.pi / 2 if key.startswith('leg') else 0.45)
            # 2.5..3.5 is working at something: hands up and busy in turn
            work = [0] * 5
            if name in PEOPLE and key.startswith('arm'):
                work = [1.0, 1.35, 1.0, 1.35, 1.0] if key == 'arm1' else [1.35, 1.0, 1.35, 1.0, 1.35]
            rot = [(math.sin(a / 2), 0, 0, math.cos(a / 2)) for a in (0, swing, 0, -swing, 0, sit, sit, *work)]
            samplers.append({'input': times, 'output': add(rot, 'f', 5126, 'VEC4'), 'interpolation': 'LINEAR'})
            channels.append({'sampler': len(samplers) - 1, 'target': {'node': len(nodes) - 1, 'path': 'rotation'}})
    doc = {'asset': {'version': '2.0'}, 'scene': 0, 'scenes': [{'nodes': list(range(len(nodes)))}], 'nodes': nodes, 'meshes': meshes,
           'materials': [{'pbrMetallicRoughness': {'baseColorTexture': {'index': 0}}}], 'textures': [{'source': 0}],
           'images': [{'uri': 'x.png'}], 'accessors': accessors, 'bufferViews': views, 'buffers': [{'byteLength': len(blob)}]}
    if channels: doc['animations'] = [{'channels': channels, 'samplers': samplers}]
    del doc['images'], doc['textures'], doc['materials'][0]['pbrMetallicRoughness']
    for m in meshes: del m['primitives'][0]['material']
    del doc['materials']
    js = json.dumps(doc, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4); blob.extend(b'\0' * (-len(blob) % 4))
    with open(ROOT + 'af_' + name + '.glb', 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(blob)))
        f.write(struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(blob), b'BIN\0') + blob)
    return len(channels)

for n in PEOPLE + ANIMALS:
    if os.path.exists(ROOT + 'af_' + n + '.obj'): print(n, build(n), end='; ')
