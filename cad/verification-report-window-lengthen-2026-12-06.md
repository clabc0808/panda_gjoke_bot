# Verification — thigh window lengthen (1 mm, hip far end) — 2026-12-06

## Verdict: PASS

Independent check of the builder's fix (log
`thigh-window-lengthen-log-2026-12-06.md`). The builder was told to
revert the strip-fix slots and make ONLY one change: lengthen the HIP
window of the thigh plate by 1 mm at its far end, in Z only. That is
exactly what the files contain. No extra change was found.

## 1. Source diff vs the window-correction baseline (GitHub 7303601f)

Fetched `cad/leg-brackets.scad` at 7303601f and diffed against the
current file. The diff is **12 added lines, 0 removed, 0 changed**:
a comment block plus one cut in the thigh outboard branch —

```
translate([-8.22, -plate_t/2-0.5, -35.18])
    cube([16.44, plate_t+1, 1.0]);
```

Line count 717 → 729, matching the diff. The two WEB RELIEF slot
blocks are fully gone: `grep -i "relief|slot"` finds only the word
"slots" inside the new comment and a pre-existing Phase C comment
("Phase C must slot the wall", line 613). No slot geometry remains.

Resulting hip window: **16.44 (X) × 26.11 (Z), Z −9.07…−35.18**.
Near end −9.07 unchanged, X ±8.22 unchanged, far-end web now
**2.42 mm** (Z −35.18…−37.6, spacer-hole near edge −37.6).

## 2. thigh_plate.stl (1096 tris claimed — confirmed)

Re-exported from the current source with the OpenSCAD AppImage
(`-D 'part="thigh_plate"'`). Triangle-set comparison (5-decimal
rounding): **identical to the delivered STL, 0 triangles differ**
(md5s differ only by facet ordering/text — the meshes are the same).
vs the baseline re-export (1068 tris): the only differing triangles
are the pocket-floor faces at the hip window's far edge (−34.18 →
−35.18). Mesh health: **1 component, 0 non-manifold edges**,
bbox X ±14.97, Y ±1.47 (fillet on), Z −63.12…+14.97.

Ray-casting probes (X=0, Y=0 unless noted), all as expected:
- Hip window VOID at Z −9.5, −20, −34.0, −35.0, −35.1; **SOLID at
  −35.5, −36.0, −37.0, −37.5** (far-end web intact, 2.42 mm).
- Window X edges at Y=+1.0, Z=−20 and Z=−34.5 (inside the 1 mm
  extension): VOID for |X| ≤ 8.0, SOLID at |X| = 8.5 — X unchanged.
- Mesa clearance: mesa far end −33.67 (source: −(21.62+12.055));
  **35.18 − 33.67 = 1.51 mm** at the far end. This is the protruding
  web edge moved back 1 mm, as the user asked.
- Knee window VOID at −44.6, −50, −62.5; knee near-end web SOLID at
  −43 (no slot). Note: the knee window as cut spans −44.48…−69.59
  but the plate ends at −63.15, so it is clipped there — the
  builder log's "VOID −44.48…−69.59" is loose wording for the cut,
  not a mesh defect; beyond −63.15 there is simply no plate.
- Counterbore intact: VOID at r=4.0, Y=+1.0 (above the +0.5 floor);
  SOLID at r=4.0, Y=0.0 and r=5.5, Y=+1.0 — still **Ø10 × 1.0**.
  Shaft hole VOID at r=0 and r=2.0.

## 3. shin_plate_out.stl (900 tris claimed — confirmed)

Re-exported from the current source and from the baseline source.
Triangle-set comparison: **delivered = my re-export = baseline
re-export, 0 triangles differ** — the shin is exactly the
window-correction version. Mesh health: **1 component,
0 non-manifold edges**, bbox X ±15.00, Y ±1.50, Z −93.65…+12.51.
Probes: ankle window VOID at −45, −60, −69.0; web above its far end
SOLID at −44.0, −41 (no slot — this is where the strip-fix slot had
been); knee window VOID at +10, +12, SOLID at +5; counterbore intact
(VOID r=4.0 Y=+1.0, SOLID r=4.0 Y=0.0 and r=5.5 Y=+1.0).

## 4. Inboard plates — byte-identical

- `stl/thigh_plate_in.stl` md5 `f35bfc3bd454c4687434c03e47d45501`
- `stl/shin_plate_in.stl` md5 `a844835e4e9cac304526f4f3331ce45c`

Both match the window-correction versions exactly.

## 5. Other sources — untouched

- `sts3215.scad` md5 `0a465bdcc4f9d43db05cdf258ec23420` — matches
  GitHub 7303601f exactly.
- `panda-dimensions.scad` md5 `f2c06a9c48e0a79c0af4fb76bfe25013` —
  matches GitHub 7303601f exactly.

## 6. Match to the user's instruction

User: "extend the area by 1mm only" / "just removing that small
protruding part, and that is." The change is exactly one 1 mm
lengthening of the hip window at its far end, in Z only. No X
widening, no slots, no bridges, no sleeves, no counterbore change,
no fillet change, knee window and shin plate untouched. **No extra
change found — no FAIL.**

## Method note

Three of my first probe expectations were wrong, not the mesh:
(0,0,−44.48) sits exactly on the knee window's edge plane;
(0,0,−70.5) is past the plate end (−63.15); (0,0,−30) on the shin
is the solid middle web, not the ankle window (ankle window is
−44.48…−69.59), and (0,0,−37) is the Ø3.4 spacer screw hole at
Z=−36. All were re-probed with corrected expectations from the
source (`boss_clearance` calls, `boss_window_zc = 21.62`,
`thigh_plate_bot_z = −63.15`) and pass.

## Files checked

- `leg-brackets.scad` (diffed vs GitHub 7303601f)
- `stl/thigh_plate.stl`, `stl/shin_plate_out.stl` (re-exported and
  compared, probed, mesh-health checked)
- `stl/thigh_plate_in.stl`, `stl/shin_plate_in.stl` (md5)
- `sts3215.scad`, `panda-dimensions.scad` (md5 vs GitHub)

Not pushed to GitHub. Next: user prints ONE thigh plate to re-test
the fit.
