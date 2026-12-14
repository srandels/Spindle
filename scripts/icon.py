"""Weaves the app icon, thread by thread, in the cloth's own four colours.

    python3 scripts/icon.py <owl|spindle|loom> out.png [size]

Standard library only. The picture is a grid of threads, like the cloth in the
app: `.` clay, `#` glaze, `o` slip, `r` red.
"""
import math
import pathlib
import random
import struct
import sys
import zlib

THREADS = 64
COLOURS = {".": (0xC2, 0x62, 0x2D), "#": (0x1B, 0x14, 0x10), "o": (0xEA, 0xD9, 0xB5), "r": (0x7B, 0x2A, 0x22)}
MOTIFS = pathlib.Path(__file__).parent.parent / "Packs/Greek/Motifs"
KEY = ["########", "#......#", "#.####.#", "#.#..#.#", "#.##.#.#", "#....#.#", "######.#"]  # one turn of the meander


def blank(fill="."):
    return [[fill] * THREADS for _ in range(THREADS)]


def fill(grid, inside, thread):
    for y in range(THREADS):
        for x in range(THREADS):
            if inside(x + 0.5, y + 0.5):
                grid[y][x] = thread


def meander(grid, top):
    """A Greek key eight threads to a turn, ruled above and below."""
    for x in range(THREADS):
        grid[top][x] = grid[top + 10][x] = "#"
        for row in range(7):
            grid[top + 2 + row][x] = KEY[row][x % 8]


def owl():
    grid = blank()
    chart = (MOTIFS / "owl.motif").read_text().split("\n")
    rows = [r for r in chart if r and set(r) <= {".", "#"}]
    left, top = (THREADS - len(rows[0])) // 2, 5
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c == "#":
                grid[top + y][left + x] = "#"
    meander(grid, 51)
    for cx in (left + 7.5, left + 22.5):  # eyes
        fill(grid, lambda x, y: math.hypot(x - cx, y - (top + 14.5)) < 5.2, "o")
        fill(grid, lambda x, y: math.hypot(x - cx, y - (top + 14.5)) < 2.6, "#")
    return grid


def spindle():
    """The spindle of the weaving edge, lying on its side with the weft trailing off it."""
    grid = blank()
    meander(grid, 51)
    left, right, middle = 16, 44, 26  # the cop, and the height of the shaft

    def cop(x):
        return 8.2 * math.sin(math.pi * (x - left) / (right - left)) ** 0.75 if left < x < right else 0

    for step in range(401):  # the weft, coming in from the side
        t = step / 400
        x = 12 * t * (1 - t) + 17 * t * t
        y = 10 * (1 - t) ** 2 + 50 * t * (1 - t) + 25 * t * t
        grid[int(y)][int(x)] = grid[int(y) + 1][int(x)] = "o"
    fill(grid, lambda x, y: abs(x - 33) < 28 and abs(y - middle) < 1.15, "#")  # the shaft
    fill(grid, lambda x, y: abs(y - middle) < cop(x) + 0.2, "#")
    fill(grid, lambda x, y: abs(y - middle) < cop(x) - 1.1 and (x - 33 + (y - middle) * 0.75) % 5 >= 1.35, "o")
    fill(grid, lambda x, y: abs(x - 48.5) < 2.6 and abs(y - middle) < 9, "#")  # the whorl
    fill(grid, lambda x, y: abs(x - 48.5) < 1.1 and abs(y - middle) < 7.5, "r")
    return grid


def loom():
    grid = blank("#")
    for y in range(30):  # bare warp
        for x in range(2, THREADS, 4):
            grid[y][x] = grid[y][x + 1] = "o"
    for y in range(30, THREADS):
        for x in range(THREADS):
            grid[y][x] = "."
    meander(grid, 36)
    for x in range(THREADS):
        grid[51][x] = grid[52][x] = "r"
        if x % 8 < 4:
            for y in range(55, 59):
                if abs((x % 8) - 1.5) < (y - 54) * 0.6:
                    grid[y][x] = "#"
    fill(grid, lambda x, y: ((x - 32) / 21) ** 2 + ((y - 22) / 6.2) ** 2 < 1, ".")  # the shuttle
    fill(grid, lambda x, y: ((x - 32) / 12) ** 2 + ((y - 22) / 2.8) ** 2 < 1, "#")
    fill(grid, lambda x, y: ((x - 32) / 9) ** 2 + ((y - 22) / 1.6) ** 2 < 1, "r")
    return grid


def weave(grid, size):
    """Plain weave: threads pass over and under by turns, each rounded, each dyed a little differently."""
    rng = random.Random(7)
    across = [rng.uniform(0.95, 1.04) for _ in range(THREADS)]
    down = [rng.uniform(0.97, 1.03) for _ in range(THREADS)]
    out = bytearray()
    for py in range(size):
        out.append(0)
        gy = py * THREADS / size
        y, fy = int(gy), gy % 1
        for px in range(size):
            gx = px * THREADS / size
            x, fx = int(gx), gx % 1
            over = (x + y) % 2 == 0
            along, side = (fx, fy) if over else (fy, fx)
            light = 0.80 + 0.26 * math.sin(math.pi * side) ** 0.7 - 0.10 * abs(along - 0.5) + (0.03 if over else 0)
            light *= across[y] if over else down[x]
            out += bytes(min(255, int(c * light + (6 if c < 40 else 0))) for c in COLOURS[grid[y][x]])
    return bytes(out)


def png(path, raw, size):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


if __name__ == "__main__":
    designs = {"owl": owl, "spindle": spindle, "loom": loom}
    if len(sys.argv) < 3 or sys.argv[1] not in designs:
        sys.exit(__doc__)
    size = int(sys.argv[3]) if len(sys.argv) > 3 else 1024
    png(pathlib.Path(sys.argv[2]), weave(designs[sys.argv[1]](), size), size)
