# 26 — Mounts, player caravans, and travel logistics

**Target file:** `docs/research/26-mounts-caravans-travel-logistics.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report adds carrying and transport rules for the player's own party. Basic party inventory is in [09](09-party-adventuring-core-loop.md), travel distance in [11](11-region-world-streaming.md), and merchant routes in [14](14-craft-houses-merchant-guilds.md). Player convoys reuse the physical movement rules for NPC caravans in [23](23-living-world-storyteller-events.md). Acquiring animals through taming is left to future creature research.

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current versions. Everything proposed for System Lands is a **proposal**, including all values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Wartales* | Each companion contributes to the warband's carrying capacity. Ponies provide additional carrying capacity and consume food; they can specialize in transport or combat. Camping supplies support resting and recovery. | Tie carrying capacity to specific characters and animals. Give animals a food cost. |
| *Mount & Blade II: Bannerlord* | Riding horses increase map speed, while pack animals add carrying capacity. Excess cargo and excess animals slow a party. An army combines its members' loads and animals when calculating speed. | Make speed and cargo a visible trade-off. The whole travelling group should reflect a mixed set of walkers and riders. |
| *Kenshi* | Strength affects carrying capacity, including carrying wounded comrades. Larger backpacks hold more but generally reduce combat effectiveness. Increasing load can reduce speed and combat performance. | Keep load penalties understandable, and show the effect of carrying an injured companion. |
| *Valheim* | Carts are built from materials. Weight and steep terrain affect pulling; destroyed carts leave their contents behind. Standard portals cannot transport ores and metals under default settings, preserving the need to haul them. | Keep carts mainly on roads. Preserve valuable cargo if a cart breaks, and preserve the usefulness of physical hauling. |

Sources: [Wartales Attributes](https://wartales.fandom.com/wiki/Attributes), [Wartales Pony](https://game.wiki/wartales/pony), [Wartales Camping](https://game.wiki/wartales/camping), [Bannerlord party speed guide](https://blink5.org/mountandblade-bannor-lords-2/party-speed-explained), [Bannerlord mounts guide](https://blink5.org/mountandblade-bannor-lords-2/mounts-horse-types), [Kenshi Strength](https://kenshi.wiki/strength), [Kenshi Encumbrance](https://kenshi.wiki/encumbrance), [Kenshi Backpacks](https://kenshi.wiki/backpacks), [Valheim Cart](https://valheim.wiki/w/Cart), [Valheim Portal](https://valheim.weirdgloop.org/w/Portal).

## 2. Encumbrance (Q1) — proposal

Keep individual inventories ([02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants)). The Party sheet may show a combined total, but items do not become a shared inventory. Define **C** as a fixed **base transport capacity** unit; [35 §7](35-items-crafting-recipe-catalog.md) proposes 30 weight units, using the prototype item weights in [05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines). Each character's personal capacity varies with STR. "Capacity" in the table below means that character's own capacity.

| Load state | Current load | Movement | Other effects |
| --- | --- | --- | --- |
| **Light** | Up to 75% of capacity | 100% of normal speed | None |
| **Heavy** | Above 75%, up to 100% | 85% | Applies the existing heavy-load Fatigue effect in [18 §3](18-light-survival-camping-wounds.md#3-fatigue-model-q3--proposal) |
| **Overloaded** | Above 100%, up to 125% | 60% | Cannot sprint or use movement abilities. Also applies heavy-load Fatigue |
| **Too heavy** | Above 125% | Cannot take the additional item | The item stays where it is |

- Use **Load into…** on a loot screen: choose a character and see their resulting load before confirming. If space is insufficient, offer a partial pickup.
- **Hand over** requires adjacent characters, as in [09](09-party-adventuring-core-loop.md). If they are apart, the player can choose **Walk over** so the giver walks to the recipient, and then confirm the transfer ([39 §6](39-ui-ux-wireframes-spec.md)).
- **Redistribute heavy goods** is an optional action for adjacent party members. Show a preview and confirm once. Do not move equipped items, marked favorites, or items reserved for a job.
- Carrying an injured companion adds load to that carrier. Propose a load equal to **50% of C**. If the carrier would exceed 125%, they must first hand over or drop goods.
- A group travelling together moves at the speed of its **slowest member** unless the player splits it. Show one party-speed label and the character or wagon causing any slowdown.
- When picking up loot, default to the controlled character, but highlight another nearby character if that character has more free space.

**Phone:** tap an item, see a load bar for each recipient, and tap a recipient. Avoid mandatory dragging.
**Xbox:** select the item with the D-pad, press **A** for actions, choose a recipient, and press **A** to confirm; **B** cancels. Keep the existing hold-to-transfer shortcut as an alternative.

## 3. Transport types (Q2) — proposal

Capacity and speed are relative proposals. Animal and wagon inventories are separate physical containers.

| Type | Capacity | Speed | Terrain | Acquiring | Damage and combat |
| --- | --- | --- | --- | --- | --- |
| **On foot** | Personal capacity (about 1 C, varies with STR) | 1× | All walkable tiles and fords | Starting state | Normal combat |
| **Handcart** | 2 C | 0.8× with one puller | Roads and open ground; narrow paths, ruins, and fords may require stopping or going around | Build from physical wood and lashings, or buy | Cart can be damaged. In combat, park it; cargo remains inside |
| **Pack animal** | 3 C | 1× | Roads, open ground, trails, and fords; not narrow ruins | Buy an existing animal from a stable or receive one through a quest | Needs food. In combat, stays behind or follows a retreat order. If downed, cargo stays with the animal and can be recovered |
| **Riding mount** | 0.5 C of small cargo beyond its rider, who keeps personal equipment | 1.5× on roads; 1.25× on open ground | Roads, open ground, and trails; dismount for narrow interiors | Buy from a stable; not available solely through Robux | Mounted combat is included from the start (decision 16), built in a mounted phase after on-foot combat. Only in builds made before that phase, the rider dismounts at the current position when combat starts |
| **Wagon** | 6 C | 0.85× on roads; 0.6× on open ground | Roads and wide bridges primarily; cannot cross narrow trails, ruins, or deep water | Build with materials and a draft animal, or buy | Requires a driver and draft animal. Damage reduces speed; a broken wagon stops and retains its cargo |

- A mounted character traveling with walking companions still follows the group-speed rule. Riding mounts improve whole-party speed only for a solo rider or when the rest of the group is also mounted. A rider may split off to scout.
- Each animal consumes food from food assigned to it, following the survival rules in [18](18-light-survival-camping-wounds.md). Set animal amounts during balancing.
- **Shared creature slot:** one shared slot covers any travelling tamed creature or bought riding mount, so buying a mount does not add a second travelling animal (owner decision 37; [28 §5](28-creatures-ecosystems-taming.md)). Only fighting creatures add to encounter difficulty ([34 §7](34-stats-combat-formulas-balance.md)).
- Buying or building transfers existing currency, animals, and materials. No purchase creates duplicate cargo.
- Repair wagons and carts with physical materials. Animals recover through rest and treatment.
- Parked transport remains where it was left. The map marks its last known location.
- **Switching views:** first-person, third-person, and top-down use the same mount or vehicle position. Switching never mounts, dismounts, or moves the character. In top-down, commands apply to the rider and mount together.
- Mount and dismount orders issued during tactical pause take effect only after resume.

## 4. Player caravans and convoys (Q3) — proposal

Use three related forms built on the same transport records:

1. **Accompanying transport:** a pack animal or cart follows the player's party during an adventure.
2. **Delivery convoy:** the player assigns a driver, optional escorts, transport, cargo, food, origin, and destination for one trip.
3. **Regular supply route:** repeats a delivery when destination stock falls below a chosen level, with a reserve kept at the origin. This uses the trade-route rules in [14 §6](14-craft-houses-merchant-guilds.md#6-trade-routes-and-caravans--proposal).

**Forming a delivery:**
1. Choose the origin and a discovered destination.
2. Select people and transport. Show who remains behind.
3. Choose cargo. Reserve it in storage, then physically load it.
4. Choose a route preference: fastest known road, safer road, or avoid tolls.
5. Preview estimated travel time, food needed, known danger, and cargo.
6. Launch. The driver, animal, and cargo move together.

**Return and recovery:** choose return home, wait at destination, or bring back specified goods. If blocked, wait, reroute along known roads, or return. Notify the player once.

**Relationship to expeditions:** an expedition, unlocked after a Permanent Outpost under [19](19-colony-campsite-to-kingdom.md), sends people to explore, found, or complete a task. Give expeditions an optional transport choice. A convoy is mainly for moving goods between known places. Drivers and escorts are existing NPCs who agree to travel, depending on their circumstances under [vision §5](../vision.md#5-decisions--owner-2026-12-28). Before assigning a driver or escort, the player can view that NPC's own status menu, including the Paths they have taken and completed and the household and work ties that affect their decision. Hiring someone for a delivery does not make them a permanent party member. Both use the same people, inventories, reservations, and off-screen simulation. A person cannot belong to two active groups.

## 5. Fast travel (Q4) — proposal

| Option | Benefits | Costs |
| --- | --- | --- |
| **No fast travel** | Every journey preserves exploration, encounters, food use, and danger | Long return trips become repetitive, especially on phones and in later kingdoms |
| **Restricted fast travel** | Convenient travel between places already discovered on foot | Can skip encounters and make roads less important if unrestricted |
| **Paid carriage service** | Convenient, supports settlements and merchants, and gives transport a physical explanation | Requires a functioning service; fees must not block players with little money |

**Recommendation: no instant fast travel initially; later add paid carriage services between discovered road stops, alongside the existing faster game speeds.** The prototype already considered faster speeds, and [19](19-colony-campsite-to-kingdom.md) records the existing speed restrictions.

**Proposed carriage rules:**
- Both stops must have been discovered in person.
- Available only along a connected, open road. War, a broken bridge, or a closed route can interrupt service.
- The player pays existing currency to the service. Offer an occasional cheaper option by carrying a small delivery for the driver.
- The journey advances simulation time according to distance. Travelers consume food, and the world continues during the trip.
- Each carriage carries the party and a limited amount of personal baggage. Large cargo, wagons, and pack animals travel normally or use a separate freight service.
- Choose a route with a displayed risk. A carriage may stop if the road is dangerous; normal travel does not reveal undiscovered cells beside the road beyond what the travelling party actually passes.
- Do not start a carriage trip during combat or while pursued.

**Private servers:** propose that the world owner starts the trip after all travelling human players confirm. Other visitors who remain behind stay at their current location. If the journey advances time, it affects the whole world, so visitors should see a confirmation prompt. This depends on the undecided question of who controls pause in [vision §8](../vision.md#8-open-questions).

**Alternative:** if carriage services are too costly to implement, allow only faster game speeds along already discovered roads. Stop acceleration automatically when danger appears or a character becomes hungry.
**Alternative for later:** limited restoration of Lost Concord gates between discovered sites, carrying people but no heavy cargo. This would preserve demand for wagons.

## 6. Roblox implementation considerations (Q5) — verified facts and proposals

**Verified facts:**
- A Roblox `Seat` attaches a character that touches it, and a character cannot immediately sit on the same seat again for 3 seconds after leaving. A `VehicleSeat` controls a vehicle and detects motors connected to it directly or through rigid connections. [Seat](https://create.roblox.com/docs/reference/engine/classes/Seat), [VehicleSeat](https://create.roblox.com/docs/reference/engine/classes/VehicleSeat)
- Welded parts form an assembly that behaves as a single rigid body. [Assemblies](https://create.roblox.com/docs/physics/assemblies)
- Roblox distributes physics simulation between server and clients. A client with network ownership controls that physics simulation, which has security implications. [Network ownership](https://create.roblox.com/docs/physics/network-ownership), [Network ownership security](https://create.roblox.com/docs/scripting/security/network-ownership)
- Instance streaming loads and unloads world content and can reduce memory use. [Instance streaming](https://create.roblox.com/docs/workspace/streaming)

**Proposal:**
- Keep movement and cargo in the engine-agnostic core. Roblox models display that state.
- Build mounts and wagons from a few primitives, with rigid parts joined into one assembly. Use one simple collision body and disable collision on decorative parts.
- Prefer scripted movement along the core's route over fully simulated wheels, because route movement is easier to keep consistent across all three camera views and abstract simulation.
- Use an explicit **Mount** button rather than sitting automatically on touch.
- Let the server decide cargo transfers, ownership, route validity, and carriage trips.
- Count nearby mounts and vehicles within the performance budget and reuse models. Represent distant transport abstractly under [12](12-npc-party-ai-offscreen-simulation.md).
- Limit a travelling party to **2 player-owned wagons** initially, as a proposed performance and readability limit.
- Test mounted movement, dismounting, narrow bridges, streaming boundaries, and camera switching on real phones and Xbox.

## 7. Staged cut list (Q6) — proposal

| Stage | Include |
| --- | --- |
| **First Valewood loop** | Individual carry limits and the four load states; reuse existing item weights. Keep physical handovers. Heavy and overloaded states are enough to teach carrying choices |
| **Mounted phase** (directly after on-foot party combat is solid) | Riding mounts and mounted combat, included from the start under decision 16 |
| **First addition after the loop** | One handcart that can be built or rented at Asterisk, with simple loading and unloading |
| **Later adventuring** | Purchased pack animals; carriage service between discovered stops |
| **Colonies and merchants** | Wagons, player delivery convoys, and repeated supply routes |
| **Further deferred** | Animal breeding, boats, and Lost Concord gates |

The player starts solo, so the first loop's carrying rules must work for one character before any companion is recruited ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). The first loop needs only the carrying rules. Riding mounts and mounted combat follow in the mounted phase, which need not block the first playable; other transport comes later.

Travel, convoys, and animal food use advance only during simulation time. They freeze when the player presses pause (switching to top-down view does not pause the game) and do not advance while the player is offline ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Transport makes some terrain easier, but regions remain open through soft gates of danger and terrain; a mount or wagon is never a hard requirement to enter a region.
