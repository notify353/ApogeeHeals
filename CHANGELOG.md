## Unreleased - 2026-12-31

- Increase the tank HUD health and cast bars from 2 px to 4 px while keeping the same row height.

- Recover late spell starts and recognize casts with a hidden name and missing cast ID. Keep other events working if one registration fails. Simplify row cleanup and initialize static demo elements once.

- Show enemy health on the right half of each tank threat row. Timed casts and channels temporarily replace the cyan health line with amber progress.

- Skip confirmed totems in the tank threat stack. Keep tracking enemies when WoW hides their creature type.

- Separate threat event handling, row assignment and display updates for easier maintenance.

- Keep newly engaged enemies in order when all eight rows are occupied and fill vacancies during the same update.

- Reduce threat work during pulls and combat while updating every visible enemy on threat events. Preserve stable slots, fresh debuffs and periodic recovery.

- Wait for delayed talent data at login and during switches. Discard interrupted window drags and preserve unrecognized dual-spec saves.
- Heals now saves click bindings, party and editor positions, threat visibility and buff preferences separately for each Forever spec.

## Unreleased - 2026-12-24

- Delay Heals startup until player login on fresh launches and UI reloads. Late loads can start immediately. Protected frames still wait for combat to end.

## Unreleased - 2026-12-21

- Refresh affected combat rows together, keep target selection immediate and discard callbacks from previous zones. Reuse unchanged cleanse actions, visibility rules and aura filters.

## Unreleased - 2026-12-19

- Recognize reviewed Forever build 71542 at startup. Required API checks still apply.

## Unreleased - 2026-12-18

- Remove the target-of-target bar in every group mode. Keep the selected target and its healing clicks in place.

## Unreleased - 2026-12-17

- Restore range fading during combat after zoning, refresh player and target values on arrival, and combine repeated roster aura updates within a frame.
- Keep the player bar visible in raids and battlegrounds. Refresh target and target-of-target values immediately when switching or clearing a target.

## Unreleased - 2026-12-13

- Keep permanent and long debuffs off the priest's yellow shield countdown. Match Weakened Soul directly when the client permits.

## Unreleased - 2026-12-11

- Combine combat aura bursts and overlapping party threat updates. Keep target health, power and cast feedback immediate without repainting unrelated rows.

## Unreleased - 2026-12-09

- Recognize reviewed Forever build 71346 in the startup notice.

## Reviewed Forever API — 2026-12-05

Fresh owner export and executable/product metadata verify Forever71309/16001.
All283 central references are current;282 are byte-identical to71139 and only
the generated documentation TOC changed (all643 entries exist). Recognize the
reviewed build in the informational startup notice; preserve prior reviews,
future-build warnings and actual capability checks. No gameplay or saved-data
contract changed. Central evidence owns this review; native acceptance is separate.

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

## Unreleased — 2026-12-05

- Add compact amber elevated-threat/red aggro indicators beside the five party
  health rows, independent of the tank display. Preserve clicks and side icons.
- Add isolated preview examples and failure/lifecycle regression coverage.
- Current-client API and native acceptance explicitly deferred by the owner.

## Unreleased - 2026-11-27

- Stop range polling immediately while loading or previewing, including when an optional aura display error interrupts driver teardown. Resume through normal world entry or preview exit without hiding the original error.

- Check native context access before reading a discovered nameplate unit. Skip denied frames before calling methods that can raise an addon-action-blocked warning; keep the existing non-forbidden fallback on clients without the access check.

- Stop target health, power and cast event bursts from rebuilding every target-of-target aura group. Keep health/casts immediate, batch aura notifications and preserve immediate alias changes, polling and world-transition recovery.

- Choose the yellow catalog-buff recommendation after range and timer filtering, so it follows the remaining usable choices and recovers as recipients move. Consolidate recommendation selection at display time.

- Hide out-of-range buff choices when native spell range is unavailable but checked distance exceeds that buff's reported limits. Restore choices on movement; preserve native results, self buffs and resurrection cues.

- Remove the native right-side Other debuff icon and its reserved space. Keep four cleanse categories and Movement/Freedom in order; retain the yellow in-health debuff progress bar.
- Use bright yellow for the priest own-debuff progress strip so it stands out against green health and white HoTs. Preserve drain direction, full thickness and native timer behavior.
- Reverse the priest own-debuff progress fill: it stays anchored right and drains left to right. HoTs retain their left anchor and opposite drain direction; native remaining-time behavior stays unchanged.
- Keep every progress lane at the original single-HoT thickness. Increase health height to fit three full-thickness lanes below the name and role icons; preserve width, fonts, power height and aura behavior.
- Add an experimental native own-debuff countdown above priest Renew, matching the thin white druid progress bars. Exclude the four cleanse categories; allow Weakened Soul without claiming exact identity or shield readiness. No estimated timer or aura reads.
- Move food/drink immediately left of Forever party/player bars, shifting buff and resurrection buttons left to avoid overlap. Add a fixed learned paladin Blessing of Freedom button between Curse and Other; keep native debuff timers, cleansing and combat gates. Freedom is a manual action, not a movement-debuff detector.

## Unreleased - 2026-11-25

- Recognize reviewed Forever71139; preserve capability guards and gameplay behavior.

## Unreleased - 2026-11-22

- Accept learned castable Forever Penance ranks in the Healing Mouse editor despite their harmful/not-helpful classification. Keep exact chosen ranks, friendly-only secure recipients, combat locks, restricted-data guards and recovery after temporary metadata failures. Ordinary harmful spells remain rejected.

## Unreleased - 2026-11-20

- Recognize the reviewed Forever71037 client without a stale-review warning; retain capability guards and future-build notices.

## Unreleased - 2026-11-19 healing click recovery

- Preserve healthy healing bindings on ordinary combat exits, while still applying deferred spell changes. Restore loading state and pending bindings before optional aura presentation, and keep range polling alive after an initial display error.
- Recover healing click bindings automatically after temporary spell or bandage metadata failures. Pause recovery during combat/loading and preserve saved assignments.
- Keep unavailable automatic heals inactive instead of turning their click into targeting; stop rewriting unchanged secure action attributes.

## Unreleased - 2026-11-19

- Restore priest Magic debuff borders and cleanse clicks when learned Dispel
  Magic is classified as not helpful by Forever. Both ranks remain supported.

## Unreleased - 2026-11-17

- Recognize the reviewed Forever70959 client without a stale-review warning.

## Unreleased - November15 client review

- Recognize reviewed Forever70938 without a stale startup warning.

## Unreleased

- Grey out visible resurrection icons on confirmed out-of-range spell results,
  restoring color as you move within range without disabling the click action.

- Detect learned resurrection spells even when Forever classifies them as not
  helpful; retain active/non-harmful checks and the strict ordinary healing filter.

- Keep resurrection available after release without filtering by unit range;
  let the first target-side button remain visible for dead recipients.

- Show learned Priest, Paladin and Shaman resurrection spells beside dead party
  members and friendly player targets, with strict recipient clicks outside combat.

- Fix distant party members appearing in range when the healing-spell check is
  unavailable. Use guarded spell-specific proximity and a distinct unknown fade.

- Show automatic expiring-buff reminders only in their final minute, with large
  centered seconds-only countdowns matching the debuff style.

- Show pale-blue striped total-absorb overlays on friendly health frames, with
  native full-health overflow placement and immediate shield-consumption updates.

- Give Druids separate white Rejuvenation, Regrowth and Wild Growth countdowns
  in fixed rows inside each friendly health bar, showing only their own casts.
  Keep the existing frame size, names, power and cast bars.

- Show your own Renew/Rejuvenation/Riptide duration as a thin white health-bar strip on
  friendly self, party and both target frames when native aura timers are available.
  Riptide includes all three Forever ranks; only your own casts are selected.
  Export refresh for the updated client was deferred; native acceptance is pending.

- Recognize the centrally reviewed Forever70790 build without a stale warning; retain warnings on unreviewed builds and required API checks.

- Keep dead target and target-of-target names visible, label DEAD/OFFLINE, and clear stale health, power and cast artwork.

- Apply capability-based runtime admission across Era/Forever and DEV/PROD; version and legacy-package labels no longer disable working features.
- Keep Follow/Inspect available independently when talent inspection or another action is unavailable; retain per-action range and combat checks.

## Unreleased - targeted startup hardening

- Track pending/initializing/active/failed startup; stop partial UI and owned drivers on failure without clearing assignments or preferences.
- Register the launcher only after successful startup; presentation failures do not disable healing. Recovery from startup failure requires reload.

## Unreleased - reset UI positions

- Add shared position-only reset without changing bindings or gameplay settings.

## Unreleased - concise healing tooltip

- Reduce the healing editor header tooltip to automatic versus assigned spell
  rank behavior. No binding or gameplay changes.

## Unreleased - Classic bandage classification

- Accept the ten standard Linen-through-Runecloth bandages when the client
  reports generic consumable metadata. Keep dedicated bandage-category support.
- Repair bag drops and the automatic Linen icon/action without accepting other
  generic consumables or changing saved assignments and combat restrictions.

## Unreleased - local validation repair

- Accept the required shared UI source dependency in the local test runner;
  still reject missing, duplicate, cross-family or extra dependencies and wrong
  launcher interface versions. No runtime or saved-data change.

## Unreleased - Linen Bandage default

- With defaults enabled, Warrior, Rogue, Hunter, Mage and Warlock get Linen
  Bandage on empty Left. Manual spells/bandages override it; clearing restores it.
- Keep the item selected without supplies; native item-use requirements apply.
  No Right defaults, settings reset or change to the four healing-class defaults.

## Unreleased - left-click healing defaults

- Empty left-click defaults to the highest learned rank of Priest Lesser Heal,
  Paladin Holy Light, Druid Healing Touch or Shaman Healing Wave when shared
  default spells are enabled. No automatic right-click or modifier defaults.
- Manual spells and bandages take priority; clearing restores the default.
  Preserve manually assigned shields and update the editor's explanation.

## Unreleased - combined minimap controls

- Left-click toggles available editors together. Right-click lists component
  settings directly and Reset minimap position. Keep saved position and combat guards.

## Unreleased - shared Apogee launcher

- Join the required Apogee UI support addon: one green launcher, independent
  editor actions, shared settings and per-character position. No gameplay reset.
- Era validation is separate; Forever source preparation awaits fresh authority.

## Unreleased - Era party aura compatibility

- Restore party/friendly-target debuff icons and learned cleansing highlights through a private Era reader. Preserve secure actions, fixed geometry and Forever runtime.
- Add regressions for combat updates, all cleanse classes, unknown data, tooltips and lifecycle cleanup.

# Unreleased - isolated Classic Era candidate

- Add a separately selected Era adapter and TOC; default Forever loading and pins remain unchanged.
- Era behavior is provisional until native acceptance; see Era/README.md.

## Unreleased - Target actions beside name

- Place three eight-unit action icons inside the right end of target health, matching role-icon size and spacing. Reserve name space to avoid overlap.

## Unreleased - Player-only druid mana (2026-10-20)

- Keep split mana/form power only on your own druid player bar. Party, target
  and target-of-target bars show one active resource, including self targets.

## Unreleased - Target action spacing

- Raise the action icons four screen pixels to sit directly beneath the target bar.

## Unreleased - Simple left-click range

- Restore health-only range fading from unmodified left click; retain non-caster proximity and independent buff range. Remove extra indicators.

## Unreleased - Shared target action range

- Show all three target actions together only when Follow and both Inspect actions pass native availability and range checks; refresh while moving.

## Unreleased - Talent icon readability (2026-10-20)

- Enlarge the Inspect Talents artwork from 10 to 13 units and restore its color.

## Unreleased range refinement

- Separate teammate proximity from per-spell click range; retain warrior proximity and neutral unknowns.

## Unreleased - Icon-only target actions

- Remove action labels and the wide background; center three evenly spaced icons beneath the target bar. Retain hover tooltips and combat hiding.

## Unreleased - Target druid power (2026-10-20)

- Extend split mana/resource bars to target and target of target while retaining
  player/party coverage and the temporary target cast indicator.

## Unreleased - Druid mana in forms (2026-10-20)

- Split druid player/party power strips equally in cat/bear form, with mana
  above energy/rage; restore full mana in caster form.

## Unreleased - Target actions (2026-10-20)

- Replace per-party actions with one fixed, compact Follow / Inspect / Talents
  strip beneath the target bar, visible for another friendly player outside combat.
- Add clear short labels, muted icons and a gentle hover highlight in the existing
  gap above the player's bar. Buff choices no longer move the controls.
- Cancel pending talent inspection on target changes as well as combat, roster,
  zoning and expiry; retain click-time native range and recipient checks.

## Unreleased â€” Smart buffs

- Fill leveling Paladin recommendation gaps with suitable learned blessings:
  tank/unassigned Kings, Wisdom, Might; damage Might, Kings, Wisdom.

- Tune five-man blessing guidance: Might for Warrior tanks, Wisdom for Hunters,
  Kings for Paladin/Druid tanks; retain role-first healer/melee choices.

- Replace the legacy reminder checklist with learned-spell Smart, Manual and Off
  controls, shared by blessings, class upkeep, armor choices and auras/aspects.
- Preserve Paladin guidance; keep stacking buffs independent, filter Spirit and
  Intellect to mana users/healers, and suggest Thorns for assigned tanks.
- Default Shadow Protection to Manual. Preserve existing opt-outs, foreign-caster
  coverage, combat hiding and fixed-recipient click casting.

## Unreleased - Remove Focus diagnostic (2026-10-20)

- Remove temporary Focus health checks and their tests after the owner selected
  Blizzard native health alerts. Preserve all other Heals features and settings.

## Unreleased - Indicator combat visibility

- Place the party leader crown to the left of the role icon.
- Hide role and party leader icons in combat; restore current assignments afterward.

## Unreleased - Assigned party roles

- Show the game's assigned tank, healer or damage role beside the party leader crown.
- Leave unassigned or unavailable roles blank; update on role and roster changes.

## Unreleased - Party leader

- Show a gold crown on the party leader's row, updating on leadership changes.

## Unreleased - Level readability

- Match level text to the compact name font so two-digit levels fit without ellipsis.

## Unreleased - Optional default spells

- Add one per-character Enable default spells checkbox in the Keybinds settings group, off initially.
- Toggle automatic Heals and Keybinds assignments without changing custom spell locations.

## Unreleased - Forever 70450 review

- Review the refreshed Forever 1.60.1.70450 export and update the known-build baseline.

## [Unreleased]

- Update central development workflow paths to ApogeeForever; no gameplay or installation changes.

- Reserve the full class-color strip and its seam for buff input, excluding it
  from the row's healing hitbox. Absorb all mouse buttons; left release toggles
  buffs outside combat for every class.

- Hide automatic and expanded buff options when that spell is out of range of
  its recipient; restore them as the recipient returns to range.

- Recognize unlisted buff ranks by client-localized names, including Greater,
  Prayer and group variants. Apply coverage and replacement protection across
  class buff reminders instead of relying only on fixed aura spell IDs.

- Preserve buffs from other players until they disappear, avoiding early reminders
  and same-family replacement choices that may fail with "a more powerful spell".
  Other blessing types remain selectable; your own buffs retain early reminders.

- Keep buff timer text inside the icon with smaller outlined type and compact
  minute/hour labels; retain m:ss for the final two minutes.

- Fix the lower class-strip click area over the power bar opening buff options
  instead of falling through to the row's healing action.

- Show buff reminders below two minutes remaining, with a live m:ss countdown
  on the existing icon. Missing buffs remain actionable without a timer. Permanent
  or unreadable timing stays unlabelled. Reminders remain outside combat only.

- Click a player's class-color strip to show buff options in the existing icon
  row on the left, including buffs already active for recasting or replacement.
  Click again to restore missing-buff reminders. Out of combat only; no panel.

## October 11 - Consistent minimap controls

- Match minimap tooltip styling and instructions across Keybinds and Heals.
- Right-click opens settings; hold right-click and drag to move, without opening
  settings on drag release. Left-click retains its existing editing action.

## October 11 - Friendly player target buffs

- Show target buff suggestions only for confirmed friendly player characters.
- Hide suggestions for NPCs, pets, hostile players and unknown target identity.

## Unreleased - consistent settings typography

- Use native gold titles/headings, small white labels, light-gray help and a matching parent backdrop. Preserve existing controls, saved settings and gameplay.

## Unreleased - grouped settings

- Nest this addon under the shared Apogee settings parent (Apogee DEV in development). Only loaded addons with settings register a child page; existing controls and saved preferences remain independent.

## Unreleased

- Match startup build-review warnings to the verified Forever 70205 export and test against review metadata to catch drift.

- Remove the raid-marking feature completely, including its button, module, loader/startup hooks and dedicated tests.

- Add an out-of-combat priority-mark button: secure circle for confirmed bosses or skull for mana enemies, preserving existing target icons and refusing occupied or unreadable destination icons. Requires a physical click; no automatic reassignment.

- Disable automatic raid marking after live Forever testing produced a Blizzard-only blocked-action popup. Keep the marker module inert so existing DEV installations update safely.

- Keep party names and levels visible at any range; show out-of-range and unknown distance through fading only, with no range labels.

- Use a 40-yard party distance fallback when slot one has no usable spell range; dim and label unknown distance instead of implying nearby.

- Restrict automatic raid marks to bosses and mana enemies; remove health selection. Allow native marking despite restricted existing-icon reads, retain occupied destination icons, and report unavailable marker/mana checks.

- Add automatic circle for detected bosses and sticky skull for mana enemies while the threat meter is enabled. Use lowest readable health only when no mana candidate exists; unavailable data leaves marks unchanged.

- Keep a chrome-gray target indicator on unselected threat rows, with the existing gold highlight for the selected enemy.

- Make non-mana threat row backgrounds fully transparent, including native restricted-value lanes.

- Coalesce threat-event bursts, ignore unrelated unit/aura events, and refresh at
  0.1-second fallback intervals with one detailed threat read per stable row.
- Avoid repeated aura binding, unchanged colors, empty-row cleanup and fill resets;
  clear native debuff bindings when a nameplate token starts a new lifetime.

- Keep mana-capable threat rows blue when maximum mana is restricted, using native fills for the background and threat masks.

- Promote approved demo icon layout, scale, and centered counts to native live enemy debuffs.

- Add a subtle half-unit gap between demo debuff icon frames and retain group centering.

- Match demo debuff icons to Keybinds with cropped artwork, dark inset frames, and outlined/shadowed white counts.

- Restore white demo Sunder counts while retaining the thick black outline.

- Use bright yellow, thick-outlined demo Sunder counts for stronger contrast.

- Order enemy indicators as Sunder, Thunder Clap, Demo Shout and hide unconfirmed slots.

- Narrow threat bars for side clearance and center demo stack counts inside icons.

- Pack demo debuff icons edge-to-edge, overlay outlined stack counts, and enlarge the centered demo.

- Center the entire threat group horizontally and enlarge it by ten percent.

- Preview warrior spell icons and separate one-to-five Sunder counts in Threat demo.

- Move the selection marker outside the threat fill and space debuff labels after it.

- Widen the selected enemy gold marker for easier visibility.

- Replace the selected enemy outline with a slim gold right-edge marker.

- Replace the mana-type edge strip with subdued blue/charcoal row backgrounds
  in live/demo modes, matching native masks and using the full width for threat.

- Double the gray/blue mana-type strip width while preserving the overall
  threat row width and centered placement.

- Anchor the first threat bar center at screen center; additional stable rows
  extend downward without moving that first row.

- Narrow threat bars by one third while keeping row height, debuff text size and
  fixed screen-center anchor, to fit between keybind and healing frames.

- Hide status font regions explicitly so warning color updates cannot restore
  LOST, question marks or dashes inside the bars.

- Lock the threat stack to screen center, disable dragging, and hide header/footer
  with no reserved padding. Empty rows leave the meter transparent.

- Hide threat status words/symbols inside live and demo bars; preserve fill,
  warning colors and adjacent debuff indicators.

- Simplify Demo Shout and Thunder Clap indicators to D/T with active green color,
  including the demo; keep Sunder stack counts. Owner verified native indicators.

- Replace enemy aura Lua scanning with native player-filtered aura containers
  and native Sunder stack text, following the current client display contract.

- Track player-applied Sunder stacks, Demoralizing Shout and Thunder Clap in
  compact S/D/T labels beside each threat row; unknown scans never imply absence.

- Keep tanking lead readings on the center/right side, including restricted zero:
  no-comparison no longer becomes a full left deficit. Non-tanking deficits remain.

- Add native last-value displays to frozen Threat checks so solo/group percentage
  semantics can be verified, without Lua calculations or storage of secret values.

- Remove the separate live target slot: all eight rows track stable nameplate
  lifetimes, and targeting only changes the outline. Refresh client API review.

- Render restricted threat percentages through native centered masks/ranges and
  select secret tanking lanes with native alpha sinks instead of clearing bars.

- Explain empty live threat stacks with idle/no-tracked-enemies status so an
  enabled meter no longer presents only a blank Threat heading.

- Tighten live/demo threat row gaps to a thin separator without changing bar thickness.

- Remove HP strips and health reads from live/demo threat rows, shortening rows
  to keep attention on centered threat, warning colors and target selection.

- Remove mob names and levels from live/demo threat rows and shrink to narrow
  bar-only rows, retaining HP, mana rail, warnings and target outline.

- Reduce threat stack width and row spacing for roughly 36% less screen area,
  retaining readable names, centered threat, thin HP and selected-target outline.

- Adopt compact name/level threat frames with center-origin fill, mana-type left
  rail, thin mob HP and selected-target outline in live and solo demo modes.
  Guard centered arithmetic behind public-value checks; restricted data shows ?.

- Add a settings-enabled solo threat demo using the live row layout, scripted
  animation and warning examples. No live threat reads or saved demo state;
  combat closes the demo and restores the configured live meter.

- Replace raw threat totals with prototype relative-threat bars using native
  tank/non-tank percentage selection, a fixed 0-200 scale and 100 reference tick.
  Preserve stable rows, targeting and independent warnings; clear unusable data.
  Grouped percentage semantics and live rendering remain pending acceptance.

- Show frozen combat sampling coverage: total/polled samples, skipped checks,
  combat duration, first/last sample times and the longest unsampled gap.

- Add optional session-only threat checks with Lua-read and native-call PASS/FAIL
  results. Failures latch during combat and freeze afterward for screenshots.

- Recognize Forever's native Camelot project identity and retain legacy client
  identification. Stop rejecting compatible Forever clients because their
  interface number differs; required API and family-isolation checks remain.


- Default the prototype threat stack off; opt in with its existing settings
  checkbox. Disabled panels perform no threat reads or polling; explicit choices persist.
- Hide the reserved threat target row outside combat, removing the idle selection
  UNKNOWN placeholder while keeping stable encounter rows independent.
- Preserve independent lead warnings when detailed threat is unavailable. Display
  restricted native warning risk, threat amount and aggro through native sinks;
  clear stale values on failure/removal. Solo and dungeon live retests remain pending.
- Add a movable eight-row tank threat stack with stable mob slots, normal-target
  highlighting, explicit native lead/aggro warnings and conservative unknown states.
  Keep continuous centered bars disabled pending proof; live dungeon acceptance
  is separate from mock/source checks and central DEV installation.
- Refresh the Forever API baseline to 1.60.1.70124 and review threat/nameplate sinks.

- Add one confirmed top-right Defaults button combining settings and position resets.

# Changelog

## Unreleased

- Display restricted target and target-of-target names through native text sinks
  instead of blanking them in instances; use the same safe path for party names.

- Remove Battle Shout from pre-group buff suggestions, including saved generic reminders.

- Match all side icons to settings-tile size and spacing, center them vertically,
  and contain gold borders inside the tiles so stacked rows stay separated.

- Add researched class upkeep, friendly Priest/Shaman/Druid/Mage cleansing,
  Hunter own-aspect choices, and native player weapon enchantment displays.
  Preserve Paladin controls and document pet/group/item interaction limits.

- Add buff choices, recommendations, cleansing and native debuffs to the friendly selected target.

- Highlight a role-first, class-fallback blessing suggestion in yellow, with a tooltip explanation.

- Limit blessing choices to lasting party buffs; exclude Protection, Freedom and Sacrifice.

- Offer all learned blessing variants on each unblessed player/party row, with matching left-side geometry.

- Offer learned Paladin auras beside the player buff reminders when their own aura is off, outside combat.

- Detect eating as well as drinking and show the active aura native tooltip on hover.

- Center the drinking countdown without a seconds suffix, dim idle cleansing
  buttons, and match left-side buff reminder size and spacing to the right side.

- Show native seconds remaining on the drinking cup without changing its position.

- Align right-side icons with the full health-plus-power height using square
  artwork and consistent spacing; keep cleansing glows within the row gaps.

- Add permanent learned Purify/Cleanse buttons beside Paladin player/party bars,
  with independent native gold glows for matching debuff types and fixed-unit clicks.

- Display up to eight native harmful-aura icons to the right of player/party
  health bars, with native tooltips and space for the drinking indicator.

- Remove the target-of-target helper caption and its reserved drag-handle space.

- Correct Forever surname display by joining the separate name and surname
  returns, matching the client's Camelot name formatter with public-value guards.

- Show native cast/channel progress in the selected target's existing power
  strip, restoring power when casting stops without increasing frame height.

- Display full readable player names, including surnames and hyphens.

- Use the smaller NPC name font size consistently for player, party, target,
  target's target and preview names, including after changing target type.
- Keep readable player/party names and levels visible during combat. Preserve
  restricted-value handling and dead/offline/out-of-range status presentation.

- Move target and target's target above the player/party stack, left-aligned
  with a full-row gap, increased after the first in-game spacing review. Keep both bar sizes and the saved party position;
  reserve space for the drag handle at the screen's top edge.

- Match Essentials with a near-opaque dark settings background behind controls,
  preserving behavior and saved settings.

- Allow bag bandages on Healing Mouse tiles, with saved item identity, icons,
  drag/swap/remove and native secure use on the clicked party member.

- Bring minimap button centers onto the shared nominal tangent orbit: half the
  larger minimap dimension plus 16 pixels, with equal 46-pixel-minimum chord gaps.
  Preserve native border padding and artwork; painted rim alignment needs live review.

- Reset the minimap icon to the upper-left of the default cluster on
  reload/login. Right-drag applies for the current session only, including across
  resize/zoning; historical saved angles are retained but ignored.

- Default Healing Mouse to the right edge of the optional same-family Keybinds
  Weapons header with aligned tops and an eight-pixel gap. Preserve manual placement per
  character; use centered standalone placement when the anchor is unavailable.

- Fade each row and show OUT OF RANGE only when the exact applied unmodified
  left-click spell reports a public out-of-range result for that fixed recipient.
  Unknown/private results clear feedback; range-only sampling preserves combat actions.

- Disable the rejected Purify native-button composition after the live client
  reported forbidden OnClick replacement warnings. Preserve existing buff layout
  and report the feature unavailable; poison-triggered combat Purify remains blocked.
- Correct minimap dragging to a smooth circular orbit using half the larger map
  dimension plus 16 pixels; preserve the current session angle on resize.
- Place the minimap button outside the rim at the upper-left cluster default; right-drag changes only the current session. Preserve artwork and
  clicks, suppress clicks after dragging, and adapt to map resize/UI scaling.
- Paladins get learned Might reminders without discovery; learned Wisdom is
  available unchecked in Buff reminders. Preserve opt-outs and prior blessing
  priority, upgrade seeded ranks, and show at most one missing blessing per unit.
- Buff reminder hover uses Blizzard's native tooltip for the exact spell/rank;
  clear it when the reminder changes, hides, changes roster or enters combat.
- Show the shared green Apogee brand icon in the native AddOns list using a
  bundled copy of the existing artwork and addon-local TOC metadata.
- Avoid unchanged buff-action/visibility setup, hidden picker rebuilds and
  repeated per-recipient spell/scope lookups. Suspend queued refreshes while
  leaving the world; keep fresh aura observations and combat-safe updates.
- Reviewed Forever 1.60.1.70009 export and refreshed the build-warning baseline.
  Confirmed existing notify353 metadata, independent feature-folder organization
  and Forever-only startup. Retained client-validated inherited spell identities;
  current-build live acceptance remains pending.
- Reject inaccessible API table contents before indexing spell/aura data;
  require the native table-access guard at startup. Missing optional spell APIs
  leave saved actions inactive and recover safely when available again.
- Initial standalone Forever-only five-player frames with native left-click
  targeting, raid hiding and per-character positioning.
- Tank-inspired health/power bars at 2x scale, taller health fills, an opaque
  health/power rule, transparent player spacing and no outer border.
- Readable left-aligned class-colored names with muted levels, hidden in combat;
  dead/offline states clear resources and replace names.
- Confirmed readable drinking auras display a compact framed icon outside combat.
- Native incoming-heal segments from all healers, capped at missing health,
  without addon-side calculations on restricted values.
- Two native settings: Unlock frames and Reset position. Unlock shows a full-party
  animated demo starting at full health/power and returning to full after damage,
  healing, resource use, drinking, offline, dead and simulated out-of-range states.
- Lua, TOC, whitespace, mocked behavior and matching-export contract validation.
  Healing click bindings and clickable buff reminders are implemented. Full live
  acceptance remains pending; live range detection remains deferred.

## Defaults update

- Provide one confirmed top-right Defaults control; consolidate reset controls and preserve combat safeguards.
# Unreleased - Era live threat debuffs

- Add an Era-only public-aura renderer for player-owned Sunder Armor, Thunder Clap and Demoralizing Shout, including Sunder stacks. Era has no native Forever aura-container widget.
- Preserve stable threat rows, demo behavior and Forever rendering; fail closed on unreadable/failed scans and reuse fixed artwork without combat layout changes.
