"""Check a single opaque base-color PNG against nearly solid UV islands. Requires Pillow."""
import argparse
import json
import math
from pathlib import Path
import sys
from PIL import Image


def vector(values, length, limit):
    return (isinstance(values, list) and len(values) == length and
            all(type(x) in (int, float) and 0 <= x <= limit for x in values))


def samples(data, gamma):
    if not isinstance(data, list) or not data:
        raise ValueError("expected a nonempty array of objects")
    for i, row in enumerate(data):
        if not isinstance(row, dict):
            raise ValueError(f"object {i}: expected a dictionary")
        name = row.get("name", f"object {i}")
        uv, faces, rgb = row.get("uv"), row.get("uft"), row.get("rgb")
        if not vector(rgb, 3, 255):
            raise ValueError(f"{name}: expected rgb in [0,255]")
        if not isinstance(uv, list) or not uv or not all(vector(v, 2, 1) for v in uv):
            raise ValueError(f"{name}: expected normalized [u,v] pairs")
        if not isinstance(faces, list) or not faces:
            raise ValueError(f"{name}: missing UV triangles")
        target = [255 * (v / 255) ** (1 / gamma) for v in rgb]
        for index, tri in enumerate(faces, 1):
            if (not isinstance(tri, list) or len(tri) != 3 or
                    not all(type(j) is int and 1 <= j <= len(uv) for j in tri)):
                raise ValueError(f"{name} face {index}: expected three 1-based UV indices")
            (a, b), (c, d), (e, f) = (uv[j - 1] for j in tri)
            area = abs((c-a)*(f-b) - (e-a)*(d-b)) / 2
            if not area:
                raise ValueError(f"{name} face {index}: zero-area UV")
            yield name, (a+c+e)/3, (b+d+f)/3, area, target


def check(args):
    data = json.loads(args.json.read_text(encoding="utf-8-sig"))
    with Image.open(args.png) as im:
        w, h = im.size
        if im.format != "PNG" or im.mode != "RGB" or "transparency" in im.info:
            raise ValueError("expected an opaque 8-bit/channel RGB PNG")
        if args.size and (w, h) != (args.size, args.size):
            raise ValueError(f"unexpected dimensions: {w}x{h}")
        pixels = im.load()
        count = hits = 0
        total = errors = correct = 0.0
        worst = (-1, None)
        for name, u, v, area, ref in samples(data, args.gamma):
            x, y = min(w-1, int(u*w)), min(h-1, int((1-v)*h))
            delta = sum(abs(p-q) for p, q in zip(pixels[x, y], ref)) / 3
            count += 1
            total += area
            errors += area * delta
            if delta <= args.tolerance:
                hits += 1
                correct += area
            if delta > worst[0]:
                worst = (delta, name)
    print(f"{w}x{h} objects={len(data)} triangles={count} gamma={args.gamma:g}")
    print(f"Area-weighted MAE={errors/total:.3f}/255, worst={worst[0]:.3f} ({worst[1]})")
    print(f"Within {args.tolerance:g}/255: samples={hits/count:.3%}, area={correct/total:.3%}")
    if min(hits/count, correct/total) < args.min_pass:
        raise ValueError("check UV layout, V direction, color transform and bake dimensions")
    print("PASS centroid sample test only")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("json", type=Path, help="array of {name,rgb,uv,uft}, 1-based UV triangles")
    p.add_argument("png", type=Path)
    p.add_argument("--gamma", type=float, required=True, help="1 for encoded RGB or 2.2 for linear RGB with gamma 2.2 output")
    p.add_argument("--size", type=int, help="required square edge length, if specified")
    p.add_argument("--tolerance", type=float, default=12, help="maximum mean absolute RGB error per sample")
    p.add_argument("--min-pass", type=float, default=.99, help="minimum fraction for both sample count and UV area")
    args = p.parse_args()
    if not (0 < args.gamma and math.isfinite(args.gamma) and 0 <= args.tolerance <= 255 and
            0 <= args.min_pass <= 1 and (args.size is None or args.size > 0)):
        p.error("invalid gamma, threshold or dimensions")
    try:
        check(args)
    except (OSError, ValueError, Image.DecompressionBombError, OverflowError) as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
