# Panda Robot — legged home agent on STS3215 servos

A small **walking panda robot** that lives in the house: it walks, sees, hears,
talks, and runs a home-agent brain. Built on the **Open Duck Mini v2**
architecture (Antoine Pirrone's open-source biped) with a panda body, a
Raspberry Pi 5 brain, and a Kendryte K230 vision co-processor as its eyes.

Design mass target ~2.1 kg (3 kg hard ceiling — the servo torque budget).
This repo holds the proposal, the current build status, the shopping list,
and the detailed assembly/wiring design.

![The panda — front, the proposed design: camera-lens eyes, smiling speaker grille, short legs](images/panda-look-master-front.svg)

![The panda — back: rounded trunk shell (the flat panel only existed for the old Sipeed plate and went with it, 2026-11-17), magnetic charging port on the back of the head (lidar placement parked)](images/panda-look-master-back.svg)

## The idea

- **Body:** Open Duck Mini v2 legged platform — 14 bus servos, RL walking
  policy retrained for the panda's mass distribution (duck policies do not
  transfer directly).
- **Brain:** Raspberry Pi 5 (8 GB, already owned) running the Hermes home
  agent (OpenClaw fallback). LLM via OpenRouter; speech-to-text on the
  household Jetson (Whisper). The walking/safety layer runs independently of
  the agent — if the brain crashes, the legs don't.
- **Eyes:** Kendryte **K230 with two small cameras** — a stereo pair at the
  panda's eye positions. Face detection/tracking runs on the K230 itself; it
  sends results to the Pi over UART, so vision costs the Pi nothing.
- **Voice out:** MAX98357A I2S amp + 4 Ω 3 W waterproof speaker.
- **Power:** 4 × high-drain 18650 in 2S2P (7.4 V, ~44 Wh), HW-391 balanced
  BMS, CR3520 5 V buck for the Pi (decided 2026-11-17, supersedes the
  Pololu). Charging is **magnetic, not plug-in**: a
  charging cable connects to one half of a pre-wired magnetic pogo pair
  (already bought); the other half sits on the robot and feeds the IP2326
  charger inside. The halves touch → it charges. A printed holder keeps the
  cable-side half in place — no dock electronics. Hand-park for now;
  self-docking comes later.

## Look & proportions — design target (locked 2026-11-16)

Reference renders (local project files): `panda-look-master-front.webp`,
`panda-look-master-angle.webp`, `panda-look-master-stretched.webp`.

- **Style:** robotic hard panels, visible screws and servo joints.
  **No plush/soft shell** — rejected on weight.
- **Total height ~35 cm** (locked target — the corrected CAD geometry measures **~390 mm** to the head top and the 35 cm figure is unachievable; the height stays provisional, see the final checklist in [cad/](cad/)). Head ~15 cm, trunk ~9–10 cm, legs 11–13 cm.
- **Head:** oversized (about half the height), hollow panel shell so the
  size costs almost no weight. White face panel, black round ears.
  Slightly slimmer front-to-back (approved 2026-11-19): slimmed at the
  back only, keeping the 70 mm stereo baseline; the crown is not slimmed
  until the Flex mic ring is measured; exact depth set at CAD.
- **Eyes are the cameras:** one lens centred in each black eye patch —
  CanMV K230 (full-size) + two small cameras behind the patches.
  Eye spacing sets the stereo baseline.
- **Ears** ride on the MG90S servos (they wiggle). **Microphone array:**
  a ReSpeaker Flex circular ring on the head (processor board in the
  trunk); ear mics stay parked for later — he already owns small mics.
- **Mouth:** a small smiling slot, doubling as the speaker grille.
- **Trunk:** white belly panel over the Pi 5 + 2S2P pack; short black stub
  arms, fixed (no servos). A small horizontal slot in the tummy panel is
  the TinyF rangefinder's window (2026-11-21).
- **Legs: under 15 cm as a whole** (hip to floor, foot included) — the
  floor is set by stacking three STS3215 bodies per leg, not by the links.
  Legs must read shorter than the trunk. **Small-step gait** is the design
  assumption — no big strides needed. Full knee extension is a standing
  pose (+~2–3 cm), not the walking posture.
- **Feet:** big, flat, black, with the soft sole layer (neoprene) under.
- **Colours:** black / white PLA Matte (on hand).

## Key design decisions (all settled 2026-11-15)

| Area | Decision |
|---|---|
| Servos | 14 × Feetech STS3215-C001 **7.4 V** (5 per leg, 4 neck/head) + 2 × MG90S ear servos |
| Servo control | Waveshare Bus Servo Adapter (A), USB/UART from the Pi |
| IMU | Adafruit BNO055 (STEMMA QT 4646) in the trunk — the Duck's native IMU |
| Feet | 4 × SS-10 pin-plunger contact switches, 2 per foot |
| Battery monitor | INA226 ±20 A module (already owned) |
| Forward ranging | Yahboom TinyF laser rangefinder (already owned) inside the trunk, behind a small open slot in the tummy front panel — the walking-direction collision reflex (decided 2026-11-21) |
| 5 V rail | CR3520 fixed-5 V buck ×2 (one spare; bench-test first: 6.0 V in, 3–4 A load, hold ≥4.9 V; Pololu D36V50F5 is the fallback) |
| Eyes | **K230 + 2 cameras** (stereo), UART results link to Pi GPIO 14/15 |
| Charging | Magnetic pogo pair inlet (bought for the old wheeled dock, reused); hand-park now, self-dock later |
| Not fitted (v1) | Lidar (weight), cliff sensors |

Superseded plans, for the record: an earlier wheeled self-balancing design
(2 × GIM4305 + GDZ34, 6 S pack, CAN HAT) was dropped on 2026-11-15 in favour
of the legged build; a Waveshare IMX219-83 stereo board for the eyes was
dropped because it does not physically fit the 104 mm head — the K230 pair
replaces it.

## Status — what we have now (2026-11-15)

- **Bought:** 4 × high-drain 18650 cells (30 A class); 3 × 6804ZZ bearings
  (hip-roll ×2, head-roll ×1) + tools; ReSpeaker Flex XVF3800 Circular-4
  mic array (2026-11-17); GC2093 eye-camera pair for the K230
  (72°, CSI0/CSI1 expansion, 2026-11-20).
- **Reported done / in cart (checkout pending):** the 14 STS3215 servos,
  MG90S ears, Waveshare adapter, BNO055 + cable, SS-10 foot switches,
  M3 heat-set inserts (M3×5×5 ×50), M3 screw assortment, cable wrap/Dupont/USB.
- **Still to buy:** HW-391 BMS (pre-soldered-leads variant), CR3520 buck
  ×2 (Taobao ¥27.72 ea; bench-test first — Pololu buck is the fallback),
  2S cell holders (series, 3-wire), IP2326 charger board, rocker
  switch, XT30 pre-wired pairs, Wago 221s, Loctite 243, 2 × 64 GB A2
  microSD, Pi 5 Active Cooler, sole material (3 mm neoprene sheet
  recommended).
- **Already owned:** Pi 5 8 GB, Bambu Lab A1 mini (prints the shells),
  INA226, Yahboom TinyF laser rangefinder, Sipeed mic array, **CanMV K230
  (full-size — measured **88 × 55 mm** 2026-12-05, holes Ø3.0, spacing
  78×49; the drawing's 85×56 is wrong on the outline but the hole
  spacing matches the CAD)**, PLA
  (black/white/pink matte).
- **Design:** assembly + wiring design complete (see
  [assembly-design.md](assembly-design.md)); weight estimate 2.2–2.4 kg.
  Panda trunk is a redesign around the Pi 5 + pack; legs/hips/neck carry
  over from the Duck; head adapts the existing panda v3.5/v3.6 CAD.
- **Not started:** MJCF model, walking-policy training.
- **CAD Phase A (skeleton) DONE and independently verified 2026-12-05 — ready to print** (sources + docs in [cad/](cad/); the print zip is in the project files). Bench measurements all closed 2026-12-05 (see [cad/panda-bench-measurement-sheet-2026-12-04.md](cad/panda-bench-measurement-sheet-2026-12-04.md)); MG90S ear servos skipped for now, ear lugs stay DO NOT PRINT.
- **K230 bench work (started 2026-11-20):** the board boots on the
  Kendryte CanMV image; face detection, enrolment and recognition
  verified live on the built-in camera (2026-11-21). Pi↔K230 UART
  tests are the next bench step.

Full item-by-item list with specs and statuses:
[shopping-list.md](shopping-list.md)

## Movement Physics

Paper check of the legs (2026-11-19, full workings in
[movement-physics.md](movement-physics.md)) is **superseded** — it used
55 mm links and 90 mm hip spacing, both wrong. The corrected check
(2026-11-30, [cad/panda-cad-final-checklist-2026-11-30.md](cad/panda-cad-final-checklist-2026-11-30.md))
measured the Duck MJCF directly: thigh = shin = **78.65 mm**, hip
spacing **70 mm**, foot 103.93 × 46.90, CoM **~193 mm**, head top
**~390 mm**. Verdict: 390 mm works, but only as a **dynamic machine
with no static margin anywhere** — it stands at ~73–78° knee flex
(not the 35° crouch the old check priced), where the single-leg knee
carries **8.8 kg·cm = 177% of the 5.0 rated**; hip roll is over rated
in every realistic pose; sideways single-support has no static margin
at all. It walks by catching itself step by step and stops with both
feet down. Keep mass down, stay on 7.4 V, never 6 V. (Accepted
2026-12-01 for the walking/stopping behaviour; the ~390 mm height
itself stays provisional.)

## Still open

- Spares: 1 spare STS3215 recommended before first walks.
- Stair/cliff safety: no sensor solution on a walking build yet — a later
  policy/sensor problem, flagged not solved.

Resolved since: microphone = **ReSpeaker Flex XVF3800 Circular-4**
(decided 2026-11-17 — ring on the head, processor in the trunk, USB to
the Pi; the owned Sipeed array returns to spares and the trunk back
panel is free again; fit study resolutions note); charging port = back
of the head with a tall-post dock (fit study, resolutions note); lidar
= his RPLIDAR C1 is owned, but its placement is parked — his decision,
pending. Forward collision avoidance = the owned TinyF rangefinder in
the trunk behind a tummy slot (decided 2026-11-21), which takes the
safety pressure off the parked C1 placement.

## Files

- `README.md` — this proposal + status (kept current)
- `shopping-list.md` — full parts list with specs, traps and buy status
- `assembly-design.md` — detailed assembly sequence, wiring/power map,
  weight budget, gap analysis, K230 evaluation (2026-11-16 report)
- `fit-study.md` — packaging study: does every board fit the locked 35 cm,
  head/trunk layouts, charging-port and lidar/mic-array placement
  (2026-11-16, with resolutions note)
- `movement-physics.md` — lever, balance and joint-speed calculations
  for the legs: joint torques by pose, hip-roll finding, capture-point
  margins, cadence check (2026-11-19). **Superseded on the numbers** by
  the corrected check — see Movement Physics above and
  `cad/panda-cad-final-checklist-2026-11-30.md`.
- `cad/` — Phase A CAD: OpenSCAD sources, the final measurement
  checklist, the bench measurement sheet, fold-in + redesign logs and
  independent verification reports (2026-12-05). STLs are generated
  from the sources; the print zip is in the project files.
