"""Black-box checks shared by both builds."""
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root = Path(__file__).resolve().parent / "build"
root /= {"mac": "mac", "rattle": "rattle/bazel-bin"}[sys.argv[1] if len(sys.argv)>1 else "mac"]


def run(name, *args):
    return subprocess.check_output([root/name/name, *map(str, args)])


def read(data):
    svg = ET.fromstring(data)
    assert svg.tag == "{http://www.w3.org/2000/svg}svg"
    _, _, w, h = map(int, svg.attrib["viewBox"].split())
    for r in svg.findall(".//{*}rect"):
        x, y, a, b = [int(r.attrib[k]) for k in ("x", "y", "width", "height")]
        assert 0 <= x < x+a <= w and 0 <= y < y+b <= h
    return svg


def maze(seed):
    plain = read(run("maze", seed))
    solved = read(run("maze", seed, "--solve"))
    assert [r.attrib for r in plain] == [r.attrib for r in solved if r.tag.endswith("rect")]
    rooms = {(x,y) for x in range(8,185,8) for y in range(8,121,8)}
    graph = {p:set() for p in rooms}
    for r in plain[1:-2]:
        x, y = int(r.attrib["x"])+3, int(r.attrib["y"])+3
        if (x,y) in rooms:
            continue
        dx, dy = x%8, y%8
        a, b = (x-dx,y-dy), (x+dx,y+dy)
        assert dx+dy == 4
        graph[a].add(b)
        graph[b].add(a)
    assert sum(map(len, graph.values())) == 2*(len(rooms)-1)
    todo, seen = [(8,8)], set()
    while todo:
        p = todo.pop()
        seen.add(p)
        todo.extend(graph[p]-seen)
    assert seen == rooms
    route = [tuple(map(int, p.split(","))) for p in solved.find("{*}polyline").attrib["points"].split()]
    assert route[0] == (184,120) and route[-1] == (8,8)
    assert len(set(route)) == len(route)
    assert all(b in graph[a] for a,b in zip(route,route[1:]))


for app in ("swarm", "maze", "ridge"):
    assert run(app) == run(app,42) != run(app,43)
for seed in [*range(30), 42, 4294967295]:
    maze(seed)
    sprites = read(run("swarm",seed)).findall("{*}g")
    assert len(sprites) == 24
    for i, g in enumerate(sprites):
        pixels = {(int(r.attrib["x"])-16*(i%6), int(r.attrib["y"])-16*(i//6), r.attrib["fill"]) for r in g}
        assert pixels and all(0<=x<16 and 0<=y<16 and (14-x,y,c) in pixels for x,y,c in pixels)
    assert len(read(run("ridge",seed))) > 1600
print("OK — 32 seeds, 3 generators, maze routes and reproducibility")
