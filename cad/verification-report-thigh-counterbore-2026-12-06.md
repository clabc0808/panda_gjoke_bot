# Verification — thigh-plate spline counterbore (2026-12-06)

**Verdict: PASS.** The fix is correct, confined to the counterbore, and the
mesh is healthy. Reprint `thigh_plate` (2 copies) and repeat the physical
fit test.

## What was checked (independently, from the source files)

The verifier re-exported `leg-brackets.scad` itself
(`QT_QPA_PLATFORM=offscreen ... AppRun -o thigh_plate-mine.stl
-D part="thigh_plate" leg-brackets.scad`) and measured the meshes directly
with a Python parser. The pre-fix `thigh_plate.stl` was extracted from
`panda-cad-phase-a-redesigned-2026-12-05.zip` to `/tmp` for comparison.
Nothing in the CAD folder was modified by the verifier.

## 1. Counterbore geometry — PASS

- **Diameter exactly Ø10:** 64 vertices at r = 5.000 around the shaft axis
  (X=0, Z=0), 32 at the rim, 32 at the floor.
- **Depth exactly 1.0 mm:** floor vertices at Y = +0.5, rim at Y = +1.5
  (the outer face). Floor annulus spans r = 3.0–5.0.
- **On the outer face, centred on the shaft hole:** yes — concentric with
  the 6 mm shaft hole, opening on Y = +1.5.

## 2. Shaft hole + engagement — PASS

- **6 mm shaft hole intact:** wall vertices at r = 3.0 span Y = −1.5..+0.5
  (through the plate below the counterbore floor).
- **Bore empty:** 0 vertices with r < 2.99 above Y = +0.5 — nothing
  blocks the spline.
- **Effective engagement ~1.40 mm:** spline stub 3.4 − plate 3.0 = 0.40 mm
  protrusion, plus the horn's 9 mm boss now seats 1.0 mm deeper in the
  Ø10 bore (0.5 mm radial clearance). This is the 1 mm more the user
  asked for.

## 3. No break into neighbouring features — PASS

Vertex-set diff, new vs pre-fix: 88 added, 24 removed — **all** inside the
counterbore region (r ≤ 5.01, Y 0.5–1.5 around the shaft). Zero added and
zero removed outside it, and zero old vertices outside the region are
missing. Therefore:

- Boss window (near edge 9.07 from shaft; counterbore edge at 5.0 —
  4.07 mm clear): untouched.
- Strip pockets: untouched (and on the inner face, Y ≤ +0.1, no Y
  overlap with the counterbore).
- M3 spacer hole (z = −39.3): wall vertices intact, full through-hole
  (Y −1.5..+1.5).

## 4. Nothing else changed — PASS

- Bounding box identical: X −15..+15, Y −1.5..+1.5, Z −63.15..+15 →
  **30.00 × 3.00 × 78.15**.
- Volume 4007.16 → 3957.07 mm³, delta **−50.08** (analytic −50.27 =
  −π·(5²−3²)·1.0; 0.4% shortfall is the $fn=32 faceting).
- Triangles 372 → 500 (+128, the counterbore).
- `leg-brackets.scad` diff vs the zip's pre-fix copy: only the counterbore
  cylinder + the FIT RISKS / module comments. Gap (35) and centre (−17.5)
  untouched.
- `thigh_plate_in.stl` is byte-identical to the pre-fix version (same
  md5) — the inboard plate is untouched, as specified.

## 5. Mesh health — PASS

- 750 edges, **0 non-manifold** (every edge shared by exactly 2 triangles).
- **1 connected component.**

## 6. Addresses the user's finding — PASS

The physical test found the horn could not grip on 0.40 mm of spline.
The counterbore lets the horn boss seat 1 mm deeper, giving ~1.40 mm
engagement — exactly the 1 mm more requested. The remaining step is
physical: reprint and re-test the fit.

## Notes (not findings)

- The builder's `thigh_plate.stl` and the verifier's re-export have
  different md5 hashes but **identical vertex sets, triangle sets, and
  volume (diff 0.0)** — facet ordering only, not a geometry difference.
  The builder's STL is a faithful export of the current `.scad`.
- The same 0.40 mm engagement exists at the other joints (shin plates,
  roll_to_pitch cheek) — if the reprint passes, the same counterbore
  should be considered there before those parts are printed. Not part
  of this fix; flagged for the next step.
