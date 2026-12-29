# Testing the S0 foundation spike

This is the S0 milestone from `docs/design/first-loop-spec.md` section 6.1: a project skeleton and an empty place. Nothing here is gameplay.

S0 passes when a person joins the place, sees a build label that includes the tag count, and records baseline memory and FPS, on an Android phone with touch and on Xbox with a controller.

## 1. Automated checks (desktop, before device testing)

Install the tools listed in `rokit.toml` with `rokit install`, then from the repo root run:

```
bash tools/run-checks.sh
```

It runs StyLua, Selene, the shared-code boundary check, the tag registry check, the Lune tests under `tests/`, and a Rojo build. Every step should pass. The same checks run on every pull request (`.github/workflows/ci.yml`).

To build the place file:

```
rojo build roblox/places/default.project.json --output system-lands-s0.rbxl
```

## 2. Open the place

Every push to `main` runs `.github/workflows/publish.yml`, which checks and builds the place and publishes it to the private test experience. It can also be run by hand from the Actions tab. It needs the repository secret `ROBLOX_API_KEY` (Place Publishing, write) and the repository variables `SL_UNIVERSE_ID` and `SL_PLACE_ID`; until all three are set it skips publishing with a notice. You can also open the built file in Roblox Studio on a desktop.

In Studio you can also use the device emulator (Test tab) to preview phone screen sizes, but the acceptance run must be on a real Android phone and a real Xbox.

## 3. What you should see

- A flat patch of tiles. Each tile is 4 studs wide. The brown border marks one 32 x 32 tile cell.
- A tan cube beside the spawn, one tile wide and one tile tall (4 x 4 x 4 studs), with a sign: "1 tile = 4 studs".
- Top left: the build label, for example `S0 foundation | tags: 188 (149 active, 39 reserved)`.
- Top right: a performance readout that updates every 5 seconds: FPS, p95 frame time, worst frame, frames over 100 ms, client memory, and session average FPS.
- The default Roblox character can walk on the tiles. Custom cameras and controls come in S1.

## 4. Android phone (touch)

1. Join the place from the Roblox app on the phone, in landscape.
2. Check the build label is readable and shows `tags: 188 (149 active, 39 reserved)`.
3. Check the tile patch, the border and the 4-stud marker are visible and the character stands on the tiles without falling through.
4. Walk around with the thumbstick for about 3 minutes.
5. Record from the readout: FPS, p95 frame, worst frame, frames over 100 ms, and client memory. Note the phone model and RAM.
6. Repeat the 3-minute run two more times (3 runs in all). Write down the median and the worst result.
7. Target for a low-end Android phone: at least 30 FPS, p95 at or below 33.33 ms, no more than 1 frame over 100 ms per minute, client memory around 1,000 MB or less (to be recalibrated after S0).
8. Leave and rejoin once. Check the label appears again and nothing errors.

## 5. Xbox (controller)

1. Join the place on the Xbox with a controller.
2. Do the same checks as steps 2 to 6 above, moving with the left stick.
3. Check the label and readout are readable from the couch on the TV.
4. Target for Xbox: at least 60 FPS, p95 at or below 16.67 ms, no more than 1 frame over 100 ms per minute, client memory around 2,000 MB or less (to be recalibrated after S0).

## 6. Record

For each run note: build label, device model, OS, network type, graphics setting, FPS, p95 frame time, worst frame, frames over 100 ms, client memory, and anything odd. A crash fails the milestone. Report phone and Xbox results separately; do not average them.

## Known limits of this spike

- No gameplay, NPCs, saves, custom camera or custom controls yet.
- The tile patch is a scale reference only, not generated world content.
- The performance readout is a helper for recording baselines. It does not replace Roblox's own MicroProfiler or Developer Console memory view.
