# Verification report — shin plate fix — 2026-12-06

**Verdict: PASS — shin_plate_out.stl is printable as delivered.**

Verified independently from source: my own OpenSCAD re-exports (quoted `-D 'part="shin_plate_out"'` / `'part="shin_plate_in"'`) are mesh-identical to the delivered STLs (vertex-set symdiff 0; 908 / 500 tris), and all measurements below are from my own mesh parsing and point-in-solid ray casting — not the builder's log. Pre-fix reference is the Dec 5 zip (`panda-cad-phase-a-redesigned-2026-12-05.zip`); its STLs match the builder's /tmp prefix copies byte-for-byte.

## 1. Counterbore — PASS

Ø10 x 1.0 mm on the OUTER face of the shin outboard plate only, centred on the Ø6 knee-axis shaft hole (Z=0). Confirmed: r=5.0 vertices at Y=+1.5 (rim, 194 verts) and Y=+0.5 (floor, 184 verts); knee shaft hole r=3.0 intact with rims at the counterbore floor (Y=+0.5, 152 verts) and the bottom face (Y=−1.5, 129 verts). Ankle shaft hole (Z=−78.65) intact, 294 verts at r=3.0. Engagement 0.40 → ~1.40 mm follows from the geometry (horn Ø9 boss seats into the Ø10 counterbore, 1.0 deeper). The 4x blind horn pilots (Ø2.8, Ø14 PCD, Y +1.5..−0.5, 2 mm deep) are all present and intact.

## 2. Counterbore-to-pilot wall (0.6 mm) — PASS, thin but acceptable

Point-in-solid probes at r=5.3 (mid-wall: counterbore edge 5.0, pilot edge 5.6) toward all four pilots, at Y=+1.0, 0.0 and −1.0: all SOLID. 45° probes SOLID. Voids (counterbore, shaft hole, pilot bores) all EMPTY; below the pilot bottoms SOLID. The wall is real, full 3 mm thick, and present at every depth.

Judgement: 0.6 mm is acceptable for FDM here. (a) It is the same class as the design's existing 0.67 mm window-to-pilot wall — I probed that one too (Z=8.7, between window edge 9.07 and pilot edge 8.4) and it reads SOLID at Y=+1.0 and 0.0; the design already relies on a wall this thin, and the thigh plates carrying it are already being printed. (b) A 0.4 mm nozzle prints a ≥0.5 mm wall as a single perimeter; 0.6 mm is above that floor. (c) The wall is a web between two voids, not a free-standing feature — it cannot flex or snap off. (d) Failure mode is benign: if it printed through, the counterbore would only notch the top 1 mm of a blind pilot; the M3 horn screw still seats and the horn still bolts on. The brief's "~2 mm" was the distance to the pilot centres (7.0 − 5.0), not the edge-to-edge wall — the builder's 0.6 mm is the correct figure.

## 3. Pocket widening — PASS

Strip-pocket floor outer edge now |X|=12.38 on both knee and ankle pockets (was 11.88), inner edge still ±6.46. Probes inside the pocket recess (Y=−1.0): X=±12.0/12.2 at Z=−50 read EMPTY in the new mesh and SOLID in the pre-fix mesh — the widening is real. LUOSI bosses reach |X|=11.90, so clearance is now 0.48 mm. Plate-edge wall 2.62 mm (X=13.0 SOLID); 1.4 mm web above the pocket floor intact (Y=+1.0 SOLID at X=12.0). Window |X|=7.22 intact (59 knee / 37 ankle verts); spacer holes r=1.7 at Z=−22/−36 intact; window-to-pilot wall 0.67 mm intact (see §2). The ankle servo is the one that needs it (far-end bosses at plate Z=−45.90, inside the ankle pocket span −72.92..−43.99); the knee widening only extends the already-clipped top notch by ~0.7 mm in Z (floor max Z 9.13) — cosmetic, web intact.

## 4. Inboard plate — PASS (unchanged)

`shin_plate_in.stl` is byte-identical to the pre-fix file (md5 a844835e4e9cac304526f4f3331ce45c), identical vertex set, 500 tris. Plain, no pockets, no counterbore — not re-exported, as claimed.

## 5. Scope — PASS

Roll cheek STLs (`roll_to_pitch.stl`, `roll_to_pitch_r.stl`) byte-identical to the pre-fix zip. Diff of `leg-brackets.scad` vs the zip shows only the already-verified thigh fixes plus the shin counterbore and the two `extra_w=0.5` calls. `sts3215.scad` untouched since the thigh pass; corrected hole positions still in place (top +8.3/+29.0, bottom +8.3/+32.75, per `panda-dimensions.scad`).

## 6. Global mesh — PASS

`shin_plate_out.stl`: 908 tris (was 780), bbox X −15.00..15.00, Y −1.50..1.50, Z −93.65..13.13 — identical to pre-fix. (Note: the Z span is 106.78, not 108.65, because the mesa window clips the rounded top — pre-existing, unchanged; the 108.65 span belongs to the plain inboard plate.) Volume 6974.35 (was 7075.61), Δ −101.26 mm³ vs analytic −100.94 (counterbore 50.27 + pocket widening 50.67) — within faceting. 0 non-manifold edges, 1 component. Vertex diff old-vs-new: 106 added / 42 removed, all inside X ±12.38, Z −72.92..9.13 (counterbore + pocket regions only).

## Notes (not blockers)

- The builder's log states the pocket probes "changed SOLID -> EMPTY" without giving the Y; at Y=+1.0 (above the pocket floor) the widened strip still reads SOLID — that is the 1.4 mm web, correct. The change is confirmed at pocket depth (Y=−1.0).
- Roll cheek still shares both shortfalls (0.40 mm engagement, 0.02 mm pocket shortfall) — left for a later pass, as instructed.
- Shin plates stay on hold for printing until the thigh reprint passes — this fix does not change that.
