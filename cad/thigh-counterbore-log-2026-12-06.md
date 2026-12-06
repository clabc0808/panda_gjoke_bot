# Thigh-plate spline counterbore — fix log 2026-12-06

## Problem (physical fit test, 2026-12-06)

The first printed outboard `thigh_plate` does not let the hip servo's horn
grip: the spline stub is 3.4 mm tall and the plate is 3 mm thick, so only
**0.40 mm** of spline engages the horn recess. The user reports the
engagement is not enough and asks for 1 mm more. This is the exact failure
the `FIT RISKS` note in `leg-brackets.scad` prescribed a fix for:
counterbore the plate outer face at the joint.

## Fix

`leg-brackets.scad`, `thigh_plate()` only, outboard plate only:

- Counterbore on the **outer face**, centred on the 6 mm hip-axis shaft
  hole: **10 mm diameter × 1.0 mm deep**. The horn's 9 mm boss (0.5 mm
  radial clearance in the 10 mm bore) seats 1 mm deeper, so spline
  engagement goes **0.40 mm → ~1.40 mm**.
- The counterbore is a cylinder `d=10, h=1.5` from `Y = plate_t/2+0.5`
  (same overshoot pattern as the shaft hole), cutting the outer 1.0 mm
  of the plate; the web under the counterbore floor is 2.0 mm.
- The header `FIT RISKS` note and the `thigh_plate` module comment now
  record the fix.

## What did NOT change

- Gap (35) and centre (-17.5): untouched.
- 6 mm shaft hole, M3 spacer hole (z=-39.3), strip pockets + mesa
  window: untouched.
- Inboard plate (`thigh_plate_in`): untouched — the back-shaft pivot
  needs no counterbore. Its STL was not re-exported.
- No other file touched (only `leg-brackets.scad` and
  `stl/thigh_plate.stl` modified).

## Clearance checks (by the numbers, before cutting)

- Boss window near edge: 9.07 mm from the shaft. Counterbore edge:
  5.0 mm. Clearance **4.07 mm** — the counterbore cannot break into
  the window.
- Strip pockets: nearest X 6.46 mm from the shaft axis, and they are
  cut from the inner face (Y ≤ +0.1) while the counterbore is on the
  outer face (Y ≥ +0.5). No overlap in X or Y.
- M3 spacer hole (z=-39.3, Ø3.4): 34.3 mm from the counterbore edge.
- Knee-servo boss clearance (window Z -69.59..-44.48): 39.5 mm away.
- No horn pilots exist on the thigh plate, so there is nothing for the
  counterbore to break into there (unlike the shin plate, where a solid
  pocket would break through the pilots — not the case here).

## Verification (mesh, new `thigh_plate.stl` vs the pre-fix export)

Exported with the standard command
(`QT_QPA_PLATFORM=offscreen ... AppRun -o stl/thigh_plate.stl
-D part="thigh_plate" leg-brackets.scad`), ASCII STL.

| Check | Result |
|---|---|
| Triangles | 372 → 500 (+128, the counterbore) |
| Volume | 4007.15 → 3957.07 mm³, delta −50.08 (expected −50.27 = −π·(5²−3²)·1.0; 0.4% shortfall is the $fn=32 faceting) |
| Bounding box | X −15..+15, Y −1.5..+1.5, Z −63.15..+15 — identical to before; dims 30.00 × 3.00 × 78.15 |
| Connected components | 1; 0 non-manifold edges of 750 |
| Counterbore | 32 vertices at Y=+0.5, r=5.0 (floor) and 32 at Y=+1.5, r=5.0 (rim): exactly Ø10 × 1.0 deep, on the outer face |
| Shaft hole | Wall vertices at r=3.0, Y −1.50..+0.50; bore empty (0 vertices at r<2.5) — the 6 mm hole is intact through the plate below the counterbore floor |
| Pockets/window | All 158 old vertices outside the counterbore region present in the new mesh; 0 new vertices outside it — the change is confined to the counterbore |

## Next

Reprint `thigh_plate` (2 copies, one per leg) and repeat the fit test:
the horn boss should seat in the counterbore and the horn should grip
the spline. If the fit passes, the shin plates (which carry the same
pocket/window design) can be printed next.
