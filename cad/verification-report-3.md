# Panda robot CAD — Phase A fix-pass verification report (3rd round)

**Date:** 2026-12-03 (01:06–01:12 GMT)
**Verifier:** independent; did none of the fixes. All `.scad`/`README.md` read-only.
**Sources of truth:** `panda-cad-final-checklist-2026-11-30.md` (§G fix list, §B, §A9, §C4),
`verification-report-2.md` (the round-2 FAIL report).
**Method:** own re-exports with the project OpenSCAD AppImage
(`~/workspace/tools/squashfs-root/AppRun`, `QT_QPA_PLATFORM=offscreen`,
`-D pose=1` / `-D pose=0`) to `/tmp/v3/exports/`; own ASCII STL parser
(bbox, volume, vertex probes); own CGAL intersection for ankle∩foot
(`/tmp/v3/collide_foot_v3.scad` — round-2's script plus the +2.62° foot
counter-rotation, so it measures the current geometry).

## Verdict: PASS

All three round-2 failures are fixed, all seven round-2 new findings are
addressed, and no regression was found. The fix pass is complete as claimed.
(Note: per checklist §C1, byte-identity of STLs is not a stable property —
my re-exports differ in md5 from the packaged files but are mesh-identical:
same triangle counts, bboxes and volumes to 0.1 mm³. Mesh comparison is the
check, and it passes.)

## Per-item table (§G round-2 failures)

| # | Fix | Verdict | Evidence |
|---|---|---|---|
| G.11 | IP2326 "VERIFIED" gone from README + dimensions | **PASS** | No "VERIFIED" attached to IP2326 anywhere in either file. `panda-dimensions.scad` L321–322: "IP2326 dims NOT verified (four conflicting values) — PLACEHOLDER ONLY"; L340–345: "dims NOT VERIFIED (four conflicting values…)". README L215–219: "dims NOT verified (four conflicting values…)" and notes the old claim was wrong. FIT0538 still VERIFIED in both (README L227; dimensions L321, L352). The fix-log L836 mention of IP2326 "dims VERIFIED" is a sentence listing old false claims corrected, not a live claim. |
| G.13 | −2.62° foot tilt fixed | **PASS** | `skeleton.scad` L54–57 + L94–97: placeholder foot counter-rotated +2.62° about the ankle axis at home pose; joint angles UNTOUCHED at the MJCF keyframe values (L62–64: −36.09 / +78.39 / −44.92). Own re-export of skeleton-home: **Z min 0.00** (lowest vertex 0.0015 mm), **turret top 428.77**, `home_trunk_z = 163.62` (`panda-dimensions.scad` L153). Foot flat: sole vertices at Z = 0.002 span **X −76.25..+16.72 = 92.97 mm = full sole length on both feet**, with vertices at both the heel (X −76.25) and toe (X +16.72) ends — heel and toe both touching. Packaged `stl/skeleton-home.stl` is mesh-identical to my re-export (17,812 tris, same bbox, same volume 4,013,550.5 mm³). |
| G.18 | README D1 + dimensions D1 carry §B re-run values | **PASS** | README D1 (L90–107): knee 35° **4.51 (90%)**, 45° **5.73 (115% — OVER rated)**, home knee **8.83 (177%)**, hip roll level **7.70** / 10°-list **5.79**, CoM **~193 mm** (203 with C1), "7.7 -> ~11 transient scaling is **NOT valid** (§B5)", "hip roll with C1 ~7.2" **unverified**. `panda-dimensions.scad` D1 comment (L27–31) carries the same §B values (4.51, 5.73 OVER, 8.83, 7.70/5.79, ~193) and states the x1.43/x0.78 scaling is superseded and the 7.7 -> ~11 scaling NOT valid. No "~10.7" or "~6.3" anywhere in either file. Caveat (see note below): the superseded figures survive only inside sentences explicitly labelling them wrong/superseded. |

**Note on G.18 "no trace":** the strings `x1.43/x0.78` (dimensions L29),
`~37 mm`/`~26 mm` (README L91–92, "both wrong"), `7.7 -> ~11` (README L100,
"NOT valid") and `~7.2` (README L106, "unverified") still appear, but only as
explicitly refuted history, never as operative values. Read strictly literally
the task asked for no trace at all; in substance the superseded scaling is
gone as a claim. Flagged here so the coordinator can decide whether literal
removal is wanted — I do not count it as a failure.

## Round-2 new findings

| # | Finding | Verdict | Evidence |
|---|---|---|---|
| N2 | 608ZZ premise NOT confirmed, both files | **PASS** | README D7 (L160–165): "The 'Duck used 608ZZ seats' premise is **NOT confirmed** (§A9: no Ø22 … only clean feature is a Ø33 pocket…)". `panda-dimensions.scad` L250–254: same, "Check the Onshape source / Duck print files in Phase C". |
| N4 | `sts3215.scad` boss comments vs geometry | **PASS** | Header L13–17 and body comment L33–35 now say the top boss is "modelled FLUSH with the top-face plane (its cube sits at Z −1.5..0, inside the case) … modelled body is 33.5 deep overall, not 35", with the physical-unit 1.5 mm-proud check flagged. Matches the geometry (round 2 verified the flush model). |
| N5a | Trunk-top clearance 1.07 (not 0.93) | **PASS** | `fix-notes-b2.md` L124 and `fix-log-2026-12-02.md` L521 both now read "1.07 clear". |
| N5b | Upper-shelf ghosts +16 (not +13) | **PASS** | `fix-notes-c2.md` L121 and `fix-log-2026-12-02.md` L791 both now read "ghosts top out at +16 abs". |
| N5c | Top-plate pitch-body clearance ~1.0 mm (not ~1.5) | **PASS** | `leg-brackets.scad` header L267: "swept top corners (~16.0 max) by ~1.0 mm". No "~1.5" clearance claim remains (remaining "1.5"s are counterbore/web dimensions). |
| N7 | TinyF side-passage routing in README Phase C list | **PASS** | README L323–328: "TinyF pocket vs front cable channel (§C4): two side passages of 27 mm each … over/under impossible … Route the TinyF cable through a 27 mm side passage". |

## Regression checks

| Check | Result |
|---|---|
| Re-export skeleton-home vs packaged `stl/skeleton-home.stl` | **Match.** 17,812 tris each; bbox X −81.25..105.95, Y ±132.60, Z 0.00..428.77; volume 4,013,550.5 mm³ both. (md5 differs — ASCII float formatting only, per §C1.) |
| Re-export skeleton-zero vs packaged `stl/skeleton-zero.stl` | **Match.** 17,820 tris each; bbox X −74.65..105.95, Y ±132.60, Z −3.07..461.27; volume 4,013,559.9 mm³ both. |
| Ankle servo ∩ foot overlap (foot now rotated) | **7,335.2 mm³ both feet** (own CGAL intersection, +2.62° foot rotation included; bbox X −51.66..−31.66, Y ±113.65, Z 31.24..39.00) — matches the README D4 claim "~7,335 mm³ (was 7,327)". Phase D real-recess requirement still recorded in README D4 (L136–137). |
| G.2 spot-check | `leg-brackets.scad` L73–74: `plate_inner_gap = 35`, `plate_centre_y = -17.5`. Intact. |
| G.5 spot-check | `roll_to_pitch_l()` L296 + `roll_to_pitch(s)` mirror L343–347. Intact. |
| G.7 spot-check | `trunk-mount-plate.scad` L29–35: upper −3, mid −38, 10.3 mm plenum. Intact. |
| G.12 spot-check | `panda-dimensions.scad` L141: `ankle_to_sole = 38.82`. Intact (line number shifted from round-2's L138 by header edits; value unchanged). |
| G.16 spot-check | `head-mount-plate.scad` L72–74: pocket 30.5×27; lugs horizontal along X at the servo base; tab span 32.1; "DO NOT PRINT the lugs until the servo is measured". Intact. |

## Anything new

Nothing. No new geometry defect, stale claim, or regression found in this
round. Two trivial observations, neither a finding:

- My skeleton-home volume (4,013,550.5 mm³) differs ~8 mm³ from round 2's
  reported 4,013,558.9 — parser rounding, not a deliverable change: packaged
  and re-exported files agree exactly with each other under my parser.
- The fix-log's "16 vertices below 0" wording from round 2 is now 8 unique
  sole-corner vertices at Z = 0.002 (4 per foot: heel/toe × 2 Y positions) —
  the expected signature of a flat sole, not a discrepancy.

## What was NOT re-checked

Through-range joint sweep (still owed, as before); the full collision suite
(only ankle∩foot re-run — it is the one whose geometry changed); any
physical-unit measurement (§E). No `.scad` or `README.md` file was modified
by this verification; all scratch work is in `/tmp/v3/` (exports, mesh
script, collision `.scad` + STL).
