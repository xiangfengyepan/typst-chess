#!/usr/bin/env python3
"""Builds data/puzzles.bin from the Lichess puzzle database (CC0).

    curl -O https://database.lichess.org/lichess_db_puzzle.csv.zst
    pip install zstandard
    python data/build.py lichess_db_puzzle.csv.zst

Keeps puzzles rated MIN_RATING and up, spread evenly over 100-point rating
bands (the best-rated ones in each band by popularity and number of plays), and
writes them sorted by rating as fixed-size records, so Typst can binary-search
a rating range and pick one in constant time.

Record layout (RECORD bytes, big-endian; squares: a1 = 0 … h8 = 63):

  0  8  occupancy bitboard, bit 63-i set when FEN square i is occupied
        (FEN order: a8 = 0, b8 = 1, … h1 = 63)
  8  16 piece codes, one nibble per occupied square in FEN order, high nibble
        first: 1-6 = white P N B R Q K, 9-14 = black p n b r q k
  24 1  bit 0: side to move is black; bits 1-4: castling K Q k q
  25 1  high nibble: en-passant file + 1 (0 = none); low nibble: number of plies
  26 1  fullmove number (capped at 255)
  27 20 solution, 10 plies x 2 bytes: from << 9 | to << 3 | promo
        (promo 0 = none, 1-4 = n b r q). The first ply is the opponent's move.
  47 2  rating
  49 4  Lichess puzzle id, base 62 (0-9 A-Z a-z)
  53 4  theme bits, see THEMES (bit i = THEMES[i])
"""
import csv
import io
import os
import struct
import sys
from collections import defaultdict

import zstandard

RECORD = 57
BUDGET = 3_000_000  # bytes
MIN_RATING = 1500
MAX_PLIES = 10
ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
PIECES = {c: i + 1 for i, c in enumerate("PNBRQK")} | {c: i + 9 for i, c in enumerate("pnbrqk")}
PROMO = {"": 0, "n": 1, "b": 2, "r": 3, "q": 4}
# Order matters: src/puzzle.typ has the same list.
THEMES = [
    "mate", "mateIn1", "mateIn2", "mateIn3", "mateIn4", "mateIn5", "fork", "pin",
    "skewer", "sacrifice", "discoveredAttack", "doubleCheck", "deflection", "attraction",
    "clearance", "interference", "intermezzo", "xRayAttack", "hangingPiece", "trappedPiece",
    "capturingDefender", "quietMove", "defensiveMove", "zugzwang", "promotion",
    "backRankMate", "smotheredMate", "kingsideAttack", "exposedKing", "opening",
    "middlegame", "endgame",
]


def sq(name):
    return (ord(name[0]) - 97) + 8 * (int(name[1]) - 1)


def encode(row):
    board, stm, castling, ep, _half, full = row["FEN"].split()
    occ = 0
    nibbles = []
    i = 0
    for ch in board.replace("/", ""):
        if ch.isdigit():
            i += int(ch)
        else:
            occ |= 1 << (63 - i)
            nibbles.append(PIECES[ch])
            i += 1
    assert i == 64 and len(nibbles) <= 32
    nibbles += [0] * (32 - len(nibbles))
    packed = bytes(nibbles[k] << 4 | nibbles[k + 1] for k in range(0, 32, 2))
    flags = (stm == "b") | sum(1 << (k + 1) for k, c in enumerate("KQkq") if c in castling)
    epf = 0 if ep == "-" else ord(ep[0]) - 96
    moves = row["Moves"].split()
    words = [sq(m[:2]) << 9 | sq(m[2:4]) << 3 | PROMO[m[4:]] for m in moves]
    words += [0] * (MAX_PLIES - len(words))
    pid = 0
    for ch in row["PuzzleId"]:
        pid = pid * 62 + ALPHABET.index(ch)
    themes = set(row["Themes"].split())
    tbits = sum(1 << k for k, t in enumerate(THEMES) if t in themes)
    rec = (
        struct.pack(">Q", occ) + packed
        + bytes((flags, epf << 4 | len(moves), min(int(full), 255)))
        + struct.pack(">" + "H" * MAX_PLIES, *words)
        + struct.pack(">HII", int(row["Rating"]), pid, tbits)
    )
    assert len(rec) == RECORD
    return rec


def quality(row):
    return (int(row["Popularity"]), int(row["NbPlays"]), -int(row["RatingDeviation"]))


def main(path):
    bands = defaultdict(list)
    stream = zstandard.ZstdDecompressor().stream_reader(open(path, "rb"))
    for row in csv.DictReader(io.TextIOWrapper(stream, encoding="utf-8")):
        rating = int(row["Rating"])
        if rating < MIN_RATING or len(row["Moves"].split()) > MAX_PLIES:
            continue
        if len(row["PuzzleId"]) != 5 or int(row["Popularity"]) < 50 or int(row["RatingDeviation"]) > 110:
            continue
        bands[rating // 100].append(row)

    # Equal share per band; a band with too few puzzles gives its rest to the others.
    total = BUDGET // RECORD
    keys = sorted(bands)
    quota = {}
    left, open_ = total, list(keys)
    while open_:
        share = left // len(open_)
        small = [k for k in open_ if len(bands[k]) <= share]
        if not small:
            for k in open_:
                quota[k] = share
            break
        for k in small:
            quota[k] = len(bands[k])
            left -= len(bands[k])
            open_.remove(k)

    chosen = []
    for k in keys:
        rows = sorted(bands[k], key=quality, reverse=True)[: quota[k]]
        chosen += rows
        print(f"{k * 100}-{k * 100 + 99}: {len(rows)} of {len(bands[k])}", file=sys.stderr)
    chosen.sort(key=lambda r: (int(r["Rating"]), r["PuzzleId"]))

    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "puzzles.bin")
    with open(out, "wb") as f:
        for row in chosen:
            f.write(encode(row))
    print(f"{len(chosen)} puzzles, ratings {chosen[0]['Rating']}-{chosen[-1]['Rating']}, "
          f"{os.path.getsize(out)} bytes -> {out}", file=sys.stderr)


if __name__ == "__main__":
    main(sys.argv[1])
