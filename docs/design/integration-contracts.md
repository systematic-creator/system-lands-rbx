# Integration contracts

The M3 stealth, world and opening code was built before the M1 progression and M2 survival systems were connected. It talks to them only through `shared/api/contracts.luau`. Every provider is optional. Until one is registered, a neutral default applies, so the game stays playable.

## Registering a provider

```lua
local contracts = require(Shared.api.contracts)
contracts.provide(st, "progress", {
	profLevel = function(who, prof) return 3 end, -- prof is "prof.stealth" or "prof.observation"
})
contracts.listen(st, function(e) end)
contracts.of(st).refresh() -- after a level or stat changes
```

Register providers in the scenario's `setup`, after the M3 systems are installed, then call `refresh`.

## `progress` (M1)

| Function | Returns | Default |
| --- | --- | --- |
| `profLevel(who, prof)` | Level 1–10. Used for `prof.stealth` and `prof.observation`, for party members and hostile people | 1 |
| `noisePerk(who)` | Tiles removed from sneak noise (Soft Tread gives 0.25) | 0 |
| `sneakNoise(who, kAgi, kDex)` | Full sneak noise radius, if B130 wants to own the formula | The formula in `shared/sim/stealth/noise.luau` |

## Events

Listeners receive `{ kind, who, target, group, solo, assisted, amount, at }`. M1 turns these into practice and Path steps. The throttle of 3 paid repeats belongs to M1.

| Kind | When |
| --- | --- |
| `stealth.unnoticed` | Left an unaware observer's sight range without raising suspicion. Once per group |
| `stealth.passed` | Passed a hostile group without alerting it. Once per group |
| `stealth.opener` | An ambush opener landed. `solo` is true with no ally within 12 tiles |
| `stealth.knockout` | A knockout succeeded. `solo` as above; `assisted` when part of a group ambush |
| `stealth.distracted` | Someone heard a pebble. `assisted` when an ambush plan exists |
| `fatigue.spend` | `amount` Fatigue was added to the fighter for a knockout |

Paid stealth events are remembered in `stealth.paid` (last 32).

## `survival` (M2)

The campfire at the first camp calls these with the acting member's ID. Return `true` when done, a string to refuse with that reason, or nil to use the stand-in.

| Function | Stand-in |
| --- | --- |
| `eat(who)` | Uses 1 berry or fish |
| `treat(who)` | Uses a bandage to heal, or turns 2 fiber into a bandage |
| `rest(who)` | Restores Health and clears Fatigue |

`fieldHeal(healer, target, apply)` is optional. Return whether `healer` can heal `target` in a fight, and do it when `apply` is true. The default uses one bandage from the healer for 25% of maximum Health.

## `jobs` (B141, settlement work)

`st.extra.autonomy` (from `shared/api/autonomy.luau`) holds each member's settings. The pure model is `shared/sim/work/routine.luau`: `order(work)`, `slot(day, hour)` and `choose(work, day, hour, available)`. Jobs are `gather`, `craft`, `cook`, `guard`, `train` and `rest`.

| Function | Meaning |
| --- | --- |
| `available(who, job) -> boolean` | Whether that job has work for this member now. Default false |
| `run(who, mode, job?)` | Called twice a second for every party member. `mode` is `"work"` (with `job`), `"free"`, `"sleep"`, or nil when the member should not be doing settlement work |

`run` is repeated, so the provider keeps its own state and starts or stops only on a change. On nil it must release the member. `st.extra.autonomy.plan(who)` returns the same mode and job on demand, and `inSettlement(member)` may be replaced. Once a `jobs` provider exists, the screen drops its "later version" note. Direct orders must still win, and a member at work needs to stop following the leader.

## `society` (M4)

| Function | Default |
| --- | --- |
| `standing(faction, amount, reason)` | Added to `factions[id].standing` in the save. Return any value to take it over |

## Quest and world events

| Kind | When |
| --- | --- |
| `quest.completed` | `target` is the quest ID. `title` is set for `quest.vw.home_again` and `quest.vw.shelves` |
| `party.joined` | `target` joined. `temp` is true for Gareth's first stretch |
| `party.leadership` | Once per world. `player.leadership_granted` is saved |
| `guidance.soreleg` | `who` fell in the first fight. M2 injuries should give a Sore leg instead of a serious wound |
| `world.visited` | First entry to a named location (`target`) |
| `world.gathered` | `amount` of item `target` gathered in cell `group`. M2 gathering must emit this so the Old Grove quest counts |

M2 should emit `survival.ate`, `survival.treated`, `survival.rested` and `craft.made` (with `target`), so camp objectives done early count.

## Road ambushes (B128)

`st.extra.rescue` (from `shared/api/rescue.luau`) runs one ambush at a time. `shared/sim/stealth/road_ambush.luau` holds the rules.

- `start(site, opts)` starts `event.vw.road_ambush` at cell `3_6`, `9_6`, `15_6` or `16_8`, or returns false and a reason. Pass `threat`, `busy`, `finale` and `lastMajor` from the storyteller.
- Replace `free()` to report how many generated outlaws are free. Set `fog` when weather adds fog.
- `event()` is the live record, saved as `events.road_ambush`. The cooldown is `storyteller.road_ready`.
- Talking uses `prof.persuasion` through `profLevel`.

## Other hooks

- `st.extra.story` (from `shared/sim/quests_bind.luau`) exposes `fact`, `has`, `give`, `take`, `pay`, `earn`, `stand`, `join`, `leave` and `marks.events`, the time events may begin.
- Add quests to `bind.defs` and dialogue to `bind.talk` before `bind.install`.
- Yara's poultice reward appears once `item.herbal_poultice` exists in `data/items`.
- Authored worlds set `player.flags.valewood`. Older saves keep the test layout.

## Stand-ins in the authored opening

- Quest items are kept in the Journal (`quests.r`) instead of the pack, so they cannot be sold or lost.
- Tally rewards come from the ledger rather than a reservation on the payer. Item rewards that do not fit are owed until there is room.
- Reaching Asterisk closes the earlier travel objectives, except the rescue.
- Brenna keeps the S5 sample stock and prices. Staffs, stakes and hammers use a stone knife until those items exist.
- `quest.vw.cistern`, `template.vw.missing_cart` and the ruin interiors are not built yet. The Repeated Leaves ends on observing. Toren stays at the woodshed when the arc is left alone.
- A companion who leaves keeps their own kit and returns everything else.

## Notes on the build

- Knock out and Pick up reach is 1.5 tiles between centres, so the action is usable on touch and stick.
- A target being knocked out stops walking during the 1.2 s hold.
- An ambush member who cannot reach position within 30 s ends the plan with "Target moved".

- Road ambush distances are measured from the road at the middle of the site. Lying in wait, Barkcutters ignore noise and do not raise suspicion; attacking one starts the fight.
- An ambush spotted early stays until the party settles it, warns Esi, or one day passes. An unspotted one ends when the party is 32 tiles away.
- The captor is paid off at a sign south of the camp. A surrendered captor flees.
- Tamed hound warnings wait for taming.

- Guidance is offered in the prompt strip rather than a setup screen. The auto-pause choice is saved per world in `player.flags.autopause` until player preferences exist.
