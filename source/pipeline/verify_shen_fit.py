"""Optional bake checks. Run from pipeline with python3 verify_shen_fit.py."""
import random
from collections import Counter

import numpy as np

import fashion
from sculpt import Shape
import shen_tailor


def verify():
    # Both skin shells should be connected oriented genus-zero manifolds.
    # Nails are separate detail meshes and deliberately ignored here.
    for side in [-1, 1]:
        part = Shape('hand')
        shen_tailor.hand(part, side, fashion.PALETTE[5][-2])
        p, _, _ = part.batch[-1]
        vertices, indices = np.unique(p.reshape(-1, 3), axis=0, return_inverse=True)
        f = indices.reshape(-1, 3)
        edge = np.column_stack([f.ravel(), np.roll(f, -1, axis=1).ravel()])
        counts = Counter(map(tuple, edge.tolist()))
        if any(n != 1 or (b, a) not in counts for (a, b), n in counts.items()):
            raise ValueError('Unpaired edge in hand '+str(side))
        if len(vertices)-len(edge)//2+len(f) != 2:
            raise ValueError('Finger bridge in hand '+str(side))
        neighbours = [set() for _ in vertices]
        for a, b in counts:
            neighbours[a].add(b)
        queue, seen = [0], {0}
        while queue:
            new = neighbours[queue.pop()]-seen
            seen.update(new)
            queue.extend(new)
        if len(seen) != len(vertices):
            raise ValueError('Disconnected hand '+str(side))
        print('hand', side, len(vertices), 'vertices,', len(f), 'skin triangles')
    random.seed(939)
    pieces = fashion.tailored(5)
    count = 0
    for piece in pieces:
        p, n, c = piece.arrays()
        count += len(p)
        if not all(np.all(np.isfinite(v)) for v in [p, n, c]):
            raise ValueError('Non-finite values in '+piece.name)
        cross = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])
        if np.any(np.linalg.norm(cross, axis=1) <= 1.e-10):
            raise ValueError('Degenerate faces in '+piece.name)
        if np.any((cross*n.mean(axis=1)).sum(axis=1) < -1.e-10):
            raise ValueError('Reversed normals in '+piece.name)
    if len(pieces) != 10:
        raise ValueError('Unexpected rig piece count')
    print(count, 'triangles,', len(pieces), 'rig parts')


if __name__ == '__main__':
    verify()
