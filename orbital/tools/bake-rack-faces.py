#!/usr/bin/env python3
"""Bake exterior GPU trays and cabling into the existing spacecraft mesh records."""
import argparse
import hashlib
import math
from pathlib import Path
import struct

BASE = "beabad87c0890b62813b91e280ad6d4035ff64f521850fbf9d15144f3d6e57f7"
TABLE, VERTICES, INDICES, BOUNDS = 1848, 212608, 19788, 2016
VERTEX_BYTES = 32
RACKS = {111: ("cooling", 4, 2), 112: ("cooling", 4, 2), 113: ("cooling", 4, 2),
         218: ("relay", 3, 2), 222: ("relay", 3, 1), 311: ("power", 4, 1)}
SHELL = {
    "cooling": (.29, .36, .39, .649), "relay": (.26, .31, .38, .649),
    "power": (.34, .33, .37, .649),
}
TRAY_TAG = .64625  # Material ABI: station_material.w profile lane 120.
TRAY = {
    "cooling": (.28, .38, .40, TRAY_TAG), "relay": (.31, .39, .48, TRAY_TAG),
    "power": (.40, .37, .35, TRAY_TAG),
}
VENT = (.083, .12, .15, .652)
FRAME = (.48, .56, .60, .649)
POWER_BUS = (.64, .53, .36, .649)
LED = {
    "cooling": (.13, .78, .48), "relay": (.16, .53, .96), "power": (.31, .60, .96),
}


def rack(rec, style, rows, _frame_count):
    ident, *rest = rec
    ident = int(ident)
    origin, radii = rest[:3], rest[3:6]
    vertex, index = [], []

    def quad(points, color):
        start = len(vertex)
        for p in points:
            world = tuple(origin[i] + radii[i]*p[i] for i in range(3))
            vertex.append((*world, *color[:3], .82, color[3]))
        index.extend([start, start+1, start+2, start, start+2, start+3])

    def panel(axis, sign, rect, inset, color):
        u, v = (axis + 1) % 3, (axis + 2) % 3
        left, bottom, right, top = rect
        points = []
        for a, b in ((left,bottom),(right,bottom),(right,top),(left,top)):
            p = [0.,0.,0.]
            p[axis], p[u], p[v] = sign*(1-inset), a, b
            points.append(p)
        quad(points if sign > 0 else points[::-1], color)

    def horizontal(y, left, right, shallow, deep, side, color):
        points = [(left,y,side*shallow),(left,y,side*deep),
                  (right,y,side*deep),(right,y,side*shallow)]
        quad(points if side > 0 else points[::-1], color)

    def cable(points, side, color, depth_segments=2):
        # Two crossing strips per span give the cable a usable silhouette from
        # head-on and from oblique views, with shared joints instead of open gaps.
        gauge = .023
        def offsets(i):
            a, b = points[max(0,i-1)], points[min(len(points)-1,i+1)]
            dx, dy = (b[0]-a[0])*radii[0], (b[1]-a[1])*radii[1]
            length = math.hypot(dx,dy)
            return (-dy*gauge/length/radii[0], dx*gauge/length/radii[1])
        def strip_end(i, sign, depth):
            x,y,z = points[i]
            dx,dy = offsets(i)
            if depth:
                return x,y,side*(z+sign*.029)
            return x+sign*dx,y+sign*dy,side*z
        for i in range(len(points)-1):
            for depth in ((False,True) if i < depth_segments else (False,)):
                q = [strip_end(i,-1,depth),strip_end(i+1,-1,depth),
                     strip_end(i+1,1,depth),strip_end(i,1,depth)]
                shade = color if not depth else tuple(c*.66 for c in color[:3])+(color[3],)
                quad(q if side > 0 else q[::-1], shade)

    # Keep the original casing envelope and its four edge plates. The bays now
    # have a recessed well, trays with top/side depth and a visible cable duct.
    for axis in (0, 1):
        for side in (-1, 1):
            # Side-wall air intakes use the same filtered louver material as
            # the bay vents. Keep the lid/base solid and the station tint.
            casing = SHELL[style]
            panel(axis, side, (-1,-1,1,1), 0, (*casing[:3], VENT[3]) if axis == 0 else casing)
    face_quads, extra = divmod(int(rec[8])//4-4, 2)
    height = 1.56 / rows
    for side in (-1, 1):
        budget = face_quads + (extra if side > 0 else 0)
        panel(2, side, (-1,-1,1,1), .49, VENT)
        panel(2, side, (.66,-.96,.98,.96), .32, (84.5/255,109.5/255,137.5/255,POWER_BUS[3]))
        panel(2, side, (.79,-.88,.93,.88), .055, POWER_BUS)
        primary = (ident+(side>0))%rows
        other = (primary+max(1,rows//2))%rows
        switch = next((r for r in range(rows) if r not in (primary,other)), None)
        for row in range(rows):
            y = -.78 + row*height
            top = y+height*.73
            tint = tuple(c*(1-row*.045) for c in TRAY[style][:3])+(TRAY_TAG,)
            lip = tuple(c*1.18 for c in tint[:3])+(.649,)
            if row==switch:
                top=y+height*.86
                dx, dy = (-.18, -.12) if style == "relay" else (0, 0)
                panel(2, side, (-.76+dx,y+dy,.53+dx,top+dy), .14, (138.5/255,88.5/255,47.5/255,TRAY_TAG))
                horizontal(top+dy,-.76+dx,.53+dx,.51,.86,side,lip)
            else:
                panel(2, side, (-.76,y,.53,top), .22, tint)
                horizontal(top, -.76,.53,.51,.78,side,lip)
            group = (ident + row + (1 if side > 0 else 3)) % 4
            color = LED[style] if row % 3 else (.18,.88,.49)
            panel(2,side,(-.68,y+height*.35,-.49,y+height*.61),.20,(*color,1.02+.01*group))

        spare = budget-3-3*rows
        row = (ident+(side>0))%rows
        y = -.78 + (row+.38)*height
        dest = y + (.51 if row < rows/2 else -.51)*height
        # A real connection: tray-side plug -> a bowed lead -> power rail.
        core = (.67,.39,.18,.649) if style != "cooling" else (.25,.55,.43,.649)
        # The compact Relay bay has one fewer spare quad. Fork thickness
        # still shows at the curved shoulder; reserve its last quad for a
        # real seat at the opposite (power-bus) end, rather than a loose lead.
        slim = spare == 5
        cable([(.52,y,.835 if slim else .82),(.70,(y+dest)/2,.89),(.85,dest,.982 if slim else .95)],side,core,1 if slim else 2)
        panel(2,side,(.466,y-.052,.548,y+.052),.16,FRAME)
        used = 4 if slim else 5
        if spare >= 7:
            second = (row+max(1,rows//2))%rows
            y2 = -.78 + (second+.52)*height
            dst2 = y2-(.42 if second>=rows/2 else -.42)*height
            signal = (.68,.51,.22,.649) if style == "cooling" else (.33,.57,.62,.649)
            # The thin signal lead starts flush with another module and ends
            # on the rail; it has a flat profile like a short ribbon cable.
            cable([(.51,y2,.79),(.66,y2,.87),(.85,dst2,.95)],side,signal,0)
            used += 2
        if used < spare:
            panel(2,side,(.81,dest-.06,.90,dest+.06),.027,FRAME)
            used += 1
        for n in range(spare-used):
            # End cheeks make selected trays legible edge-on without exceeding
            # the existing triangle budget.
            y0 = -.78 + n*height
            panel(0,1,(y0,side*.645-.135,y0+height*.73,side*.645+.135),.47,TRAY[style])
    return vertex, index


def bake(data):
    assert hashlib.sha256(data).hexdigest() == BASE, "input must be the exact reviewed base mesh"
    assert len(data) == TABLE+VERTICES+INDICES+BOUNDS
    out = bytearray(data)
    tables = list(struct.iter_unpack('<11f', data[:TABLE]))
    found = set()
    for rec in tables:
        ident = int(rec[0])
        if ident not in RACKS:
            continue
        start, count, index_start, index_count = map(int, rec[7:])
        v, ix = rack(rec, *RACKS[ident])
        assert len(v) == count and len(ix) == index_count, (ident, len(v), count, len(ix), index_count)
        assert all(all(math.isfinite(x) for x in row) for row in v)
        assert all(all(abs(row[i]-rec[i+1]) <= rec[i+4] + 1e-6 for i in range(3)) for row in v)
        assert all(0 <= i < count for i in ix)
        assert len({(row[3], row[4], row[5]) for row in v if row[7]>1.0}) >= 2
        assert all(len(set(ix[k:k+3])) == 3 for k in range(0, len(ix), 3))
        for i, row in enumerate(v):
            struct.pack_into('<8f', out, TABLE + (start+i)*VERTEX_BYTES, *row)
        struct.pack_into(f'<{index_count}H', out, TABLE+VERTICES+index_start*2, *ix)
        found.add(ident)
    assert found == set(RACKS)
    assert data[:TABLE] == out[:TABLE] and data[-BOUNDS:] == out[-BOUNDS:]
    return out


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('baseline', type=Path)
    cli.add_argument('output', type=Path)
    args = cli.parse_args()
    data = bake(args.baseline.read_bytes())
    args.output.write_bytes(data)
    print(len(data), hashlib.sha256(data).hexdigest())
