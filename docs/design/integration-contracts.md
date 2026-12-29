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

## Notes on the build

- Knock out and Pick up reach is 1.5 tiles between centres, so the action is usable on touch and stick.
- A target being knocked out stops walking during the 1.2 s hold.
- An ambush member who cannot reach position within 30 s ends the plan with "Target moved".
