## Automatic dual spec in WoW Forever

Changing your active talent group silently restores your click bindings, party and editor positions, threat visibility and buff preferences.
Viewing the other talent tab or changing talents in the same group keeps your
setup. Protected changes wait until combat ends.

Both specs start with independent copies of your current setup. If you unlock
dual spec later, the second spec copies your latest settings once at unlock.
**Enable default spells** affects both Keybinds and Heals for the active spec.
The common Apogee minimap button stays in place across specs.

**Reset UI positions** restores this addon's positions for the active spec.
**Defaults** asks before clearing both specs for this addon. The other addon
and each spec's shared default spell choice stay intact.

## Healer indicator final sweep — 2026-12-05

Owner accepts DEV.4 width, full-row alignment and icon spacing. Review found
redundant party queries on same-frame threat-event bursts. A dedicated deferred
refresh now samples current fixed recipients once per burst without triggering
health/target/aura/buff rebuilds. It stores no threat values or event identities;
world/preview guards and failed-query recovery remain active. The regression
reproduced400 queries for80 notifications before the change and verifies one
five-recipient pass afterward; this is a synthetic workload, not live telemetry.
Derive the left inset from rail width to keep the accepted geometry consistent.

Focused indicator, queued lifecycle and combat-event tests pass. Visual acceptance
is scoped to DEV.4. Current-client API review remains explicitly deferred and
comprehensive native threat/taint acceptance is pending. No appearance, click,
settings, saved-data or threat-state semantics change in this sweep.

## Party threat sizing correction — 2026-12-05

Owner reports the initial rail is too small and vertically mis-scaled. Enlarge
its colored width from 1.5 to 5 logical units (3 to 10 pixels at default scale)
and align its top/bottom with the complete health-and-power row. Both live and
preview share the same row geometry and inherited scale. Reserve eight logical
units before food/buff/resurrection icons, including dynamic catalog placement;
click recipients, row dimensions and threat semantics are unchanged. Current
API review remains explicitly deferred; visual acceptance awaits another reload.

## Healer party threat indicators (December 5, 2026)

A slim rail in the existing gap immediately left of each player/party health bar
shows amber for native elevated threat (state 1), red for either native tanking
state (2/3), and nothing for state 0 or unavailable data. This is independent of
the optional enemy tank stack and your selected target. It indicates aggro, not
a prediction of every incoming attack. Buff buttons, class strips and click
healing remain in place. Preview includes fictional amber/red examples.

Current-client API review is explicitly deferred by the owner until after the
DEV test installation. Retained native contracts and mocks do not establish
current live rendering, threat accuracy or combat/taint acceptance.

## Current runtime policy â€” 2026-10-31

Owner policy supersedes earlier runtime version and package-verification gates:
on Classic Era and Forever, in DEV and PROD, never disable an addon or feature
solely because client/build/interface text, package versions, advertised API/schema
revisions or legacy/unverified metadata differ. Select the native client adapter
and check actual methods and data contracts. Preserve combat/protected-action,
restricted-value, failed-initialization, incompatible saved-data and actual
DEV/PROD ownership safeguards. Do not infer binding ownership from APHB metadata.
Exact exports, immutable source pins and installer/release validation remain
offline development/distribution requirements, not runtime expiry rules.
Current policy implementation is coordinated by ApogeeForever's
`distribution/RUNTIME_CAPABILITIES.md`; historical release bytes remain frozen.

## Shared launcher candidate

Requires matching Apogee UI shared support from the complete distribution.
Left-click the green button to toggle available editors together: open all if
any is closed, otherwise close all. Right-click for direct component settings
and Reset minimap position; right-drag to save its position per character.
Editors can still be closed independently through their existing controls.
DEV/PROD and clients keep separate state. Component Defaults does not reset the
launcher. New support folder requires a full game restart after installation.
Forever remains source-only until matching fresh client validation.

## Simple health-bar range (October 20, 2026)

The applied, unmodified left-click spell alone controls health-bar fading.
Confirmed out of range fades health artwork and its text/incoming-heal children
to 45%; in-range stays fully opaque and unavailable range uses 70% opacity.
Buff buttons are sibling frames
and retain their own exact-spell range checks without inheriting this fade.
When that check is unavailable, living-recipient buff choices use guarded distance
against each buff's reported limits and hide only when confirmed outside them.
The yellow recommendation is selected from the choices that remain visible.
An empty left slot or bandage uses guarded 40-yard proximity (inclusive), keeping
non-caster group distance useful. An unavailable spell check falls back to readable
distance using that spell's reported minimum/maximum range, never a fixed 40-yard
guess. This estimates proximity, not line of sight or cast success. Valid native
spell results always win. Right-click and modifier bindings do not alter this cue. The Near/Far
and per-click labels are removed. Power and support icons retain normal opacity.
No casting or recipient changes. Native appearance/combat acceptance pending.

# Apogee Heals

Dead party members and friendly player targets show a resurrection icon in the
first left-side buff position when you know Revive, Resurrection, Redemption or Ancestral
Spirit. Left-click casts the highest learned rank on that row's dead recipient;
hover shows its normal spell tooltip. The icon hides during combat, while you
are dead and for disconnected recipients. Released ghosts retain the button;
the client validates corpse range when clicked. No buff preference
or discovery cast is required. Druids also get a separate Rebirth icon in the next
position to the left. It uses the highest learned rank and remains available in
combat, including when someone dies after combat starts. Rebirth is prepared on
each party/target row before combat; native dead/friendly conditions control its
visibility, and the client enforces cooldown, reagents and cast eligibility.
The icon becomes grey on a confirmed out-of-range spell check and returns to
color in range, including Rebirth during combat. Unknown range stays neutral;
this is not a line-of-sight check.

Buff buttons on party and target rows now explicitly cast only on that row's
recipient, using the selected rank without an alternate self target. Player-row
buffs, auras and aspects keep their intentional self-cast behavior. Native
range/line-of-sight acceptance of this buff extension is pending.

Settings appear under **Apogee** (or **Apogee DEV**) with a one-word child label. Only enabled, loaded addons with settings appear; changes to enabled addons take effect after reload.

Minimal five-player healing frames for **WoW Forever 1.60.x, interface 16001**.
Prototype 0.1.0-dev; reviewed against local export 1.60.1.70450. The owner confirmed incoming heals and reviewed
the appearance in game; full live acceptance remains pending. Not released. Classic Era is deliberately unsupported.

## Prototype

- Pale-blue striped shield overlays show remaining damage absorption from all
  casters on friendly health bars. Width uses maximum health as its scale. The
  segment follows the health edge when it fits; otherwise it draws inward from
  the right edge, remaining visible at full health. Amounts above maximum health
  fill the bar. Names, white HoT strips and normal healing clicks remain visible.

- Select another friendly player to show a compact Follow, Inspect and Talents
  group inside the right end of the target health bar. Three role-sized icons brighten on hover; tooltips name each action.
  The target name reserves space for the icons. It disappears in combat, while moving frames and while loading.
  Party rows have no action buttons; buffs never reposition the strip.
  All three appear together only when Follow and inspection range/availability checks pass.
  Movement refreshes the group; clicks still recheck the current target.

- Talents opens the native inspected talent window after matching data arrives.
  Target changes, combat, roster changes, zoning and a five-second timeout cancel
  pending inspection. No automatic follow, retargeting or stored talent data.

- **Threat demo (solo preview; ends in combat)** previews scripted threat bars
  and warrior debuff icons without live reads. The checkbox is session-only;
  combat, zoning, reload and Defaults end the demo. Uncheck it to restore the
  live meter's saved enabled state. Its animation is illustrative, not a prediction.

- Optional **Threat checks (freeze after combat; until reload)** in Heals settings
  opens a movable diagnostic panel independently of the tank threat stack.
  Enable it before combat and select a living enemy. Seven fields show separate
  Lua-read and native-display-call PASS/FAIL checks. Any failure stays latched for
  that fight, with the first Lua failure reason. Periods with no target or a
  friendly/dead target are skipped. Results freeze after combat for screenshots; the next fight
  starts fresh. `--` means no sample. Display PASS means the native call accepted
  the value, not proof of rendering or correct percentage semantics. Only public
  check outcomes are retained for this session; no threat samples are saved.
  Coverage lines count API attempts (including periodic polls), skipped checks,
  elapsed combat time, first/last sample times and the longest gap without a
  sample. These also freeze after combat. Solo tests do not establish group access.

- Optional **Tank threat stack** tracks up to eight exposed enemy nameplates in
  stable rows. Selecting an enemy adds a gold marker outside its existing bar;
  selection never creates or moves a row. Additional enemies wait for a free slot.
  Confirmed totems skip both the rows and the waiting list. If WoW withholds
  the creature type, the HUD checks once more on a later refresh and keeps
  the usual threat rules while the type is unknown.
- The compact group is fixed horizontally at screen center, with the first row
  centered vertically and subsequent rows below it. Blue backgrounds identify
  confirmed mana users. Other rows use charcoal.
- A thin cyan line along the bottom right shows enemy health from the midpoint
  to the right edge. During a timed spell the same line turns amber. Casts fill
  right and channels drain toward the midpoint. Current health returns when
  the spell ends or is interrupted. If timing is missing, health stays visible.
  If neither value is available, the line disappears. No labels are added.
- Threat fill begins at the center. The chosen display reference is 100%, with
  each half spanning 100 percentage points. Tanking uses percentage-of-lead and
  only extends right; zero or values below the reference stay centered. Otherwise,
  raw percentage can extend left or right. Restricted values use native display
  sinks without Lua arithmetic. Warning colors retain the game's lead/aggro states.
  This scale is not a verified aggro-loss threshold or time-to-loss prediction.
- Warrior debuffs appear in fixed order: Sunder Armor, Thunder Clap, Demoralizing
  Shout. Native player-only aura containers control icon visibility and stacks.
  Unconfirmed effects leave no placeholder; absence of an icon is not proof of
  missing data versus a missing effect. Sunder counts are centered white text;
  native formatting leaves a single application unnumbered. Other class spell
  sets have not been implemented.
- The owner confirmed the earlier layout and debuffs work. The health and cast
  line still needs live combat verification.

See [class support](docs/CLASS_SUPPORT.md) for the buff/cleanse matrix, yellow
guidance, native weapon displays, limitations and live acceptance checks.

- Player-first vertical stack followed by party1 through party4. Player remains
  visible solo, in parties and in raids or battlegrounds. The four party rows
  hide in raids. The target bar follows your selection in every group mode.
- A small gold crown at the right of the party leader's health bar updates when
  leadership changes outside combat. Names reserve space for it. Solo and
  unavailable leader data show no crown; the layout preview crowns its first row.
- Native tank, healer and damage icons appear just right of the crown for the
  game's assigned role on each player/party row. Unassigned or unavailable roles
  stay blank. Both role and leader icons hide immediately in combat and refresh
  from current assignments afterward; class is never used to guess a role.
- Four fixed debuff positions extend right of each friendly player/party/target
  health bar: Magic, Disease, Poison, Curse. Each shows one native aura
  icon; empty positions stay blank. Hover for its native tooltip. A gold border
  marks a type your learned cleanse can remove; left-click casts on that row.
  A fixed Blessing of Freedom button sits after Curse for paladins
  who know it. It does not detect roots/slows or show a matching-debuff glow.
  Food/drink sits immediately left of party/player bars; buff and resurrection
  buttons start one position farther left.
- The selected target sits above the player with a full-row gap.
  The drag handle sits directly above the target bar.
- While the selected target casts, its power strip temporarily shows amber cast
  progress without adding height. Casts fill forward and channels drain backward;
  normal power returns when casting stops. Health and names remain visible.
- Default placement aligns beneath Apogee Tank's Forever bars, with a 9px gap
  below its single-target layout. No Tank dependency or frame attachment is used.
  Existing saved positions remain unchanged; use **Reset positions** to adopt it.
- Only your own druid player row splits the existing power strip equally in cat/bear form:
  blue mana above energy/rage. Caster form restores the full mana strip.
- Apogee Tank styling with taller health bars: 112x20 health, 112x5 power, at 2x scale.
  Full character names use Blizzard's native class colors, left-aligned inside health bars with the
  original game font at the same smaller size as NPC names and dark shadow, including
  during combat. Restricted names stay blank. Long names truncate. Health-state and active-resource colors remain.
  A muted level appears immediately to the left of each name; unavailable levels
  show a question mark. Names and levels remain visible in combat; status messages
  still replace them for dead or offline units. Range never hides identity.
- A fine opaque rule divides health from power. A slim Blizzard class-color strip sits flush inside each row's left
  edge, spanning health and power with a dark separator. It remains visible in combat.
  Fully transparent spaces separate
  players, with no outer border or header lane. OFFLINE and DEAD
  replace the name inside the empty health bar. A small cup beside the health bar
  indicates confirmed drinking outside combat, with smaller artwork in a dark inset frame.
  Its countdown shows seconds remaining on the current drink aura when the client
  supplies its duration. Stopping early clears the icon and timer.
  The number is centered on the cup without a seconds suffix.
- Red rage and yellow energy fills use softer tones; the preview handle is shorter
  with smaller, muted lettering. Native class-name colors remain unchanged.
- Incoming heals from all healers appear as a pale-green segment immediately
  after current health. Forever's native calculator caps it at missing health
  and accounts for healing absorption. No numbers or extra settings are added.
- A thin white strip inside the bottom of each friendly health bar counts down
  your own primary HoT: priest Renew, druid Rejuvenation or shaman Riptide,
  including all Classic Renew/Rejuvenation ranks and all three Forever Riptide
  ranks. It covers self, party and selected target. Native aura filtering
  excludes other healers; refresh/removal follows the actual aura. The strip
  does not replace power or cast bars, and adds no click action or setting.
  This display requires the client's native custom aura duration-bar capability;
  clients without it (including the current Era adapter) omit the strip.
  Druids also get separate white Regrowth and Wild Growth countdowns. The fixed
  order from bottom to top is Rejuvenation, Regrowth, Wild Growth. Each line
  hides independently without moving the others. Every lane retains the original
  single-HoT thickness: 3px at normal 2x scale, with 1px gaps. The 40px health
  section reserves room for three full-thickness lines below the centered name
  and role icons, regardless of how many lanes are active. Width, font size and
  the 10px power section stay unchanged.
  Priests have white Renew at the bottom and a yellow Weakened Soul
  countdown above it. Renew drains toward the left and the yellow bar drains
  toward the right. Both follow the active aura and disappear when it ends.
  The yellow bar uses your own Weakened Soul when the client permits exact
  matching. Otherwise another untyped debuff you applied lasting up to 15
  seconds can appear. Permanent and longer effects are excluded. Other
  priests' applications are excluded, so an empty bar cannot confirm
  shield readiness.
  Regrowth includes all nine Classic ranks; Wild Growth includes all three
  Forever ranks. Only your own HoT on that recipient appears in each lane.
  Classes without a matching primary HoT show no strip; Paladin Oath of Light
  and Light's Vigil are not periodic heals and are not included.
- Native left-click targeting when unassigned, with healing click bindings on Left, Right,
  Middle, Mouse 4 and Mouse 5 (plain, Shift and Ctrl). No global binding overrides.
  Standard native target actions also retain the client's spell/item cursor behavior.
- Escape -> Options -> AddOns -> Apogee Heals: Reset positions, Smart buffs
  and Factory reset. Position and healing assignments are saved
  per character.

### Healing bindings

Left-click the **healing icon outside the minimap's lower edge** to open or close
healing bindings. Its border turns gold while the editor is open. Right-click
opens Heals settings. **Right-drag** moves it around the outside rim for this
session only; reload/login resets it to the upper-left of the Apogee cluster,
followed by Keybinds in the middle and Tank below-right. Historical saved angles
are retained but ignored. The orbit
is circular, with radius half the larger minimap dimension plus 16 pixels,
including resized or rectangular maps. It updates on map resize and UI scale
changes. The button locks during combat.
Drop a learned
friendly spell from the player spellbook onto one of fifteen mouse/modifier slots.
Pickup followed by clicking a slot also works. The selected spell ID/rank is kept;
hover to see its name and rank. Active helpful spells (including friendly buffs)
are accepted. Forever Penance is also supported despite its mixed healing/damage
classification; only its four learned castable ranks qualify, and healing clicks
remain locked to friendly recipients. Other harmful spells and all passive spells
are rejected. New manual assignments start empty.

With default spells enabled, empty plain Left uses Priest **Lesser Heal**,
Paladin **Holy Light**, Druid **Healing Touch** or Shaman **Healing Wave**.
Right-click and modifier slots have no automatic defaults.
Each uses its highest learned rank. Defaults are
class-specific and do not write saved assignments.
Your manual spell always takes priority, even if it becomes unavailable. Removing
the override restores the default. The default icon has no remove control; drop a
spell or bandage onto it to override. Warrior, Rogue, Hunter, Mage and Warlock
instead default to **Linen Bandage** on empty Left. It stays selected when you
run out; carry Linen Bandages and meet the item's use requirements to use it.

Drag a tile onto another to move or swap; dropping outside cancels. Use its small
x to remove it. Escape or the minimap button closes the editor. Drag the header to move it
for this session. The editor is unprotected and never casts. Combat closes it and
cancels editing. Preview party rows also never cast.

The editor follows Keybinds' floating-grid design: 36-pixel tiles, four-pixel gaps,
inset icons and a narrow translucent header, with no dialog backdrop. Columns
are Left, Right, Middle, Mouse 4 and Mouse 5, labeled L/R/M/4/5. S- and C- prefixes
identify Shift and Ctrl rows; hover a tile for its full combination, or the header
for editing instructions. Invalid drops explain the issue in chat.

Click a live party row with the assigned combination to cast on that fixed unit.
Spell bindings use an explicit recipient with no alternate target and clear any
remaining targeting cursor. Clicking your own row explicitly targets you.
Range and line-of-sight failure behavior still needs native acceptance.
Plain left-click targets when it has neither an assignment nor a learned class
default. Removing an assignment restores its class default, or targeting when
none is available. Empty Shift/Ctrl slots do nothing,
including on Left. An unavailable assigned spell stays inactive, without targeting
instead. Alt and combined modifiers have no healing
action. Removed or unavailable spells are inactive; unavailable assignments stay
saved and recover when learned again. Spellbook changes during combat apply after
combat. Native WoW enforces spell range, recipient validity and resource costs.

These are local unit-button actions, not global keyboard/mouse overrides or edits
to Blizzard's click-binding configuration. **Mouse 3-5 coexistence with Apogee
Keybinds remains pending live testing**, since Keybinds claims those inputs globally.
Combat routing, target preservation, invalid-recipient behavior and visual layout
also require live acceptance. Test installations do not establish live acceptance.

The addon leaves Blizzard frames and other Apogee addons alone. It does not need
Tank, Keybinds or Party Health Bars installed. No raid/pet frames or shield overlays,
dispel coverage, health/power numbers, profiles
or drinking countdowns.

## Smart buffs

Open **Options > AddOns > Apogee > Heals > Smart buffs** (Apogee DEV for DEV).
Supported buffs appear as soon as you learn them; no discovery cast is needed.
Each buff family has a per-character preference that survives reloads and rank upgrades:

- **Smart:** show useful missing buffs beside their recipient. A yellow border
  identifies a suggested next choice; hover for its reason and native spell tooltip.
- **Manual:** show only when you click the recipient's class strip to expand choices.
- **Off:** hide the family, including in expanded choices.

Left-click an icon to cast on that row's player without selecting them. Modified
clicks do nothing. Native range, mana, reagents and spell restrictions still apply.
Buff choices and their settings close/hide in combat and resume afterward. Self
buffs appear only on your own row. No automatic casts occur.

Paladins have one **Blessings** preference. All learned lasting blessing choices
remain available, with conservative role/class guidance and the highest learned
rank of each ordinary or Greater variant. Any recognized existing blessing
suppresses automatic blessing choices. Expansion lets you select another type;
it does not offer to replace the same type from another caster. **Auras (self)**
controls the separate own-aura choices. Old Might/Wisdom checklist values do not
control these choices and are retained only for compatibility.

Priests maintain Fortitude and Spirit independently: Fortitude serves every
recipient, Spirit is suggested for healers/mana classes, Inner Fire is self-only,
and Shadow Protection defaults to Manual. Druids get Mark for everyone and Thorns
for assigned tanks; expansion offers Thorns for other recipients too. Mages get
Intellect for healers/mana classes and a separate Armor choices group. Warlock
armor alternatives also share a group. Other supported self buffs and Hunter
aspects use the same Smart/Manual/Off controls. Classes without supported spells
show an empty state rather than unrelated spell choices.

Recognized ranks and group versions satisfy their family, including another
caster's buffs. Independent families stay independent. Own buffs can reappear
with a remaining-time label below one minute; another caster's or unknown-source
buff is preserved until it disappears. Unreadable observations never mean missing.
Group versions such as Prayers/Gift/Brilliance count as coverage but are not new
casting actions; Greater Paladin blessings retain their existing explicit actions.

Existing disabled catalog/discovered buffs remain Off unless you choose a new
mode. For grouped armor choices, any legacy disabled variant keeps the group Off.
Additional five-minute upkeep buffs can still be learned from your successful
casts followed by a complete readable own-aura observation within ten seconds.
Their entries use the same controls, and opt-outs survive relearning and rank
changes. Short effects, passive spells, items and pet casts are not learned.
Battle Shout remains handled by Keybinds. See [class support](docs/CLASS_SUPPORT.md).

## Fixed debuff slots and cleansing

Magic, Disease, Poison and Curse each have a permanent position.
The right-hand order is Magic, Disease, Poison, Curse, Movement.
There is no Other icon or reserved position after Movement.
Movement is a fixed Blessing of Freedom spell button, visible only for a paladin
who knows it, with a normal spell tooltip and an unmodified left-release cast
on that row. It remains usable in combat and follows the same friendly/living
gate as cleansing. It has no automatic root/slow detection or debuff highlight;
movement effects remain in their existing debuff categories. Empty positions
stay reserved. The other action positions draw the actual debuff artwork.
The native container selects the highest aura instance ID within each category.
When it disappears, the next instance appears in the same position. Refreshing
an existing instance does not make it newest. Instance ordering is not a promise
of exact application timestamps or danger priority.

Hover shows the selected aura's native tooltip, including during combat.
Large centered white outlined digits show the final minute, without a seconds
suffix. Timers stay blank at 60 seconds or more remaining, then count down from
60 as fractional seconds round up. Permanent effects have no countdown.
Left-button release casts the learned cleanse for that type on the fixed row
recipient; modified clicks do nothing. Magic uses Priest Dispel Magic's highest
learned rank or Paladin Cleanse. Disease/Poison prefer a learned Cure/Purify,
falling back to Abolish/Cleanse. Curse uses the class's learned removal spell.
Only player-spellbook actions qualify; no pet or unlearned actions are guessed.

The gold border means a learned spell matches the type, not that range, mana,
cooldown or immunity will permit success. The game chooses which effects the
spell removes, which may differ from the representative icon. A blank learned
slot can still cast: secure click availability cannot depend on secret aura
visibility. Slots do not move or expand in combat. Preview disables them.

Native aura visuals and transparent secure actions are separate siblings;
no intrinsic OnClick replacement, propagation or secret aura reads are used.
Era and clients lacking the required native methods retain the older separate
spell-button/debuff-strip renderer. Native hover, click-through, layering and
combat acceptance remain separate from offline tests.

## Healing Mouse placement

Healing Mouse opens directly below Keybinds' default Mouse grid, aligned on the
left with a small gap. It also works independently with Keybinds absent or hidden.
Dragging the header saves a per-character position; updates preserve it.

The shared **Reset UI positions** action restores party and editor placement for
the active spec without changing assignments or reminders.
**Factory reset** asks for confirmation, then clears Heals assignments,
reminders and positions for both specs and restores available class defaults.
Other characters, other addons and WoW keybindings are unchanged. Both controls
are locked during combat; confirming an already-open dialog in combat does nothing.

## Spell range

The applied, unmodified left-click spell alone controls health-bar fading.
Confirmed out of range fades health artwork and its text/incoming-heal children
to 45%; in-range or unknown stays fully opaque. Buff buttons are sibling frames
and retain their own exact-spell range checks without inheriting this fade.
An empty left slot or bandage uses guarded 40-yard proximity (inclusive), keeping
non-caster group distance useful. A spell's unknown range never falls back to
proximity. Right-click and modifier bindings do not alter this cue. The Near/Far
and per-click labels are removed. Power and support icons retain normal opacity.
No casting or recipient changes. Native appearance/combat acceptance pending.

## Drinking limitations

The original addon supplies a small set of candidate Classic drink identities.
Only IDs resolved by Forever's own spell API enter the recognition list, along
with their localized names. Helpful auras must be readable and match one of
these identities. Unknown, restricted, failed or incomplete scans show no icon;
absence of an icon does not prove the member is not drinking.

The local export validates the API, not server aura data. Actual Forever drinks
and localized equivalents still require live testing. There are no mana-based
guesses, thirsty warnings, countdowns, alerts or messages.

## Architecture

The addon identity remains `ApogeeHeals`, its display title is **Apogee Heals**,
and its author is **notify353**. Feature folders contain PascalCase Lua modules;
`docs`, `scripts` and `tests` hold supporting material. These conventions match
the independent Apogee addons without introducing a shared runtime or dependency.

`ApogeeHeals.lua` composes private addon modules. Core owns client access,
native display sinks and character storage. PartyFrames owns rendering, secure
unit buttons and event lifecycle; Drinking owns recognition; Bindings owns spell
validation and secure click assignments; UI owns style, settings and the binding
editor. Buffs owns class-independent discovery, missing-buff icons and the watch
list. Only an event-triggered one-shot timer is
used for live refreshes; OnUpdate handlers run during active spell-range sampling, dragging or the visible
animated preview (drawing capped at twenty times per second).

Unchanged buff reminders retain their secure setup; watched spell scope is
resolved once per refresh and hidden pickers refresh on reopening. Bindings
resolve once per combination for all fixed recipients. Pending refreshes pause
between leaving and entering the world. Aura observations remain fresh;
offline work-count measurements are in `docs/PERFORMANCE_REVIEW.md`.

IncomingHeals owns a native calculator and clipped preview bar per health frame.
Prediction events refresh through the same coalesced event loop. Unavailable
prediction APIs or reads clear the preview while ordinary frames keep working.
No incoming-heal estimate is computed in Lua or saved. The owner confirmed predictions visible in game;
combat, cancellation and multi-healer cases still require live acceptance.

Protected buttons are created outside combat with immutable unit tokens.
Native visibility drivers own their show/hide behavior. Dragging moves an
independent handle; the protected anchor follows only outside combat. Combat
stops the handle immediately and saves the last safe position after combat.
No custom restricted snippets or global WoW API replacements are used.

`ApogeeHealsDB` stores one version 3 setup until unlock. Version 4 holds two
independent setups. Each includes a learned upkeep-buff watch list,
a mouse-combination-to-spell-ID binding map,
and position x/y offsets in scaled UI units
relative to screen center. Invalid or off-screen positions recover safely.
A newer schema is preserved untouched and disables startup with an explanation.

## Development

Run `pwsh ./scripts/test-local.ps1` for Lua 5.1 parsing, TOC checks, mocked
scenarios and whitespace checks. Run `pwsh ./scripts/check-wow-api-export.ps1`
before API changes; it checks the installed build and export file freshness.
See docs/API_REFERENCE.md for matching-source authority and optional native
contract tests. Mocked engine behavior does not establish live combat safety.

After a central build, run `lua tests/generated_dev.lua <ApogeeHealsDev-root>`
against its generated child folder for buff discovery/defaults/tooltips and
minimap placement/dragging under
the real DEV identity. The harness mocks admission as granted; central checks
separately own admission, pin hashes and distribution isolation.

No installation or deployment is performed by these scripts. Requested addon
changes include local installation after checks into Interface/AddOns/ApogeeHeals
in the verified Forever beta client, with a rollback backup and copy verification.
Preserve unexpected user edits and saved data; publication requires separate approval.
Follow docs/ACCEPTANCE.md before calling this prototype playable or releasing it.

MIT licensed. Tank style/access/display patterns and the original Party Health
Bars drink identity list are adapted from notify353's MIT-licensed addons;
the original copyright notice is retained in LICENSE.

Reset positions and Factory reset are grouped last in Settings, in that order,
with matching button dimensions and spacing across Heals and Keybinds.

Healing Mouse assignments also apply to the selected target bar,
including learned class defaults, plain/Shift/Ctrl mouse clicks and bandages.
Each click uses that bar's recipient; native game restrictions decide whether
its spell or item can be used. Changes to assignments remain locked in combat.


### Unified Defaults

Defaults clears this character's healing assignments, buff preferences and positions. Use the top-right Defaults button and confirm; changes are blocked in combat.

Target buff suggestions appear only for living friendly player characters out of
combat. NPCs, pets, hostile players and unknown target identity are excluded.

Click the class-color strip on a player, party or friendly-player target bar to
show learned buff options in the existing icon row on the left, even if buffs
are already active. Click an icon to recast or change the buff. Click the strip
again to return to normal missing-buff reminders. Expansion works outside combat
only and resets on combat entry or target/group changes. No extra panel opens.

Buff reminders also appear when your buff has less than 60 seconds remaining.
Large centered white digits count down once per second without a seconds suffix,
matching the debuff timers. Long durations stay unnumbered in manual expansion. Refreshing the buff hides
the reminder again. Missing buffs have no timer; permanent or unreadable durations
are never guessed. Expanded options show known remaining times as well.

Buffs applied by someone else (or with unknown caster identity) remain covered
until they disappear. Their matching recast choices are hidden to avoid replacing
a stronger or talent-improved buff. Other blessing types remain available through
the strip. Early refresh reminders apply to your own confirmed applications.

Automatic spell assignments are off initially, including existing characters.
Use **Apogee > Keybinds > Enable default spells** to switch built-in Keybinds and Heals
spells on or off for this character. Custom assignments keep their locations
and always take priority. Changes are unavailable during combat.
