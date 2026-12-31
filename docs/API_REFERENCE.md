## Tank threat health and spell progress - 2026-12-31

The Forever 71619 / 16001 export covers UnitDocumentation.lua,
SimpleFrameAPIDocumentation.lua and SimpleStatusBarAPIDocumentation.lua.
RegisterUnitEvent scopes health and spell updates to occupied nameplates.
Use the bound unit even when event arguments are restricted. Pass health
and maximum health to native status bars without calculating a percentage.

The target frame and threat rows share the same cast lookup. In both
UnitCastingInfo and UnitChannelInfo, result 6 is the required NeverSecret
isTradeskill boolean. Either boolean value confirms a spell even if its name
is restricted and the optional castBarID is absent. Partial results can
still identify a spell by a readable ID or nonempty name.

UnitCastingDuration and UnitChannelDuration can return nothing. A missing
or rejected duration leaves health visible. A start without a usable timer
gets one retry on the first recovery pass at least 0.1 seconds later. Stop
events recheck the current spell to handle overlapping casts. Active timers,
failed displays and incomplete event subscriptions use the half-second
recovery interval. Native combat delivery and visibility need confirmation.

## Tank threat totem filter - 2026-12-31

The central Forever 71619 / 16001 export verifies UnitCreatureType in
UnitDocumentation.lua. Its second result is the numeric creature type.
SecretPredicatesDocumentation.lua covers SecretWhenUnitIdentityRestricted.
Check access before inspecting the ID. Only [Totem (11)](https://warcraft.wiki.gg/wiki/UnitCreatureType)
excludes a nameplate. The localized name is unused.

Check on discovery or addition. For an unavailable ID, keep normal threat
tracking and retry once on the first full refresh at least 0.1 seconds later.
Store only the public retry deadline or a settled flag for that nameplate.
Removal, token reuse and HUD reset discard the decision. Confirm combat
readability with a hostile totem in game.

## Active talent groups in Forever 71619 / 16001 - 2026-12-27

The central live export check covers SpecializationInfoDocumentation.lua
(GetActiveSpecGroup and ACTIVE_TALENT_GROUP_CHANGED) and the Camelot
Blizzard_ClassTalentsFrame.lua (GetNumSpecGroups and active tab selection).
Use C_SpecializationInfo.GetActiveSpecGroup() for the player. Validate the
public group index before selecting either setup. A count above one, or a
confirmed second group, establishes unlock. Recheck on login, world entry,
talent or spell changes and combat exit. The event payload alone cannot
select a setup. Keep the expected group across spellbook events and retry
briefly when talent data lags behind at login or during a switch.
Native timing and combat behavior still need live testing.

## Heals login timing - 2026-12-24

The central live Forever 1.60.1.71619 / 16001 review covers IsLoggedIn
in PlayerScriptDocumentation and PLAYER_LOGIN in SystemDocumentation.
Blizzard_AuraContainerUtil.ApplyAccessRestrictions queues a callback
per button for PLAYER_ENTERING_WORLD before login. Once logged in, it
applies restrictions directly. Start Heals on PLAYER_LOGIN or immediately
when loaded after login. Keep protected construction out of combat.
Offline tests cover ordering. Native crash behavior remains unverified.

## Single selected target - 2026-12-18

This supersedes earlier target-of-target references and recipient counts.
The six fixed healing recipients are player, party1 through party4 and
target. All group modes use the same target bar. No second target row,
UNIT_TARGET subscription or alias polling remains. The drag handle offset
reserves one target row and the existing gap above the player. No new API
calls or saved settings. The owner deferred current export verification
until before CurseForge deployment. Live acceptance is pending.

## Priest shield countdown - 2026-12-13

Forever 71346 uses C_Secrets.GetSpellAuraSecrecy(6788) and
Enum.SecrecyLevel.NeverSecret to decide whether a native friendly harmful
aura group can include the exact Weakened Soul spell ID. See the exported
SecretPredicateAPIDocumentation, SecretWrapperConstantsDocumentation,
Blizzard_CustomAuraContainer and Blizzard_AuraContainerUtil.

Keep HARMFUL|PLAYER, the four dispel exclusions and a native maxDuration
of 15 seconds. The [Forever spell record](https://www.wowhead.com/forever/spell=6788/weakened-soul)
gives the window. The native filter checks total duration and rejects
zero-duration effects. When identity matching is unavailable, another
short untyped effect can qualify. The bar still uses the actual opaque
aura duration. There are no added aura scans or Lua timers.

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

## Healer party threat prototype — 2026-12-05; API review deferred

Owner explicitly authorized implementing and installing DEV before refreshing
and reviewing the current client export. The central live freshness check fails
because the installed build differs; no authority baseline is advanced.

Historical Forever16001 CompactUnitFrame uses UnitThreatSituation(displayedUnit)
for party/raid members, with no selected-enemy argument. The retained declaration
marks the result potentially restricted. This prototype passes it directly to
precreated StatusBar:SetValue sinks; Lua never calculates, compares, formats,
caches or reads back restricted results. A dark rail and amber 0–1 layer are
overlaid by a red 1–2 layer: native clamping displays state 1 amber and 2/3 red.
These are discrete indicators, never percentages or a damage prediction. Public
nil/invalid state, missing APIs and failed queries/sinks clear the presentation.

UNIT_THREAT_SITUATION_UPDATE and UNIT_THREAT_LIST_UPDATE reread only the five
fixed party tokens; event unit values are not inspected. General party refresh
handles roster/death/connection changes; world exit and preview clear/suspend
live queries. No polling, protected layout writes, new settings or click actions.
Artwork stays in the existing left gutter and outside health-range fading.

Regression coverage checks states, secret sink passthrough, failure cleanup,
combat geometry/recipient stability, world lifecycle, preview and absent API.
Full offline source/generated checks do not establish native range clamping,
current API availability, live visuals or taint safety. Refresh the actual client
export and test party aggro gain/loss after installation.

## Range callback lifecycle sweep - 2026-11-27

Central live Forever 71139/16001 authority reverified with 283 references. The
existing optional-aura failure regression exposed a range driver left running
when world-exit or preview presentation throws before driver teardown. Check
suspended/unlocked again inside OnUpdate before elapsed work or live range reads.
Normal world entry and preview exit restore polling; the original display error
remains observable. No new API, frame mutation or saved-data contract. This
contains stale work after a presentation failure; it does not prove the cause
of the reported native addon-action-blocked warning.

## Nameplate context access - 2026-11-27

Reviewed matching Forever 71139 SimpleFrameScriptObject CanBeAccessedInContext.
A non-forbidden nameplate can still deny object access in the current context.
Threat discovery checks the optional native method before GetUnit and skips
denied, failed or unreadable results. Clients without the method retain the
existing IsForbidden guard. Protected failures are prevented before the read;
pcall alone cannot prevent the client from reporting a blocked action. Central
live API evidence adds this reference for Heals and Essentials; no new runtime
version gate, saved-data field or protected mutation is introduced. Native
acceptance of the reported dungeon scenario remains pending.

## Combat target event bursts - 2026-11-27

Current central Forever 71139/16001 authority verifies 281 references. Existing
CustomAuraContainer UpdateAllAuras performs a full reconciliation; native aura
events retain their own updates. Ordinary target health/power/cast paints no
longer invoke the alias aura rebuild. Relevant UNIT_AURA notifications share
the existing coalesced callback; UNIT_TARGET and the 0.2-second alias poll retain
prompt reconciliation. No new API, protected mutation or saved-data contract.
A 200-event offline reproduction previously forced 200 full rebuilds per aura
lane before the next frame; it now forces none while keeping health immediate.
This reduces redundant combat work, but does not establish the cause of the
owner-reported addon-action-blocked warning. Native taint acceptance is separate.

## Buff range fallback - 2026-11-27

Matching central live Forever71139/16001 authority verifies281 references.
SpellDocumentation allows IsSpellInRange to return nil for an invalid check.
Reuse the existing guarded UnitDistanceSquared checkedDistance and public
GetSpellInfo minRange/maxRange fallback for living buff recipients. Native bool
results win; secret/unreadable data stays unknown. No fixed-yard guess for buffs,
no protected combat mutation and no change to direct-only resurrection cues.

## Remove right-side Other slot - 2026-11-27

Owner removes Other after adopting the in-health progress display. Native
Forever fixed containers now create only Magic/Disease/Poison/Curse aura slots;
the fixed Freedom button remains in position5. Container width reserves5 icons
and4 gaps instead of6 icons and5 gaps. No catch-all aura slot remains in this
path. Existing category filters, native timers/tooltips, secure actions and
lifecycle gates are unchanged, as are the yellow own-debuff strip and HoTs.
Legacy/Era fallback remains unchanged. Matching71139/16001 verifies281 references;
no API change. Source/generated checks assert no Other slot and unchanged actions.

## Opposite debuff progress direction - 2026-11-27

Current71139/16001 authority reverified,281 references. Reviewed existing
SimpleStatusBar SetReverseFill(bool) and CustomAuraButton ApplyDurationBar.
Set a static true reverse-fill on own-debuff lanes, false on HoTs, before
SetDurationBar registration. Keep RemainingTime and the opaque native duration;
no elapsed-time conversion, secret reads or combat mutations. Debuff remaining
fill is right-anchored and its left edge retreats right; HoTs stay left-anchored.
No new API reference. Existing lane tests cover source/generated class isolation.

## Full-thickness progress lanes - 2026-11-27

Owner reports the priest own-debuff display works and requests larger health
sections instead of thinner simultaneous lanes. Keep every native duration bar
at1.5 logical units with0.5-unit gaps. Health20 leaves6 units below centered
8-unit artwork; three lanes consume5.5 units. At normal2x scale these are3px
lines with1px gaps inside40px health. Power5, width112, fonts and icon sizes
remain unchanged. Shared geometry updates live/preview, target/targettarget,
incoming/absorb overlays, row gaps, class rails and handle/clamping bounds.
Matching71139/16001 authority reverified; no API/filter/timer contract change.
Owner feedback establishes observed operation, not exact Weakened Soul identity
or comprehensive combat acceptance. Resized native appearance awaits reload.

## Priest own-debuff progress-strip experiment - 2026-11-27

Reverified live Forever71139/16001 with281 references. The existing custom aura
duration sink supports a HARMFUL|PLAYER group with excludeDispelTypes for Magic,
Disease, Poison and Curse. Native filtering owns caster selection and forwards
opaque duration objects to the same SetDurationBar sink as Renew and druid HoTs.
No includeSpellIDs, property-based identity guesses or estimated durations.

The second priest lane displays one native-selected own untyped debuff, which
can be Weakened Soul. It does not uniquely identify6788, show other priests'
applications or promise shield readiness. Exact spell-ID filtering rejects
secret harmful auras on friendly units, even when their caster is the player.
Source tests cover both lanes on seven fixed recipients and all lifecycle gates;
exported-function tests cover category filtering, PLAYER forwarding and opaque
timer/visibility sinks. Owner explicitly requested installing this experiment
for live combat testing; offline checks cannot establish that acceptance.

## Party indicator layout and Freedom - 2026-11-27

Verified central live Forever 1.60.1.71139 /16001 authority (281 references).
The child historical beta check still rejects its70450 baseline; current live
authority is the documented central check, not a beta substitute.

Reviewed current CustomAuraContainer ValidateCandidateFilters and AuraContainerUtil
DoesAuraPassCandidateFilters/CanApplyIdentityCandidateFilters: no root/snare
mechanic filter exists, and identity matching of harmful friendly auras is
restricted. Do not infer Movement from spell-ID lists or read secret aura data.
Owner selected a fixed learned1044 Blessing of Freedom button instead. Existing
Spell/SpellBook contracts validate player knowledge and friendly active actions;
SecureTemplates uses exact spell ID and immutable unit on left release, with
modifier actions empty. Fixed friendly/living gate retains bindings through
preview/loading/combat transitions and clears them after failed initialization.
Native spell tooltip has no aura-driven highlight or cooldown/range guarantee.

Six right positions contain five unchanged native aura slots and the ordinary
secure Freedom sibling in position5; Other moves to6. Food/drink moves left on
player/party rows only, shifting all static/dynamic buffs, Rebirth and overflow
one position left. Target retains its existing buff geometry. Era and legacy
capability fallback retain their old layouts. No new API files or saved fields.

## Reviewed client build - 2026-11-25

Fresh Forever71139 export verifies all260 prior central references unchanged
from71037. Recognize this reviewed build while retaining prior reviews, future
warnings and capability guards. No gameplay contract changed; native acceptance
is separate. Central evidence is in ApogeeForever/distribution/forever/api-evidence.json.

## Forever Penance healing bindings - 2026-11-22

Owner screenshot shows Penance's ally-healing tooltip and editor rejection.
B.Resolve rejected harmful=true or helpful=false unconditionally. A failing
regression reproduces this path for the four castable Penance wrappers.

Fresh central live Forever1.60.1.71037/interface16001 export verifies260 references.
SpellDocumentation defines helpful/harmful flags independently; a server-scripted
hybrid can expose harmful flags despite its friendly action. SpellBookDocumentation
supplies player-bank IsSpellInSpellBook(id,bank,false), IsSpellKnown(id,bank), and
cursor-slot GetSpellBookItemInfo. Existing secure dispatch retains exactly one
[@fixedunit,exists,help] action using public localized name and assigned rank.

Candidate identities from Wowhead's Forever data, reviewed2026-11-22:
- [Rank1 wrapper402174](https://www.wowhead.com/forever/spell=402174/penance)
- [Rank2 wrapper1240720](https://www.wowhead.com/forever/spell=1240720/penance)
- [Rank3 wrapper1240721](https://www.wowhead.com/forever/spell=1240721/penance)
- [Rank4 wrapper1316995](https://www.wowhead.com/forever/spell=1316995/penance)

Each describes enemy damage and ally healing, with a harmful-effect flag. These
records identify candidates only; matching local exports remain API authority and
runtime learned-player-book checks remain mandatory. No Wrath47540, localized-name
matching or triggered bolt/channel IDs qualify. Exact wrappers may have either
public boolean helpful/harmful value. Unknown/restricted/throwing reads remain
retryable; missing capabilities remain definitive. Readable spell metadata and
non-passive status are required. All other spells retain helpful=true/harmful=false.
No defaults, cleansing catalog, targeting, dispatch or saved-data schema changes.

Source/generated tests cover editor drops/slot cursors, four ranks across15 slots
and7 recipients, exact rank/localized text, no hostile fallback, rejected unrelated
IDs, failed-drop preservation, restricted data, recovery, combat and reload.
Native channel timing/taint acceptance still requires the owner's physical click
test after reload and assignment. No new API or export dependency was introduced.

## Reviewed client build - 2026-11-20

Fresh Forever71037 export verifies all258 central references unchanged from70959.
Recognize this reviewed build while retaining prior reviews, future warnings and
capability guards. No API/gameplay contract changed; native acceptance is separate.
Central current evidence is in ApogeeForever/distribution/forever/api-evidence.json.

## Healing click recovery - 2026-11-19

Follow-up lifecycle review reproduces four additional failure paths. Routine combat
exit now reconciles only pending/retrying bindings; it cannot unnecessarily clear
healthy actions during an unrelated metadata outage. Actual spell changes queued
in combat still apply on exit. Both loading suspension flags are set before aura
presentation, and world entry restores pending bindings before that presentation.
Range polling is configured before its first paint, so a display error cannot
permanently remove later updates. The tests inject presentation failures and keep
errors observable; no error suppression or new client API is introduced.

A shared binding rebuild could clear every click when public spell metadata or
rank text was unavailable, then remain empty after the data recovered until an
unrelated event or reload. Regression reproduces all15 slots across7 recipients.
The matching Forever70959/16001 SpellDocumentation permits missing metadata and
defines SPELL_DATA_LOAD_RESULT(spellID, success). SecureTemplates honors explicit
useOnKeyDown=false; the release-click policy and native dispatch stay unchanged.

Resolution now separates definitive rejection (unlearned, harmful, passive, invalid
assignment or unsafe macro text) from temporarily unreadable/missing information.
One coalesced timer backs off from0.25 to5 seconds while temporary failures remain.
It pauses in combat/loading, resumes through existing lifecycle events, stops on
recovery/removal/failed startup, and never performs casting or data-load requests.
Successful public spell-data events can reconcile pending bindings immediately.
Definitively unavailable client capabilities do not cause background polling.

Learned knowledge is checked before optional metadata, so unlearned default ranks
do not create retries. Unknown automatic heals remain inactive instead of silently
becoming target clicks. Ordinary binding and exact priest-dispel exception rules
are unchanged. Secure attributes are compared only outside combat; unavailable
reads force safe writes rather than skipping stale attribute clearing. Recovery
is armed before cosmetic refreshes, so presentation errors cannot strand it.

Tests cover restricted/throwing reads, prolonged failures, all modifiers/recipients,
bandages, defaults, combat/zoning, stale callbacks, missing APIs and startup failure.
The reports provide no native failure trace, so this confirms a reproducible defect
and prevention measures, not that every reported freeze has the same cause. Native
physical-click/taint acceptance still requires player testing after installation.

## Reviewed client build - 2026-11-17

Fresh Forever70959 export verifies all248 prior references;247 are unchanged.
The only prior-file change formats the native AddOnList character label through
NameUtil; GUID and enable-selection behavior are unchanged. Recognize70959 while
retaining previous reviews, future warnings and capability checks. Native
acceptance remains separate. Central evidence also records marker references.

## Reviewed client build - 2026-11-15

Central live Forever70938 verification passes all248 fresh references.247 are
unchanged; PartyInfo adds an unused PARTY_INVITE_REQUEST isCrossShard field.
Recognize70938 without a stale warning, retaining prior builds, capability
checks and future-build warnings. No other gameplay change or native acceptance.

## Final-minute buff reminders (November 8, 2026)

Own-buff expiry reminders now use one shared60-second window instead of120.
Exactly60 seconds remains covered; below60 the reminder appears with a rounded-up
seconds-only countdown. Font10 centered white outlined text matches the debuff
style. Manual recipient expansion retains spell choices but leaves timers blank
at60 seconds or more. Missing buffs remain actionable without a timer. Other
casters, unknown timing, permanent buffs, combat and recipient rules are unchanged.
This is public out-of-combat timing; no new API or secret-value arithmetic.

## Shield overlay review (November 8, 2026)

Fresh Forever70862 authority exposes the prediction calculator in Environment All.
GetTotalDamageAbsorbs supplies total remaining shields from every caster, independent
of incoming heals and heal-absorb debuffs. MissingHealthWithoutIncomingHeals and the
second GetDamageAbsorbs return choose overflow placement through the public frame
SetAlphaFromBoolean sink (AllowedWhenTainted, secret Alpha aspect). Two fixed bars
share the health maximum; the forward one anchors to the native health fill edge,
and the reverse one to the health frame right edge. Only one is visible. When the
whole shield exceeds missing health it shifts inward; no secret arithmetic,
comparison, boolean branch, dimension read, dynamic anchor or frame relocation is
performed. Native status bars cap shields larger than maximum health at full width.

Shield artwork uses Blizzard's tiled Interface/RaidFrame/Shield-Overlay texture,
as referenced in Shared/StatusBarOverlaySegment.xml, over pale-blue translucent fill.
SimpleTextureBaseAPIDocumentation supplies its tiling setters. Artwork is above
incoming healing but below names and white HoT strips, with mouse input disabled.
Incoming healing has independent failure handling. UNIT_ABSORB_AMOUNT_CHANGED is
coalesced with health/max-health events; death, offline, absent units, failed samples,
hostile targets and zoning clear shields. Friendly target aliases are rechecked.
No new protected action, setting, runtime path or saved-data key is introduced.

Tests cover live-state transitions, fixed geometry, secret sinks, optional API
absence and generated families. Public export contracts are checked separately;
mock geometry and source contracts do not prove C++ clipping or native combat taint.
Owner in-game rendering and interaction acceptance remains pending.

## Fresh timer and cleanse review (November 8, 2026)

After the owner confirmed the timer renders, they requested larger digits without
the seconds suffix and no timer for effects above60 seconds remaining. The label
now uses10-unit centered Number12Font with a white outline/shadow. A cached native
C_StringUtil.CreateNumericRuleFormatter supplies two public configuration rules:
threshold0 uses step1, Up rounding, minimum1 and %.0f; threshold60 uses an empty
format. The native duration binding samples remaining duration and applies these
rules, including transitions into/out of the final minute; addon Lua neither
reads duration nor formats secret values. At exactly60 the label is blank; just
below60 it displays60, then descends to1. The icon always remains visible.

Fresh70862 StringUtilDocumentation, NumericRuleFormatterAPIDocumentation and
NumericRuleFormatterSharedDocumentation (already in central authority) expose
the factory and SetBreakpoints in Environment All. Zero numeric specifiers are
permitted for the blank rule. Native SetDurationText accepts textFormatter and
assigns it after its default formatter. Fixtures model documented public rule
semantics at/below/above60, fractional rounding and refresh into a long duration;
exported native Lua verifies custom formatter handoff. C++ formatted output and
new typography still require owner native acceptance. Existing private-mixin
namespace regression and public object capability checks remain in force.

Live screenshot follow-up: a red legacy debuff icon remained without a timer.
The fixed renderer incorrectly required CustomAuraContainerSharedMixin,
CustomAuraButtonSharedMixin and AuraButtonSharedMixin as addon globals. The
exported Blizzard_AuraContainer.toc uses UseSecureEnvironment:1 for these Lua
definitions; XML alone loads globally and exposes inbound object methods through
public partitions. Shared sort enums are explicitly copied to _G, but the mixins
are not. This made the renderer silently fall back before creating its timer.
The fixture had incorrectly exposed those private mixins, masking the failure.

The corrected fixture reproduces the failure with private globals absent; the
fix checks AddAuraSlot/SetAuraSlotCandidateFilters/SetUnit/SetEnabled on actual
container objects. Missing public methods hide the unused gate and retain the
capability fallback. Native-source tests now verify TOC environments, explicit
enum exports and XML public inbound partitions. Prior successful byte/mock
checks did not establish live rendering; this correction still requires reload
and native timer/hover/click acceptance from the owner.

The owner exported current Forever1.60.1.70862. All244 previously tracked
references are fresh and byte-identical to70790; central authority adds the
reviewed aura-slot implementation, duration-options documentation and priority
table implementation for247 references. Active wowf metadata, executable version
and export freshness agree. Native duration text, permanent/replacement handling,
fixed slots, mouse motion, tooltip and secure release contracts remain compatible.
Source and generated timer/cleanse regressions use this fresh export. No timer
adaptation was needed; recognize70862 for Heals startup warnings while preserving
capability checks and future-build warnings. This supersedes the API deferral for
the new DEV candidate; native in-game timing/taint acceptance remains separate.

## Reviewed live build warning (November 6, 2026)

Central distribution verified the matching Forever1.60.1.70790 executable/export
and all244 references. Recognize70790 alongside the retained historical70450
review for startup warnings; newer unreviewed builds still warn and use capability
checks. No gameplay API or runtime admission changes. Central generated-family
checks compare startup silence with the current live lock, including future-build
warnings and missing-method rejection. This does not claim native acceptance.

## Current runtime policy — 2026-10-31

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

## Classic bandage classification correction (October 25, 2026)

Owner native evidence: Linen default showed a question mark and "Choose a
bandage from your bags"; bag drops produced the same rejection. The strict
subclass-7 test excluded traditional bandages reported as generic consumables.
ResolveItem now additionally recognizes ten standard bandage IDs only when
the guarded returned ID matches, class is Consumable and subclass is 0. It still
accepts dedicated Bandage-category items, including client-specific additions.
No localized-name matching, broad consumable acceptance or new API is used.
Fresh Era ItemDocumentation verifies GetItemInfoInstant's return order; the
existing matching authority check verifies that reference. Item classification
data is separate from enum availability. Previous mocks incorrectly modeled
all standard bandages as subclass 7. Updated generated Era/future Forever tests
exercise both classifications, real cursor/drop handlers, wrong IDs/classes,
unrelated consumables, metadata recovery and existing combat deferral. Native
use/retest remains user-owned; installed Forever beta remains unchanged.

## Linen Bandage default (October 25, 2026)

The existing opt-in now supplies item 1251 on empty plain Left for Warrior,
Rogue, Hunter, Mage and Warlock. The shared private default resolver returns a
spell ID or the existing item descriptor. Saved assignments win; defaults never
write the binding table. Item metadata uses the existing guarded ResolveItem
path and fixed-unit secure item action. Missing/restricted metadata leaves the
action inactive until the existing item-info event refreshes it outside combat.
Inventory and First Aid readiness remain native use requirements, not gates on
the default's identity. No new API, item scan or protected action is introduced.
Generated Era and future Forever coverage includes all five classes, overrides,
reload, replenishment-independent selection, metadata recovery and combat deferral.

## Left-only healing defaults (October 25, 2026)

The shared opt-in default-spells policy now fills empty plain Left for Priest,
Paladin, Druid and Shaman using their starting heal's highest learned listed
rank. No right-click or modifier defaults. Bindings.Effective still checks saved
assignments first, including unavailable spells; removing an assignment restores
the class fallback. Manually assigned shields/bandages are preserved. Existing
Resolve guards, exact ranks, fixed recipients and combat deferral remain intact.
Era authority verifies the same spell/secure APIs; no new API is introduced.
Generated Era and future Forever tests cover class defaults and saved overrides.
Fresh Forever authority and native acceptance remain separate prerequisites.

## Target actions beside name (October 20)

Three eight-unit icons sit in ten-unit-wide hit areas at the right of target
health, on its existing text layer above incoming-heal fills. The final artwork
ends two units inside the bar, matching party role indicators. A fixed 32-unit
name/status reservation avoids overlap and combat relayout. Existing native
visibility, shared range checks, tooltips and click guards remain unchanged.

## Player-only druid mana (October 20, 2026)

Owner live checks: other bear druid reports public DRUID/rage; mana quantities
are restricted, and native text displays 0 / 350 despite full mana on the
druid client. This observation does not establish a universal client contract.
Owner therefore requests split display only for the literal player row when
the player is a druid using rage/energy. All party/target/targettarget rows
use the normal active-resource bar, even when targeting the player. No cached
mana estimates, remote mana queries or sharing protocol are introduced.
Existing native display contracts and fixed geometry remain unchanged.

## Simple health-bar range (October 20, 2026)

The applied, unmodified left-click spell alone controls health-bar fading.
Confirmed out of range fades health artwork and its text/incoming-heal children
to 45%; in-range or unknown stays fully opaque. Buff buttons are sibling frames
and retain their own exact-spell range checks without inheriting this fade.
An empty left slot or bandage uses guarded 40-yard proximity (inclusive), keeping
non-caster group distance useful. A spell's unknown range never falls back to
proximity. Right-click and modifier bindings do not alter this cue. The Near/Far
and per-click labels are removed. Power and support icons retain normal opacity.
No casting or recipient changes. Native appearance/combat acceptance pending.

## Superseded per-click labels (October 20, 2026)

## Shared target action availability (October 20, 70450)

Matching export rechecked. Existing CheckInteractDistance indices 4 (Follow)
and 1 (Inspect), CanInspect and capability/recipient guards must all succeed
before showing ordinary strip content. Restricted/unknown reads hide it.
Existing 0.2-second range polling updates the group without triggering actions;
retain polling when only interaction range is available. Native combat hiding
and click-time rechecks remain. Native range cannot guarantee server success.

## Spell-aware range and separate proximity (October 20, 2026)

Party and target rows remain fully opaque so healing range cannot dim buff icons.
The power strip shows Near (within 40 yards), Far (beyond 40 yards), or ? yd
when public distance is unavailable. This general proximity cue works without
spell assignments, including warriors with bandages; it does not predict a cast.
L/R/M/4/5 indicators show each applied click assignment's exact native spell range:
green is in range, red is out, gray is unknown (including bandages). Holding
Shift or Ctrl selects that binding layer; unsupported modifier combinations show
no spell indicators. Buff choices share the exact-spell guarded range check.
Unknown/restricted spell results never inherit the proximity result. No range
result guarantees line of sight, resources, cooldown or successful casting.
Native appearance and combat acceptance remain pending after offline checks.

## Icon-only target actions (October 20)

Visual-only revision: a centered 56-by-16 strip, three 16-unit hit areas with
four-unit gaps and centered 10-unit icons. No labels or persistent background.
Existing native APIs, tooltip labels, guards and combat visibility retained.

## Strict buff recipients (October 20, 2026)

Reverified matching Forever 70450 / 16001 export. Both buff action builders
(generic reminders and shared blessing/catalog/expanded choices) now use the
accepted healing program for non-player rows: one explicit fixed-recipient
`/cast [@unit,exists,help] Name(Rank)` followed by `/stopspelltarget`. No empty
conditional, alternate target, CVar edit or selected-target fallback is added.
Player-row buffs, auras and aspects retain native fixed-player spell actions.
Tooltip/rank identity, range filtering, coverage and foreign-buff protection stay.

Public spell name/rank text is resolved outside combat. Missing/restricted or
unsafe text hides/disables the action and retries on the next refresh. Cached
actions include a revision invalidated by SPELL_TEXT_UPDATE, SPELLS_CHANGED and
world entry; combat defers protected writes. Removed/replaced choices clear old
macro text. Unchanged valid reminders do not re-register secure visibility.

Source regressions cover both builders, all party tokens and target, ranks,
clearing/replacement, text recovery, modifier isolation, self-only actions and
combat deferral. Matching SecureTemplates macro dispatch is exercised; the native
macro parser and server range/LOS are not emulated. Healing acceptance remains
valid for its unchanged code; this buff extension needs separate owner acceptance.

## Target druid power follow-up (October 20, 2026)

Extend the same fixed split bars and existing explicit power-type reads to
target and targettarget. Target casting temporarily fades all power artwork;
stop/interruption restores the appropriate full or split strip. Missing targets
clear both halves, and class/resource changes reset reused target rows.
Source regressions cover all seven units, restricted mana sinks, target casting
and combat geometry. Owner confirms the installed player split works; party
and target native acceptance remain pending. No new API contracts.

## Druid split power (October 20, 2026)

Verified Forever 1.60.1.70450 / 16001 with the strict export checker.
UnitDocumentation UnitPower and UnitPowerMax accept an explicit powerType;
mana uses 0, rage 1 and energy 3. Public UnitClass class token and UnitPowerType
select the split only for druid player/party rows using rage or energy.
Restricted current/max amounts go directly to native StatusBar sinks.
Two equal half-height bars are created once alongside the ordinary full bar;
only alpha and native values change during combat. Existing UNIT_POWER_UPDATE,
UNIT_MAXPOWER and UNIT_DISPLAYPOWER refresh both resources. Missing/dead/offline
rows clear both halves; unknown class/power type restores ordinary power.
API errors clear the affected fill without substituting another resource.
No protected geometry/action changes, settings, saved state or target cast changes.
Full source regressions pass; grouped mana availability, appearance and native
combat/taint acceptance require owner in-game testing.

## Target action strip (October 20, 70450; supersedes party layouts below)

Reverified matching Forever export. Existing checked UnitDocumentation defines
UnitIsPlayer, UnitCanAssist and UnitIsUnit; guarded public results alone admit
another friendly player. Fixed target token is resolved at click time. A single
native state driver hides the strip in combat or without a friendly target;
ordinary inner content handles player/self/loading/unlock eligibility out of combat.
The 16-unit strip starts two units below the target row in the existing 19.5-unit
gap above the player. Three equal-width buttons use 10-unit icons and short labels.
Buff painters no longer affect action geometry. No extra polling or saved state.
PLAYER_TARGET_CHANGED cancels pending talents and immediately refreshes visibility.
Existing matching GUID/range rechecks and expiry remain. Actual spacing, readability,
combat transitions and native inspection remain subject to in-game acceptance.

## Left-side party actions (October 20, 70450)

Follow, Inspect and Inspect Talents retain their order from left to right.
The group sits six UI units left of the bar or the outermost buff slot.
Buff painters supply public layout counts for missing reminders, overflow,
blessings, upkeep and aura choices. The maximum occupied endpoint determines
the group offset; no aura visibility or restricted values are inspected.
SetPoint/ClearAllPoints are guarded outside combat and skipped when unchanged.
Native visibility hides the controls in combat, with position refreshed by
ordinary buff painting afterward. No new polling or changed spell hit regions.
Right-side cleanse/drink/debuff geometry returns to its pre-action positions.

## Party talent inspection (October 20, 70450)

Matching Camelot UnitPopupMenus explicitly includes Inspect Talents.
UnitPopupSharedButtonMixins requests NotifyInspect(unit), waits for matching
INSPECT_READY GUID, then calls PlayerSpellsUtil.OpenToClassTalentsTab(unit).
The family FrameXMLUtil TOC loads this utility; Camelot ClassTalentsFrame
refreshes its inspect configuration on INSPECT_READY. Generated
PlayerScript/PaperDollInfo document request and event contracts.

The third fixed-party button follows this flow with public GUID/range guards,
single pending request, five-second expiry, and cancellation on combat, roster
change, zoning or gear inspection. Rechecks current GUID and range before opening.
No talent-data parsing or storage. Native UI owns point/tree presentation.
Uses the native UI-HUD-MicroMenu-SpecTalents-Up atlas from ClickBindingUI,
with the same muted artwork and native combat hiding as existing actions.
Server availability, point display and actual window loading need in-game testing.

## Party Follow and Inspect (October 20, 70450)

Matching generated PlayerScriptDocumentation defines FollowUnit, CanInspect and
CheckInteractDistance. Native UnitPopupSharedButtonMixins uses FollowUnit on a
user click, interaction distance 4 for Follow and InspectUnit/CanInspect for
inspection. InspectUnit's Mainline bootstrap loads Blizzard_InspectUI; its TOC
selects Camelot's inspection implementation. Buttons call native functions with
fixed party1-4 tokens only from left release, outside combat, with public
existence/connection/death and range checks (4 follow, 1 inspect). No target
switch, cached recipient name, automatic action, retry or delayed follow.

Ordinary child buttons now sit left of the buff choices, as documented above.
Reviewed SecureStateDriver handles the fixed
`[combat] hide; show` visibility expression natively, hiding the buttons and
their hit regions without addon layout mutations in combat. Artwork is 10x10,
desaturated, 45% opaque (80% on hover), with no added button background;
click-time guards also cover loading, frame unlock and restricted reads.
Native PetActionBar supplies Ability_Tracking for follow; WhoList uses
common-icon-search for inspection. Existing roles, crown and spell art remain.
All new authority files join freshness checking. Native range, hardware input,
appearance and taint acceptance require owner testing.

## Smart buffs preferences (October 20)

Reverified matching Forever 1.60.1.70450 / 16001 export before this change.
Uses existing reviewed spell resolution, public class/assigned-role reads, aura
coverage, fixed-recipient secure actions and native frame/button/font APIs.
One family preference controls Smart, Manual or Off across automatic and expanded
choices. Preferences only change out of combat; combat closes the settings panel.
No new API, aura polling or casting path. Unknown recipient class/role does not
establish usefulness for Spirit, Intellect or Thorns. Existing unknown aura,
foreign-caster, timer, range and native aura/aspect safeguards still apply.
The settings list is built from learned catalog families plus compatible generic
entries, with version-3 storage preserving validated family modes. Ordinary and
Greater Paladin blessings share a preference, while prior seed values are kept
only for data compatibility. Native UI/secure-click acceptance remains separate.

## Indicator combat visibility (October 20, 70450)

Supersedes combat visibility below: the existing InCombatLockdown boolean gates
both leader and role reads/displays on every refresh. PLAYER_REGEN_DISABLED hides
both textures immediately; PLAYER_REGEN_ENABLED queues fresh current assignments.
Layout remains fixed. Preview already closes on combat entry. Matching 70450
RestrictedActionsDocumentation verifies InCombatLockdown. No protected mutations.

## Assigned party role icons (October 20, 70450)

Matching Forever export verified. UnitDocumentation defines UnitGroupRolesAssigned
as a string result, secret when identity is restricted. Access.Read guards it;
only TANK, HEALER and DAMAGER map to icons. NONE, missing, errors and restricted
values clear the previous icon. UnitRoleDocumentation's ROLE_CHANGED_INFORM
and PartyInfoDocumentation's PLAYER_ROLES_ASSIGNED trigger the existing refresh;
event name payloads are ignored. Roster/world events clear stale recipients.
CommunitiesUtil.GetRoleSpecClassLine uses roleicon-tiny-tank, roleicon-tiny-healer
and roleicon-tiny-dps. SimpleTextureBase SetAtlas(atlas, false) preserves the
fixed 8-by-8 geometry. Only public constant atlas names reach that display API.
No class inference, saved preferences, protected layout changes or new polling.
Native readability and combat rendering require owner acceptance.

## Party leader indicator (October 20, 70450)

Verified matching Forever 1.60.1.70450 / 16001 export. UnitDocumentation
defines UnitIsGroupLeader(unit, optional partyCategory) returning a boolean,
secret when unit identity is restricted. Read through Access.Read; only public
true shows the crown. Public UnitExists for party1 and the recipient prevents
solo/missing-unit indicators. PartyInfoDocumentation exposes PARTY_LEADER_CHANGED;
that event and GROUP_ROSTER_UPDATE use the existing coalesced refresh.
The native UI-Group-LeaderIcon texture is referenced by exported Channels and
GroupFinder code. Configure a noninteractive texture and reserved text width at
creation; refresh only texture visibility, including combat. World suspension
clears it. No protected layout or attributes change. Native appearance and combat
acceptance remain separate from the passing mocks.
## Focus health diagnostic retired (October 20)

Combat testing observed only restricted reads (55 player, 61 party1; none
readable). Owner chose native Combat Audio Alerts. Removed the temporary panel,
sampling runtime and diagnostic tests. No native alert preferences are changed.
Historical research remains in workspace handoff memory and retained receipts.

## Strict healing recipients (2026-10-20)

Reviewed matching Forever 1.60.1.70450 / 16001 SecureTemplates.lua macro
dispatch, SlashCommands.lua CAST and STOPSPELLTARGET handlers, and
C_Spell.GetSpellSubtext/SPELL_TEXT_UPDATE. Healing Mouse spell assignments now
compile one `/cast [@unit,exists,help] Name(Rank)` followed by `/stopspelltarget`.
The unit is the immutable row token; there is no empty conditional, alternate
recipient, selected-target fallback or self-cast branch. The self row explicitly
uses player. Do not add nodead: friendly resurrection assignments must remain
possible. Native range and line of sight still decide success.

Localized names and rank subtext come from the learned spell ID outside combat.
Unavailable/restricted text disables the action; SPELL_TEXT_UPDATE retries with
the existing combat deferral. Macro control characters are rejected. Replacing
or clearing a spell clears its macro text; bandage actions remain unchanged.
The numeric spell attribute remains for identity/diagnostic compatibility but is
not dispatched by the macro action. No CVar, saved macro, target selection or
protected combat mutation is introduced.

Source tests verify exact programs, ranks, clearing, modifiers and deferral;
matching exported secure code verifies macro dispatch. These tests do not
implement the native macro parser or reproduce server range/line-of-sight failure.
Owner acceptance must verify both clicks with Auto Self Cast enabled, blocked and
out-of-range party recipients, and normal party/self healing.

## Own primary HoT duration strip (2026-11-07)

Owner requested only their own HoTs and explicitly deferred refreshing the export.
The installed Forever client is now 1.60.1.70862; the existing 70790 export predates
the executable. The following is an existing-source contract review, not a fresh
70862 authority check or native acceptance. Export metadata is not advanced.

Blizzard_CustomAuraContainer accepts includeSpellIDs for helpful auras on friendly
units. Blizzard_AuraContainerUtil rejects unfilterable identities; HELPFUL|PLAYER
is forwarded unchanged to native filtering. Classic Renew/Rejuvenation and Forever Riptide rank IDs
select the player's class family. CustomAuraButton SetDurationBar binds a child
StatusBar; native ApplyDurationBar passes its opaque duration to SetTimerDuration
with RemainingTime. The addon never reads aura records, native slot visibility,
timer state or restricted quantities, and does not calculate remaining time.

Seven precreated fixed-unit containers each have one mouse-disabled slot. A native
help/nodead visibility gate covers friendliness/death; each slot's native aura
visibility handles expiry/removal. White artwork overlays the bottom 1.5 logical
pixels of health to the right of the class rail. Power, cast strips and protected
healing actions retain their geometry. Target changes and roster changes explicitly
refresh native recipients; targettarget reuses its existing 0.2-second alias poll.
Preview, world suspension and startup failure disable containers; combat does not.
Missing actual native capabilities omit this optional display, including current
Era. Source and exported-function mocks do not establish engine permission, live
rank coverage, timer rendering or updated-client compatibility.

November 7 class expansion adds Shaman Riptide ranks 1/2/3 (408521,1239242,
1239243). Blizzard's [November 2 class notes](https://us.forums.blizzard.com/en/wow/t/2360696)
confirm Riptide is a HoT. Spell-data records identify the actual aura ranks:
[rank 1](https://wow-forever.gg/db/spells/408521-riptide/),
[rank 2](https://wow-forever.gg/db/spells/1239242-riptide/),
[rank 3](https://wow-forever.gg/db/spells/1239243-riptide/).
This is a spell-identity update, not an API/export review. Do not use Retail
Riptide IDs, the NPC spell 22419 or the rune wrapper 409954. Paladin Oath of Light
enhances subsequent heals and Light's Vigil triggers a subsequent Holy Shock;
neither is periodic healing. Regrowth/Wild Growth were initially excluded and
are added by the November 8 follow-up below. Pet channels,
totem pulses and passive self-heals remain outside the primary party-HoT scope.
The owner's white-bar confirmation applies to the earlier observed behavior;
new Shaman coverage still requires native testing. No timer/filter API changed.

### Separate Druid HoTs (2026-11-08)

Owner requested Regrowth and Wild Growth as separate white bars. Each of seven
fixed recipients now has three independently filtered native containers for
Druids (21 total), sharing one help/nodead visibility gate per recipient. Other
classes retain one container per recipient. The native methods are unchanged;
the same historical export/explicit deferral applies. No aura/timer reads or
dynamic protected layout were added. All lanes refresh on target/targettarget
changes and roster updates, and disable on preview, world exit or startup failure.

Rejuvenation, Regrowth, Wild Growth occupy fixed bottom-to-top lanes even when
an intervening aura is absent. Each Druid line is 0.5 logical units high with a
0.5-unit gap: a 2.5-unit stack inside the 14-unit health area, below centered
8-unit artwork and 6-unit names. At the normal 2x row scale this is three 1px
white lines separated by 1px gaps. Single-HoT classes retain their 1.5-unit line.
No frame/text/icon/power/cast geometry changes. Actual rasterization and visual
clarity at the owner's UI scale still require native testing.

[Regrowth spell-data ranks](https://wow-forever.gg/db/spells/8936-regrowth/):
8936,8938,8939,8940,8941,9750,9856,9857,9858. The countdown represents its HoT,
not its initial direct heal. [Wild Growth rank 1](https://wow-forever.gg/db/spells/408120-wild-growth/),
[rank 2](https://wow-forever.gg/db/spells/1238214-wild-growth/) and
[rank 3](https://wow-forever.gg/db/spells/1238215-wild-growth/) use
408120,1238214,1238215. Exclude NPC/other-client Regrowth copies, Wild Growth
rune wrapper409810 and Retail48438. Native aura presence on each recipient
determines Wild Growth coverage; never infer it from the cast target or party.
Source/generated tests cover ranks, fixed separated geometry, every recipient,
all-lane refresh/suspension, independent native duration refresh/removal and white
color. Mocks do not establish live Druid acceptance.

## Resurrection buttons (November 8, 2026)

Owner accepted DEV.4 resurrection and range behavior, then requested Druid Revive
and combat Rebirth. Revive candidates are 437138,1237948,1237949,1237950,1237951;
Rebirth candidates are 20484,20739,20742,20747,20748 (highest learned first).
Candidate IDs were cross-checked against the Forever client-data spellbook at
https://www.60.tools/spellbook/druid (70790); the current 70862 live spellbook must
still confirm each candidate. These are not later-client Revive50769 ranks.
No alternate-client API authority is used. Current central export check passed
for 70862 and all248 references before implementation.

Rebirth uses an independent SecureActionButtonTemplate on each party/target row,
in the second left-side position, directly parented to the row so dead targets
do not inherit the support frame's nodead gate. Localized explicit-rank macros
and fixed recipients reuse the existing validated resurrection action builder.
Before combat it configures a learned action even for absent/living recipients
and a dead player. Native visibility requires an existing friendly dead recipient
and hides for player death; unlike Revive it does not hide for combat. The native
cast remains responsible for valid players, offline recipients, cooldowns,
reagents, corpse reachability and line of sight. It never falls back to another
unit. The button overlays the old second buff slot during the brief interval
between death and the next ordinary buff refresh; no combat repositioning occurs.

Preview/world suspension preserves Rebirth's learned action with a native combat
gate so entering combat before the next refresh does not lose the binding.
Startup failure clears actions out of combat and suppresses artwork. Spell/text
updates defer protected changes until combat ends. The existing one-second
driver refreshes only Rebirth texture desaturation/color/alpha during combat,
using guarded SpellRange results; it never reads restricted death state to
choose a combat action. No extra timer, saved data, TOC entry or API dependency.
Tests cover all Revive/Rebirth ranks, existing regular classes, combat range,
unknown/error/secret results, death after combat entry, release-only clicks,
fixed party/target recipients, learned/text changes, preview-to-combat,
world-to-combat and failure cleanup. Matching exported SecureTemplates macro
dispatch and SecureStateDriver resolver run with simulated engine conditions;
real combat input, secure provenance and taint remain native acceptance checks.

The requested follow-up bug sweep reproduced excess combat range polling:
ordinary health-event refreshes were querying all five Rebirth recipients between
timer ticks. Combat refresh now updates activity only and preserves range color;
the existing one-second timer samples range. The regression fails before the fix
and verifies100 separate health-event flushes add zero Rebirth range reads, then
one timer tick samples exactly five fixed recipients. Combat-entry cleanup may
take an immediate initial sample; out-of-combat event refresh remains unchanged.

Owner confirmed DEV.3 icon visibility and click-to-resurrect work, then requested
grey range feedback and line of sight if supported. Reviewed70862 SpellDocumentation
IsSpellInRange provides nullable range only; no general line-of-sight query was
found in the matching generated API or action-bar/secure sources. Resurrection
artwork now uses the existing guarded SpellRange adapter: false desaturates/dims
to45%, true restores color, unavailable/restricted/error stays neutral. Existing
one-second buff refresh handles movement. SetDesaturated/SetVertexColor contracts
are already recorded in SimpleTextureBase/SimpleRegion authority. No secure
attributes, visibility or casting eligibility depend on range; native casts still
validate corpse reachability and line of sight. No failed-cast LoS guess is cached.

Owner's native priest diagnostic established the actual missing-icon cause:
Resurrection2006 is known=true, inSpellBook=true, helpful=false, harmful=false,
passive=false, with DEV loaded. The generic healing resolver rejected it.
Known resurrection class/rank candidates now use readable spell info, exact
player spellbook/known checks and non-harmful/non-passive predicates directly.
Only that allowlist omits the helpful classification; normal healing/buff
assignment rules are unchanged. The observed predicate fixture fails before
the correction and passes afterward for all three supported resurrection classes.
No new API dependency. Native icon/casting retest remains required.

Released-recipient follow-up: remove the unit/spell range visibility filter for
resurrection. Neither that result nor the ghost's location establishes corpse
reachability; native casting decides. The target's first reminder button now
parents directly to its row, bypassing the support frame's unconditional nodead
gate. Its own native driver retains dead/help for resurrection and help/nodead
for buffs. Other target support keeps its original parent and visibility.
Regression reproduced the hidden-parent defect before the correction and covers
false/unknown range, released-dead state and reuse of that slot for living buffs.
The actual failing client returns were not observed; native retest is required.

Central live authority verified Forever1.60.1.70862 and248 recorded references.
Reviewed matching UnitDocumentation predicates, Spell/SpellBook contracts,
SecureTemplates macro dispatch and RestrictedAddOnEnvironment/SecureStateDriver.
Existing public-value adapters guard life/connection/help/player/spellbook reads.
Candidate rank IDs are offered only when the live player spellbook confirms a
learned, active non-harmful spell. Localized name/rank text retains injection guards.
The existing buff button receives an explicit exists/help/dead recipient macro
followed by stopspelltarget. Native visibility additionally requires a dead
friendly recipient and hides for combat or player death. All protected changes
remain out of combat; the existing event/one-second refresh handles recovery.
No new API dependency, polling loop, saved state or layout surface is introduced.
The original tests cover three normal-resurrection classes; Druid coverage is
described above. Native casting, released ghosts, line of sight and taint need owner
acceptance; mocks do not establish server eligibility or successful resurrection.

## Priest Dispel Magic classification correction (November 19, 2026)

Owner's Forever70959 diagnostic reports IsSpellKnown(527)=true,
IsSpellKnown(988)=false and IsSpellHelpful=false for both IDs. The previous
cleansing-local exception still required helpful=true and therefore suppressed
the learned rank's action and Magic highlight filter. Remove only that predicate
for the two exact catalog Dispel Magic IDs. Retain player spellbook membership,
known state, readable spell metadata, non-passive state and public harmful
classification. Other cleansing spells and ordinary healing bindings retain
their helpful checks. No new API, aura inspection or protected combat mutation.

Reverified live70959/16001 export through the central253-reference authority;
Spell/SpellBook documentation covers the unchanged inputs. Native fixed
friendly/living row gating, exact-rank release dispatch and native Magic filters
are unchanged. Source and generated tests must include helpful=false, both ranks,
combat deferral, unlearned/invalid states and ordinary binding isolation. The
owner screenshot establishes the classification mismatch, not post-fix native
rendering or cast acceptance; those remain to be checked after approved DEV install.

## Exclusive class-strip input (October 12)

Reviewed matching 70338 SimpleFrame SetHitRectInsets and SimpleScriptRegion
SetPropagateMouseClicks; both are protected configuration APIs used only during
out-of-combat frame creation. Exclude the full class rail plus its half-unit seam
from every real unit row's secure hit rectangle. The buff overlay covers exactly
that width and the full row height, disables propagation, and registers AnyDown
and AnyUp. Only left release invokes the existing guarded toggle; other buttons
are absorbed without actions. No class/color condition or secure spell attributes.
All nine class fixtures verify the input configuration, including empty choices;
mouse-down/right/middle/extra-button regressions verify no toggle. These checks
do not emulate native hit testing; owner physical-click acceptance is pending.

## Buff recipient range (October 11)

Reviewed matching 70338 C_Spell.IsSpellInRange(spellIdentifier,targetUnit):
true means in range, false means outside, nil means invalid/unavailable. Use
the existing guarded Access.Read adapter and each offered spell's fixed unit.
SpellHasRange=false and player/self aliases bypass the range query. Only a
public false suppresses a choice; secret/nil/error results remain unknown.
Filter automatic and expanded blessings, catalog and watched buffs before
layout counts. The existing out-of-combat one-second refresh restores choices
after movement. No healing-spell distance proxy, new polling or combat writes.
Source and generated regressions cover classes, recipients and range recovery;
native movement acceptance remains pending.

## Buff name coverage correction (October 11)

The owner reports that the previous correction still suggests a protected buff.
Fixed a reproducible gap: blessing/catalog coverage accepted only seeded aura
IDs, and their choices omitted names from replacement matching. Use the existing
guarded C_Spell.GetSpellInfo contract to map localized ordinary and group variant
names to their known families. Unknown IDs may match those exact names; unknown,
restricted or ambiguous names establish no family. No English-name parsing or
rank-strength inference. Public names are cached, reset on spell/world changes;
missing names are retried. Existing source ownership and native stance rules stay.
Regression cases cover unlisted ordinary/group ranks across supported classes,
automatic/manual choices, recipient isolation and removal recovery. This fixes
the identified code gap; the reported native case still needs owner verification.

## Protect existing buffs from other casters (October 11)

Rank/spell identity cannot prove overwrite strength, including talent improvements
on the same ID. Reuse the reviewed guarded sourceUnit plus UnitIsUnit contract:
only a public player-owned application can trigger early refresh. Foreign or
unknown-source buffs remain coverage until removed and suppress matching ID/name,
blessing family or catalog variant choices during manual expansion. Different
blessing types remain selectable. Native aura/aspect stance choices retain their
own-state authority and ignore another caster's effect. Filtering precedes icon
offsets. No strength values are guessed and no combat queries/actions are added.
This deliberately also preserves another caster's equal/weaker buff rather than
claiming its overwrite safety. Native acceptance of the correction is pending.

## Early buff reminders and icon timers (October 11)

The class-strip input button is parented to the complete row, with explicit
2-by-clusterHeight bounds above its artwork. Its previous health-only name-layer
parent excluded the lower power section from the intended hit area. This uses
existing frame geometry and mouse APIs, configured only at creation. The strip
has no secure spell action; the click callback retains its combat guard. Source
geometry regressions cover every supported row; native mouse routing needs testing.

Rechecked matching 70338 BuffFrame.lua: expirationTime minus GetTime is remaining
time; duration/expiration zero denotes untimed coverage. The existing guarded
HELPFUL scan is unchanged. Duration and expiration must both be public finite
positive numbers before arithmetic. Unknown/secret/invalid timing retains coverage
and has no timer. Known remaining time below 60 seconds stops suppressing upkeep
choices. Equivalent higher ranks/group variants and any-caster coverage remain;
other long-lived copies still suppress early reminders. Timer identity is scoped
to matching spell/name or blessing/catalog variant, never an unrelated choice.
One shared one-second refresh handles threshold crossings without aura events;
it performs no aura work in combat, preview or world suspension. Timers use the
existing native FontString display with public rounded-up seconds-only strings and clear on Stop.
This supersedes the original absence-only policy below. No saved state or secure
action changes. Native readability, appearance and taint acceptance remain pending.

## Class-strip inline buff choices (October 11)

The strip toggles session-only expansion of the existing left-side buff buttons.
Expanded recipients bypass aura coverage suppression; complete guarded scans
still determine recipient eligibility. Existing secure fixed-unit buttons,
visibility drivers, layout, tooltips and modifier isolation are reused. No new
panel, casting path or saved state is introduced. Combat/world/recipient changes
clear expansion; unknown/restricted snapshots close it. Matching Forever export
checks pass. Native timing, taint and appearance still require owner acceptance.

## Friendly player target buffs (October 11)

The reviewed 70338 UnitDocumentation defines UnitIsPlayer(unit) and
UnitCanAssist(source, target) as boolean predicates. Both are read through the
existing protected public-value adapter; unknown/restricted/error results do not
establish eligibility. Target buff scanning requires a confirmed player that the
player can assist, then the existing alive/out-of-combat checks. All target buff
suggestion paths consume this shared snapshot, including blessings and catalog
upkeep. Friendly NPCs/pets are excluded. Self/party reminders and target identity,
health, debuffs and cleansing are unchanged. No protected combat mutations added.

# Forever API authority

## Settings typography (October 10)

Reviewed the matching shared FontStyles.xml: GameFontNormalLarge uses gold,
GameFontNormal/NormalSmall use native gold, HighlightSmall is white, and
DisableSmall uses disabled gray. Settings titles/labels now use native font
templates instead of HUD size overrides; help uses a readable 0.8 gray. Native
button normal/highlight font APIs keep selected settings tabs gold on hover.
The parent canvas shares the child background. Gameplay/HUD typography and
saved preferences are unchanged; final appearance requires user reload review.

## Shared settings parent (October 10)

Reviewed the fresh Forever 1.60.1.70338 Settings wrapper, SettingsInbound,
SettingsPanel, CategoryList and Category mixin. Canvas subcategories use the
native parent category object; GetCategory only searches numeric IDs, not names.
Each independent child keeps a schema-1 session-only ApogeeSettingsRegistry with
the parent and child categories. The central DEV transform maps that exact owned
global to ApogeeDevSettingsRegistry. No marker runtime or saved registry is added.
Only a loaded child's existing settings registration creates its page. Disabled
addons contribute no page after reload. Native category IDs and existing direct
settings entry points remain intact. A missing subcategory API retains the
standalone page; malformed shared registry data is not overwritten. Actual tree
expansion, navigation and reload behavior require in-game acceptance.

## Reviewed-build startup warning (2026-10-04)

The runtime warning baseline now matches the verified 1.60.1.70205 export.
The regression derives its reviewed build from docs/wow-api-export.json and
requires quiet startup for that build, a warning for an unreviewed build, and
unchanged required API checks. Future review metadata updates now expose a stale
runtime baseline in tests. No API or gameplay change; native reload is pending.

## Raid marking removed (2026-10-03)

Owner requested complete removal of the marking feature after rejecting the
extra-click workflow. The marking module, loader entry, startup/runtime hooks
and dedicated tests are removed. Existing raid-icon display remains independent.
No addon action assigns or clears raid markers.

## Historical forty-yard party fallback (superseded October 20, 2026)

Owner approved a 40-yard fallback when slot one lacks a usable range result.
Reviewed UnitDistanceSquared and native CompactUnitFrame_UpdateDistance in the
current export. Both distance and checkedDistance must be publicly readable;
checkedDistance must be true and distance finite/nonnegative. The squared
threshold is 1600, inclusive. A valid slot-one spell boolean takes precedence
unless SpellHasRange explicitly reports that the spell has no range.
Owner follow-up requests fading only: missing/error/restricted/unchecked fallback
data uses 0.65 alpha, and confirmed out-of-range uses 0.45. Range never hides
names/levels or shows status text. Player self is known nearby when no
spell result exists. Dead/offline/missing, preview and world-exit handling stay
separate. Range-only polling continues without a slot-one spell while the native
distance API exists; no secure attributes, actions or geometry change in combat.
Mock boundary/restriction checks do not establish native distance availability.

## Transparent non-mana rows (70205, 2026-10-03)

Non-mana and zero-capacity rows now use zero background alpha. Native left
complements use a colored texture anchored between the native status-bar fill
edge and the fixed center, replacing the opaque cover. Reviewed GetStatusBarTexture,
SetPoint and native CompactUnitFrame fill-edge anchoring in the current export.
All anchors are set at creation outside combat; restricted percentages still
go directly to SetValue without geometry/value readback. Mana blue remains
independent, including restricted maximum capacity through native 0..1 fills.
Mocks check transparency, native passthrough and transitions. Native endpoint
geometry and combat rendering require owner acceptance after reload.

## Owner acceptance of threat fixes (2026-10-03)

The owner tested the installed DEV threat mana and refresh fixes and reports
everything working. This accepts the behavior of source commit
0cf04f26c23a060ef961db0c044702e63570c49d, installed by the central
apogee-threat-refresh-20261003 transaction. Automated source, generated DEV and
distribution checks passed before installation. This does not establish exact
grouped threat-percentage semantics or separate PROD/CurseForge acceptance.

## Threat refresh sweep (70205, 2026-10-03)

Reviewed threat events, UNIT_MAXPOWER/UNIT_DISPLAYPOWER, native SetValue's
Immediate default, and AuraContainerSharedMixin SetUnit/SetEnabled. Containers
register their own aura events and already guard unchanged bindings internally;
the addon now skips those redundant calls too. New nameplate lifetimes explicitly
disable old bindings before reuse, including when the public token is unchanged.

Relevant unit-event bursts queue one next-frame refresh; unrelated units and
aura/name/raid-marker events no longer repaint the stack. Periodic fallback is
0.1 seconds with no catch-up loop. Stable rows consume one detailed-threat sample
for classification and painting; restricted values flow only through local
arguments to native sinks, never into model state. New slots may be resampled
after admission. Slot ordering work runs only when membership changes.

Native/public lane transitions still clear stale data, while steady paints write
final fills directly. Only public mode/color/binding state is cached. Empty rows
and unchanged aura bindings are not rebuilt on every pass. Regression tests
check event/read budgets, final-only fills, stale-data recovery and lifecycle;
they do not establish live FPS, latency or grouped threat percentage semantics.

## Restricted maximum mana background (70205, 2026-10-03)

UnitPowerType identifies the public resource type; UnitPowerMax explicitly has
SecretWhenUnitPowerMaxRestricted. The old readable-positive-maximum gate lost
the blue background when maximum mana was restricted. Keep public validation,
but pass restricted maximum mana directly to native 0..1 StatusBars. Native
clipping leaves zero capacity empty and fills positive integer capacity blue.
The two native threat masks have blue fills anchored to their native statusbar
textures; no fill size, value or visibility is read back. Geometry and ranges
are created outside combat. Reset all three fills for unavailable data, non-mana,
cleared rows and demo transitions. Matching export and mock regressions verify
contracts and passthrough, not native rendering; in-combat acceptance is pending.

## Live icon presentation (70205, 2026-10-02)

Reviewed CustomAuraButton SetIcon: native code assigns the matched aura texture.
Use SetApplicationCount for centered white stack text; its default hides one
application and shows counts above one. No aura texture/count is read back.
Native button visibility owns both the inset background and icon, so inactive
slots are fully invisible. Live layout now matches the approved demo.

## Native enemy debuff containers (70205, 2026-10-02)

Read installed Threat Plates AurasWidgetMidnight as an architectural reference
only; no third-party implementation copied. It selects native aura containers
on the secret-value API client and disables its older Lua scanner. Verified
Blizzard CustomAuraContainer includeSpellIDs is supported for harmful auras on
non-assistable units, HARMFUL|PLAYER filter use, native SetApplicationCount, and
SetUnit/SetEnabled lifecycle. Replace scanning with three precreated containers
per row, one native player-only harmful group per spell family (Classic ranks).
Native code owns selection, stack text and aura visibility; never inspect its
aura buttons after creation. No Lua aura enumeration or source comparisons.
Dim S/D/T is an unconfirmed slot, not a missing-debuff claim; native green label
confirms a displayed matching player aura. S with no number is native single-
application formatting; native counts show stacked applications. Containers
are disabled for empty rows and demo, rebound only to public nameplate tokens.
Create/configure geometry out of combat; no secure actions. Live acceptance pending.

## Per-enemy warrior debuff observations (70205, 2026-10-02)

Reviewed GetAuraDataByIndex with HARMFUL, GetSpellInfo, UnitIsUnit and native
formatted text contracts. Read at most 64 auras per fixed nameplate, refreshed
with active threat polling and UNIT_AURA. Match localized base spell names for
Sunder Armor (7386), Demoralizing Shout (1160), Thunder Clap (6343), including
other ranks with the same name. Only public player source identity confirms
ownership. Restricted/incomplete scans and missing spell metadata are unknown,
never absence. Public Sunder counts use at least one; restricted counts go
directly to native text without arithmetic or readback. No persistence/casting.
Labels: S<count>, D+, T+ for own effects; dash for confirmed own absence, ? for
unknown. Other warriors do not count as the player. A shared/overwritten aura
whose caster cannot be confirmed stays unknown. Native combat acceptance and
rank/caster semantics still require live tests; demo supplies synthetic labels.

## Solo zero correction (70205, 2026-10-02)

Owner capture: tanking YES, status 3, scaled 100, raw 255, amount 1299, lead
warning 0 and lead percentage 0; all fields publicly readable for target. Zero
cannot imply a deficit. Tanking lead now fills only center/right; below-reference
lead readings stop at center. Public zero shows a dash (no comparison). The
native tank lane always keeps its left mask fully covered, so an opaque zero
cannot produce a false left deficit. Its fixed 100..200 right range accepts the
original value directly. Non-tanking raw percentages retain center/left behavior.
Secret tanking still selects lanes only through native alpha. Warning colors
remain independent; demo follows the same tank/non-tank direction rule. Group
percentage magnitude remains a prototype, not a validated aggro-loss threshold.

## Native diagnostic readings (70205, 2026-10-02)

The solo left-filled green report is not sufficient evidence of the numeric
meaning. Preserve the current prototype pending actual values. Threat checks
now sends numeric values directly to visible SetFormattedText sinks and tanking
booleans to paired YES/NO native alpha sinks. Last sampled native UI text remains
for screenshots after combat; it is never read back or saved to Lua/storage.
Public PASS/FAIL outcomes still latch independently of the latest native display.
The panel samples target; nameplate restrictions may differ. Capture during
combat if the engine clears secret text when combat ends.

## Stable threat rows and refreshed export (70205, 2026-10-02)

Fresh owner export postdates the updated client. Reviewed native threat, unit
comparison and nameplate contracts; matching-source checks pass. All central
loading-safety reference hashes are unchanged. Interface remains 16001.
All eight live rows now belong to stable nameplate lifetimes; no reserved target
row or native duplicate gates remain. Target comparison only paints outlines.
An unengaged selection no longer creates a bottom placeholder. Enabled enemy
nameplates are needed to discover mobs; overflow waits for a free stable slot.
No new protected layout changes or restricted-value Lua calculations.

## Restricted center-origin display correction (70170, 2026-10-02)

Grouped screenshot shows a tracked selected row with a green ? and empty fill.
The public-only renderer rejects restricted tanking/percentage values, despite
native SetValue and SetAlpha accepting them. Preserve public arithmetic for
readable percentages; restricted values now pass directly to native controls.
A colored left half is covered by an opaque native 0..100 left-to-right mask,
leaving a center-origin complement visible. The right half has range 100..200.
All geometry/ranges are public constants created out of combat. Never read back
native values or calculate/compare restricted values in Lua.
Two fixed native lanes receive lead and raw percentages when tanking is secret;
EvaluateColorValueFromBoolean drives their complementary alpha sinks. Missing
values/errors clear that lane and show ?. Public tank lead zero remains a dash.
Opaque zero cannot be distinguished in Lua and displays through native range
clipping; this is still a prototype percentage scale, not an aggro guarantee.
The existing numeric meaning/center reference still needs grouped validation.
Checked SetValue, SetMinMaxValues, SetAlpha and boolean conversion contracts in
the fresh export. Numeric curve Evaluate is AllowedWhenUntainted and is not used.
HP and name/level display were removed by owner request in later layout changes.



## Compact center-origin threat and mob HP (70170, 2026-10-02)

Owner approved the reference-styled mock and requested implementation and DEV
installation. Two immutable 76.5-by-16 half-bars meet at the same center point.
For a publicly readable, finite, nonnegative selected percentage p, left receives
clamp(100-p,0,100) with reverse fill and right receives clamp(p-100,0,100).
At p=100 both fills are empty. Native selection remains percentage-of-lead while
publicly tanking and rawPercentage otherwise. This is a prototype numeric
reference; earlier unresolved group/ratio semantics still require live testing.
No threshold or time-to-loss prediction is claimed. Restricted selector/value
results clear both halves and show ?, never arithmetic. Tank lead zero shows -.
This supersedes the previous raw native single-bar restricted-value sink.

Read and checked current UnitPowerType, UnitPowerMax, UnitHealth and UnitHealthMax
contracts. A publicly confirmed mana type with positive readable maximum gives
the blue rail; all other/unknown states reset gray. Mob HP uses existing native
health min/max/value sinks without arithmetic and clears on failures. Names and
levels reuse existing native name and guarded level helpers. Same fixed live unit
tokens, 0.2-second active refresh and target-deduplication gates are retained.
No protected layout/actions change. Name/level sit above bars on a separate text
layer; rail and thin HP replace redundant text and raid markers. Confirmed lost
aggro has a small LOST notice; warning colors remain independent of fill length.

Demo uses the same centered renderer with synthetic public percentages, alternating
mana rails and sample HP. Its animated row crosses the center and changes HP;
no samples enter live tracking or persistence. Tests check both directions, center
emptiness, caps, secret-safe fallback, native secret HP passthrough, mana rail
reset and demo/live lifecycle. Appearance and group data need owner acceptance.

## Relative threat bar prototype (70170, 2026-10-02)

Owner solo screenshot: 133 attempts, 119 periodic polls, 24.7 seconds combat,
first/last attempts at 0.0/23.8 seconds, longest gap 0.9 seconds; all seven read
and native-call checks passed. This establishes the observed solo access only.

Rechecked the fresh export and native UnitFrame_UpdateThreatIndicator. Its
numeric display selects rawPercentage, replacing it with
UnitThreatPercentageOfLead while isTanking is true, and hides zero. Added that
source to export freshness checks and matching-source assertions. The new
prototype mirrors the selector only when the boolean is publicly readable.
Restricted percentages pass directly to SetValue and SetFormattedText; restricted
selectors leave NO DATA rather than branching. Numeric invalid/missing inputs
clear stale fill. Tank lead zero shows NO COMPARISON, not zero threat or safety.

Fixed native range 0-200, left-to-right fill and a center tick at 100 provide a
reviewable scale without numeric transforms. The label shows the original native
percentage above the visual cap. No equal-threat, pull threshold, competitor
identity or seconds-to-loss claim is made from this undocumented percentage.
Native aggro/lead warnings remain separate and determine row colors. Seven
stable slots, target deduplication and diagnostics are unchanged. All layout is
created outside combat; no protected actions or layout writes were added.

This supersedes the earlier disabled-continuous-bar presentation, under explicit
owner approval to build a prototype using native percentage selection. It does
not resolve the export's missing numeric definition. Validate with a competitor
building and losing threat, and solo/no-comparison cases; compare against native
numeric threat. Mocks check selection, direction, cap contract, missing/secret
fallbacks and clearing; actual rendering and group semantics remain pending.

## Combat threat diagnostics (70170, 2026-10-02)

Rechecked the fresh export before implementation. UnitDetailedThreatSituation
returns isTanking, status, scaledPercentage, rawPercentage and rawThreat;
UnitThreatLeadSituation and UnitThreatPercentageOfLead add independent values.
Probes use fixed player/target tokens. Access.Readable guards Lua inspection;
restricted values reach only native SetFormattedText or boolean-to-alpha sinks.
Only public success flags and failure categories are retained, never raw values
or native readbacks. Sinks clear immediately. Display-call PASS confirms no
thrown exception, not rendering, taint safety or percentage semantics.

The session-only setting is independent of the threat stack. Events and a
0.2-second combat-only poll sample confirmed living attackable targets. Failures
latch until next combat. Combat exit stops polling and freezes screenshot results.
World exit suspends/freezes; disabling, reload and Defaults clear the session.
Target gaps are skipped; no samples means dashes, never PASS. Mocks cover secret
passthrough, failure latching, freeze and lifecycle. Native combat behavior and
screenshot usability still require owner acceptance.

Coverage counters use only public frame elapsed time and observation counts.
They distinguish API attempts from skipped target gates and periodic polls from
event samples. First/last timestamps are elapsed seconds since collection began;
longest gaps include initial/trailing gaps and frame stalls. All freeze with the
results. Tests simulate sustained combat, target gaps and a late API failure.
An API attempt counts even if it returns missing/error; per-field FAIL retains
that distinction. Solo results do not establish behavior with threat competitors.

## October 1 client identification correction

The fresh 70170 export defines WOW_PROJECT_CAMELOT = 18 and assigns
WOW_PROJECT_ID to it in the Camelot ProjectConstants module. Its TOC selects
that module for the camelot game type. Project 1 is only a legacy Forever
identification fallback when version is 1.60.x, not a mandatory current ID.
Runtime interface and patch numbers do not expire features: native Forever
identity is accepted across version/interface changes, followed by required API
checks. Other client families remain unsupported. Prior project-1-only policy
and exact-interface statements below are historical and superseded.

Current export contracts were inspected for the affected identity path. In
Keybinds' changed Spell/Unit/SlashCommands sources, spell data remains nullable
and restricted where annotated, cast event identifiers remain guarded, and native
command registration remains the authority. This is a current-contract review,
not a complete old/new diff or native acceptance.


## Default-off threat stack (70170, 2026-10-01)

Reviewed current UnitDetailedThreatSituation, UnitThreatLeadSituation,
UnitThreatPercentageOfLead and UnitIsUnit declarations in the owner's fresh
70170 export. The restriction contracts and native warning definition remain
as described below. Matching-source tests verify current native lead dispatch,
secret-capable text/bar/alpha sinks and existing healing contracts. The freshness
check covers all required files. Interface remains 16001. This changes the default
enable decision, not threat interpretation; native acceptance on 70170 is pending.

## Minimal tank threat stack (70124, 2026-09-29)

Reviewed the refreshed local 1.60.1.70124 export; all required sources postdate
the current executable. Existing native-contract tests run against this export;
earlier sections retain their historical review dates. The freshness manifest
and runtime warning baseline now use 70124, with interface 16001 unchanged.

UnitThreatLeadSituation(player, mob) returns 0-3: none, yellow, orange, red.
Its documentation explicitly says red when the player is not first on threat.
CompactUnitFrame's tank path calls this API and combines 1/2 into GAINING_THREAT_COLOR.
The panel labels those public states WEAK LEAD, and 3 NO LEAD. A readable
UnitDetailedThreatSituation isTanking=false with a valid status shows NO AGGRO.
Lead readings are independent of detailed readings: native state 0 shows LEAD
even if detailed participation is unavailable. A separate AGGRO/NO AGGRO/AGGRO ?
line prevents lead from implying aggro. Missing or malformed lead shows UNKNOWN.
Restricted lead goes directly to SetFormattedText("RISK %.0f/3") and SetValue
on a reverse-filled, Immediate 0-3 warning bar. This is a discrete native warning
scale (0 none, 1 yellow, 2 orange, 3 red), not a margin or percentage. Restricted
isTanking uses native boolean-to-alpha for separate precreated aggro labels.
Detailed threatValue goes directly to native SetFormattedText("Threat %.0f");
no Classic divide-by-100 scaling is applied on Forever. Failed sinks clear their
presentation. No restricted number is formatted, compared or cached by Lua.
A previously tracked hostile mob whose readings become unavailable stays
in its slot as UNKNOWN. The reserved selected-target row is active only during
player combat; idle selection shows no placeholder. An untouched hostile target
selected during combat may show UNKNOWN. Stable encounter rows remain independent.
The documented MayReturnNothing contract cannot establish an exact zero threat.
Fresh mobs with a readable nil status and no lead reading are not admitted.
An independently available lead reading establishes participation for tracking.
Uncertain participation/hostility is conservatively shown as UNKNOWN, not classified
as safe or silently discarded. Readable dead/friendly/missing units are cleared.

UnitThreatPercentageOfLead is present and restriction-marked but has no numeric
definition in this export. TargetFrame uses it while tanking and rawPercentage
otherwise; that does not establish a continuous equal-threat-centered transform.
Both numeric values and threat states may be secret. No native numeric transform
or live dungeon test establishes the requested center semantics, so continuous
movement is disabled. This prototype uses labeled discrete warnings, no simulated progress.

Reference review (2026-09-30): Threat Plates 13.3.0-beta3 explicitly supports
Forever, selects the unscaled modern detailed-threat API and disables legacy
off-tank/heuristic paths on its modern API surface. Its source is GPLv3 and was
reviewed as a reference only; no code was copied. References:
[Forever release](https://github.com/Backupiseasy/ThreatPlates/releases/tag/13.3.0-beta3),
[API selection](https://github.com/Backupiseasy/ThreatPlates/blob/b585e39b31fe46eb2c6414be14f695a258da9148/Init.lua),
[heuristic restrictions](https://github.com/Backupiseasy/ThreatPlates/blob/b585e39b31fe46eb2c6414be14f695a258da9148/Modules/Threat.lua).
This review does not establish what the user's live solo APIs return. The
reported UNKNOWN case remains a live retest requirement after the sink fix.

Nameplate added/removed events own token lifetimes; bootstrap reads GetNamePlates
and the matching NamePlateBaseMixin:GetUnit only after a public IsForbidden=false.
No nameplate internals, GUIDs or names serve as keys. Public acquisition sequence
fills seven fixed slots without rearranging survivors; overflow waits in that
sequence. A separately reserved eighth row uses fixed target and native duplicate
suppression. Event refresh plus a bounded 0.2-second active refresh rereads current
values; disabling/world exit clears tracking and stops polling. No restricted
threat result is cached. Only position and the enable toggle enter SavedVariables.
The panel defaults off. Only an explicit saved true enables tracking, presentation
and polling; the Tank threat stack settings checkbox is unchecked by default.
Existing explicit choices persist, and character Defaults restores the off state.

UnitIsUnit may return a secret boolean. EvaluateColorValueFromBoolean and SetAlpha
are AllowedWhenTainted; conversion feeds the highlight's alpha directly. Seven
precreated native alpha parents suppress the reserved target when any stable row
matches, without addon boolean combination, alpha/visibility readback or combat
layout writes. Unavailable comparisons clear highlighting and suppress the reserved
row with Target match unknown. Exact overflow deduplication uses public matches
only; secret matches use an honest total tracked count. UnitName reaches native
text sinks via existing PaintFullName. GetRaidTargetIndex has SecretReturns=true:
only a readable 1-8 index draws its marker; unavailable markers clear stale icons.

Mock tests cover state distinctions, secret/malformed results, stable slots,
normal target changes, overflow, token reuse, native boolean passthrough, polling,
zoning, disabled state, dragging, persistence and reset isolation. Matching-source
tests execute Blizzard's tank lead dispatch and verify the sink/event contracts.
They do not reproduce engine restrictions or establish early-warning timing.

Live acceptance after DEV activation: enable enemy nameplates, pull multiple mobs,
Tab normally and verify the yellow target outline moves while other rows stay put.
Observe a competitor approach and exceed your threat, then lose/recover aggro;
compare WEAK LEAD/NO LEAD/NO AGGRO with native Blizzard indicators. Record whether
WEAK LEAD precedes actual loss; there is no promised threshold or warning interval.
Check target outside the first seven, restricted-name/marker/comparison behavior,
threat wipes, dead/despawned mobs, zoning and out-of-combat dragging/reload.
Live engine rendering, taint and warning timing remain pending owner acceptance.

## Restricted unit names (70009, 2026-09-27)

Target, target-of-target and party labels pass UnitName's first return directly
to FontString:SetText, including restricted names. A public, nonempty surname
uses SetFormattedText("%s%s%s", name, separator, surname) to preserve Camelot
composition without Lua concatenation. An unreadable optional surname uses the
first name alone; the addon cannot safely decide whether that suffix exists.
Missing names or API/sink errors clear stale text. No text is read back.

The matching SimpleFontStringAPIDocumentation marks both sinks
AllowedWhenTainted with SecretArgumentsAddAspect Text. This supersedes the older
blank-on-restricted identity policy below. Classification, level fallbacks,
fixed unit tokens and protected combat layout/actions are unchanged.
Mock tests cover restricted names on both target rows during combat, surname
fallbacks and recovery. Matching-export checks verify the sink contracts;
actual five-player dungeon rendering and taint remain live acceptance checks.

## Inset side-icon geometry (70009, 2026-09-27)

Shared icons use 18 logical pixels at the existing 2x row scale, matching the
36px settings tiles. Two logical pixels between tiles match the settings 4px
gap. The -0.75 top offset centers them in the 19.5-high health/power cluster;
adjacent rows leave seven displayed pixels between tiles. Icon artwork is inset
one logical pixel, with gold background borders contained inside the tile.
Buff choices, reminders, cleanse siblings/indicators, native debuffs, food/drink
and weapon displays all use this geometry. Native flow children keep their
internal zero offset; only each strip anchor is vertically inset. No action,
filter, protected combat layout or restricted-data contract changes. This
supersedes the earlier full-height icon dimensions below.

## Class support (70009, 2026-09-27)

See [class support and live acceptance](CLASS_SUPPORT.md). Direct cleansing now
uses class-specific public action counts and exact learned ranks. Priest Dispel
Magic alone permits dual helpful/harmful classification in a cleansing-local
resolver; healing assignment validation is unchanged. Native HARMFUL filters and
permanent secure siblings retain the existing no-readback contract.

Independent curated upkeep uses complete public scans and exact family IDs.
Resolution is cached only within one refresh, including failures. Hunter aspects
reuse the matching StanceBar contract; native own selection, not another aura,
controls the player-only picker. Repeated unchanged choice rendering does not
rewrite protected visibility/attributes.

WeaponUpkeep uses CustomAuraContainer AddItemEnchantment with the exported
MainHand/OffHand constants, fixed player ownership, native inventory tooltip and
SetDurationText. It never reads enchantment fields, visibility or duration. A
native combat visibility parent hides the two fixed containers; inbound disable
clears their presentation on world exit/combat. No item application is added.
The enchantment implementation and PaperDollInfo documentation are now freshness
inputs. SecureTemplates pet action has fixed-unit dispatch but no expected-spell
identity gate for the slot; Devour Magic remains deferred.

## Friendly target support controls (70009, 2026-09-27)

The selected target (not targettarget) now shares upkeep reminders, Paladin
blessing choices/recommendations, learned cleansing actions and native debuff
icons. A SecureHandlerStateTemplate parent uses the fixed native visibility
condition [@target,help,nodead] show; hide. The health bar remains independently
visible for hostile targets. All support children inherit the friendly gate;
Blizzard owns combat visibility. No Lua friendship comparison changes protected
layout, visibility or action attributes in combat.

Out-of-combat target buff scanning requires guarded UnitCanAssist(player,target)
true plus the existing alive/readable-complete-scan checks. Unknown/hostile/dead
state yields no suggestions. Target is a fixed action unit, never copied from a
name or GUID. Learned party upkeep is offered, and self-only upkeep is allowed
only when readable UnitIsUnit(target,player) is true. Target scans do not expand
saved buff discovery. The personal aura picker stays solely on the player row.
No target drinking indicator is introduced; target debuffs sit immediately after
cleansing buttons, without reserving a cup gap.

Target UNIT_AURA/faction/flags/connection events request the existing refresh.
PLAYER_TARGET_CHANGED immediately clears owned buff/cleanse tooltips and old
buff artwork, then refreshes choices outside combat. It invokes native inbound
UpdateAllAuras on both target containers, including during combat, without
reading native aura state. The matching ManagedAuraContainer shared method
marks a FullAuraRebuild; AuraContainer explicitly documents external refresh for
target changes. Cleansing actions remain fixed-target secure siblings with
separate native indicators. Spell and preview changes still defer in combat.
Matching-source cast tests now exercise the selected target as well as party.

Source/package mocks verify parenting, help/nodead driver expression, target
switches, unknown/dead cleanup and native refresh requests. They do not prove
native engine visibility, restricted aura handling or physical input. Verify
friendly-to-hostile-to-friendly switches in/out of combat on the actual client.

## Blessing suggestion border (70009, 2026-09-27)

See [research and decision table](BLESSING_GUIDANCE.md). UnitGroupRolesAssigned
uses guarded Access.Read before any role comparison; UnitClass tokens also pass
readability checks. Assigned tank/healer overrides class; absent/unknown/restricted
roles use public class defaults. The local UnitDocumentation, PartyInfoDocumentation
PLAYER_ROLES_ASSIGNED event and CompactUnitFrame usage are freshness-checked.
Only one suitable offered spell is suggested. Normal versions precede Greater;
no Salvation, Light, Sanctuary or emergency spell is a generic fallback.
A one-pixel yellow texture and tooltip explanation affect presentation only.
Role changes use the existing out-of-combat refresh; combat clears artwork and
never updates secure attributes. Unknown aura snapshots show no choices/highlight.
Physical rendering/clicks and actual role delivery remain live checks.

## Per-recipient blessing choices (70009, 2026-09-27)

A complete public out-of-combat HELPFUL scan establishes absence of any recognized
lasting Paladin blessing on player/party1-4. Unknown/incomplete scans suppress
choices. Each unblessed row offers the highest learned rank of Might, Wisdom,
Kings, Salvation, Sanctuary and Light, with ordinary and Greater spells as
separate choices. Protection, Freedom and Sacrifice are emergency abilities:
they are neither upkeep choices nor evidence of a lasting party blessing.
Each candidate passes native spellbook and helpful-spell validation before use.

This replaces the single configured blessing recommendation, while retaining
saved reminder entries and unrelated upkeep discovery. All choices are visible,
independent of the four-reminder cap and old reminder checkboxes. Each secure
button has the immutable row unit, exact spell, release-only click and blocked
modified clicks. Tooltip and native action contracts are unchanged. No automatic
choice or casting occurs. A lasting blessing from any caster suppresses that row's choices.
Regular upkeep, blessing choices and the self-only aura choices share matching
geometry without overlapping. Combat hides choices through native drivers;
no protected attributes or layout change in combat. Mock source/package checks
cover five recipients, rank updates, all variants, unknown reads and cleanup;
physical input, native appearance and server coverage remain live checks.

## Paladin own-aura picker (70009, 2026-09-27)

Matching Blizzard_ActionBar/Shared/StanceBar.lua consumes GetNumShapeshiftForms
and GetShapeshiftFormInfo (texture, isActive, isCastable, spellID). Out of combat,
readable bounded form count, boolean active state and public spell IDs establish
whether the player's own Paladin aura is off. Any unreadable/incomplete result
suppresses choices. Each offered spell also passes the existing learned helpful
spell validation. Another Paladin's aura buff is not the player's selected stance.

Only the player row creates normal secure spell buttons for these choices,
with fixed player unit, LeftButtonUp and blocked modified clicks. Buttons match
the side icon geometry and follow up to four buff reminders (plus overflow space).
Native visibility drivers hide them in combat; combat cleanup changes artwork
only. Form events, normal aura refresh, spell changes and combat exit reevaluate
outside combat. Preview/world exit suppress the picker. Native spell tooltip and
cast dispatch follow the existing buff-button contract. No automatic selection,
restricted aura calculation, combat attribute/layout change or new setting.
Mock checks are not native physical-click/stance-event acceptance.

## Food/drink indicator tooltip (70009, 2026-09-27)

Resolve ordinary Food candidate IDs 433, 434, 435, 1127, 1129 and 1131 on the
client using the same guarded spell-name validation as Drink. The complete
readable out-of-combat HELPFUL scan accepts either category; Well Fed is not
an eating signal. When both are active the first matching aura in native scan
order supplies the artwork, timer and tooltip. Server-specific coverage needs
live acceptance. Food candidates are cross-checked against
https://wow-forever.gg/db/spells/1131-food/ and validated on the current client.

The normal frame enables hover only for live player/party indicators. OnEnter
rescans for a current public aura instance and calls GameTooltip:SetOwner then
SetUnitAuraByAuraInstanceID, matching Blizzard_BuffFrame/BuffFrame.lua and the
TooltipDataHandler method map. Native code populates the actual aura tooltip;
no tooltip fields are inspected. Refresh updates an owned tooltip without hiding
and reshowing the indicator. OnLeave/OnHide, aura loss, combat and world exit
clear only this indicator's owned tooltip. No cancel action or cast is added.
Mocks cover food-only and drink, fresh tooltip identity, ownership and cleanup;
actual hover rendering and food coverage remain in-game checks.

## Drinking countdown (70009, 2026-09-27)

The existing complete, readable HELPFUL scan still establishes drinking only
outside combat. Its matching auraInstanceID must be public before GetAuraDuration
is called. That native duration object passes directly to a DurationTextBinding;
no duration fields, remaining times or text are read, calculated or stored by Lua.
SetFormatter uses a native NumericRuleFormatter with threshold zero, step one,
rounding Up and format %.0f, preserving whole remaining seconds with no suffix.
The binding updates the cup's horizontally and vertically centered
FontString every 0.1 seconds natively; no addon OnUpdate polling is introduced.
Zero and expired durations format as empty text. Failed/missing duration support
retains the confirmed cup with no timer. Aura loss, incomplete scans, combat entry
and world exit disable the binding and clear its text. Preview and target rows
create no bindings. The cup remains outside the bar at the user's revised request.

Mock checks cover fixed recipients, native-object passthrough and lifecycle cleanup.
Actual countdown formatting, alignment and early-stop timing remain live checks.

## Player/party debuff display (70009, 2026-09-27)

CustomAuraContainerTemplate exposes an untainted inbound AuraContainer with
SetUnit, AddAuraGroup and SetEnabled. Each live player/party row creates one
container outside combat, fixed to that row's unit. A HARMFUL group admits all
debuff types with a maximum of eight icons and the default native ordering.
The native group provider preallocates ten CustomAuraButtonTemplate frames and
applies DenyTaintedAccessWhenAurasAreSecret after the initialization callback.
The addon initializes only size, artwork, native SetIcon, tooltip anchor and
SetCancelAuraButtons(nil). It retains no aura button references, observes no
aura state, supplies no extra templates and replaces no intrinsic handlers.

The native container owns UNIT_AURA registration, filtering, assignment, icon
visibility and flow layout. Its group applies UntrustedLayoutScriptExecution;
no addon frame is anchored to its changing bounds. The container is anchored
once to the health bar's right edge with fixed spacing reserving the drinking
indicator and, on Paladins, cleansing buttons. Icon size derives from the public
health-plus-power cluster height (19.5 logical pixels); native flow element sizes
match it, with two-pixel gaps and top alignment. Cleansing halo artwork extends
one pixel, fitting within the row gap. Native children inherit row visibility/alpha;
target rows and synthetic previews create no containers. Missing or unreadable
template metadata disables this optional display without blocking health bars.
No Lua aura scans, duration calculations, overflow counts, protected attributes
or combat layout writes are introduced. This uses the native display alone,
not the previously rejected AuraButton/SecureActionButton composition.

Mocks verify configuration/lifecycle and execute the matching exported group
setup. They cannot establish native engine permissions, tooltips, rendering or
combat acceptance. Verify acquisition/removal, roster changes, raid hiding,
preview transitions and combat on all five recipients after DEV reload.

Matching local source:
`C:/Program Files (x86)/World of Warcraft/_classic_beta_/BlizzardInterfaceCode/Interface/AddOns`.
Build 1.60.1.70009, project 1, interface 16001; checked 2026-09-24.
Metadata and required source files are in wow-api-export.json. The checker is
read-only and fails on a changed installed build or stale/missing export. Export
timestamps are a freshness heuristic, not proof of runtime compatibility.

## Forever-only cleanup review (2026-09-24)

The installed executable and product metadata agree on 1.60.1.70009. All seventeen
required export files postdate the executable. Rechecked the native health and
incoming-heal display contracts, guarded aura/spellbook reads, self-buff
classification, secure click dispatch and visibility source. The recorded build
and runtime warning baseline now match this review; live acceptance is separate.

Heals already has a Forever-only family/interface gate, one TOC and no Era
runtime branch or cross-addon dependency. No feature or module removal is
supported by this audit. Keep the inherited drink and class-default spell IDs:
Forever resolves and validates them before use, and the export cannot prove
server spell/aura coverage. Keep native target/spell actions and restricted-value
guards. The `_classic_beta_` directory and `wow_classic_beta` product are the
actual Forever installation identifiers, not obsolete Era compatibility paths.

Author metadata, technical identity, saved data and existing feature-folder
organization already match the shared Apogee convention. Historical attribution
and MIT notices remain intact. Focus audio and live range detection remain
deferred work, outside this cleanup.

## Current table-access review

The refreshed 70009 FrameScript contract still distinguishes access to a value
from permission to index table contents. The common access helper now checks
`canaccesstable` after value guards and before consumers index spell, spellbook,
aura or class-color tables. Startup requires that guard. FrameScriptDocumentation
is now included in the export freshness manifest. Shared spell/aura consumers
also tolerate missing spell namespaces/enums without losing saved assignments.
Relevant current signatures and native dispatch remain compatible with the
reviewed behavior. The old manifest did not store hashes, so this is a contract
review and current-source execution, not a claim of byte-identical exports.

## Healing editor default and resets

Healing Mouse anchors TOPLEFT to UIParent CENTER at (-270, -232), matching
Keybinds' default Mouse grid left edge and leaving ten logical pixels below it.
It neither reads sibling globals nor depends on sibling load order or visibility.
Saved editorPosition wins; reset clears the saved and transient drag overrides.
Drag coordinates retain public finite/scale guards. All positioning defers in combat.

Reset positions restores the party/target anchor, healing editor and session
minimap placement without changing bindings or buff reminders. Factory reset
uses the matching Blizzard_StaticPopup contract (OnAccept, Cancel, hideOnEscape,
whileDead and timeout=0), with a family-specific dialog identity in DEV. Acceptance
rechecks combat before replacing only this character's Heals store with fresh
validated defaults, canceling transient edits/discovery and reapplying native
bindings and learned class buff defaults. No other addon or WoW bindings change.
No automatic reset runs during upgrade. Live dialog/layout acceptance is pending.

## Left-click spell range (70009)

C_Spell.IsSpellInRange(spellIdentifier, targetUnit) returns a nullable boolean and
accepts the explicit fixed row recipient. True means in range, false out of range,
and nil invalid/unknown. Access.Read rejects secret/inaccessible results before
comparison. When unavailable, public UnitDistanceSquared with checkedDistance=true
and readable GetSpellInfo minRange/maxRange supply a proximity estimate for the
same fixed recipient and applied spell. No hard-coded 40-yard spell cap, target
fallback or UnitInRange substitute is used. Native spell results always win.
Unknown range uses70% health opacity; out of range45%; in range100%. Inactive,
dead, offline and missing rows reset the cue. Self stays fully opaque. Unknown
metadata, restricted values, nonfinite distances and failed API calls stay unknown.
This November8 correction uses existing fresh Forever70862 SpellDocumentation
and UnitDocumentation contracts. Proximity cannot establish line of sight,
hitbox-adjusted distance or all talent range modifiers; native testing is required.
EnableSpellRangeCheck/SPELL_RANGE_CHECK_UPDATE only track the current target and
cannot supply party-row updates. A 0.2-second range-only OnUpdate samples at most
five units without aura scans; it stops during preview/world exit or without an
active mapped spell/API. The cached ID is the exact successfully applied plain
left action, including learned class defaults. Deferred combat changes keep the
installed action's ID until Apply can safely update both. Only presentation alpha
and labels change in combat; no protected attributes/layout/visibility change.
Unknown, dead, offline and missing recipients clear previous range feedback.
Native range behavior and combat presentation still require live acceptance.

## Contracts used

- InputDocumentation.GetCursorPosition returns screen coordinates;
  SimpleFrame.GetEffectiveScale and SimpleScriptRegion.GetCenter supply the
  minimap-local conversion. GetCenter may return nothing or secret coordinates;
  all cursor/center/scale/dimension inputs are checked for public finite values
  before calculation. GetFrameLevel is also aspect-secret: placement defers
  unless its public finite integer permits the shared +20 level offset.
  RegisterForDrag("RightButton") activates temporary
  OnUpdate sampling. HookScript("OnSizeChanged") preserves existing map handlers.
  Placement uses a constant circular radius (half the larger dimension + 16)
  and default angle 220 minus max(15, deg(2*asin(min(1,46/(2*radius))))),
  putting Heals upper-left, Keybinds middle and Tank lower-right.
  Valid drags update only a local session angle; the
  historical minimapAngle field is preserved verbatim but never used for placement.
  Reload resets the local angle. Shared neighboring defaults use adaptive angular
  spacing with a minimum 46-pixel chord to avoid overlapping 32-pixel click boxes.
  Resize/world/scale/combat-exit events refresh position without permanent polling;
  combat, hiding and leaving the world cancel drag sampling and owned tooltips.

- Paladin default reminders use ordinary Might candidate ranks 25291, 19838,
  19837, 19836, 19835, 19834, 19740 and Wisdom 25290, 19854, 19853, 19852,
  19850, 19742, highest first. As with existing healing defaults, every selected
  rank must resolve through readable C_Spell.GetSpellInfo, both player-bank
  IsSpellInSpellBook(includeOverrides=false) and IsSpellKnown, and active,
  helpful, non-harmful validation. The export proves these API contracts, not
  the server's spell database; actual identities and availability are checked
  on the running client. No level-based spell grant is assumed. Greater and
  other ordinary blessing IDs are coverage/exclusivity candidates only, never
  automatically granted actions. Seeding/rank migration defers in combat.
- Blizzard_ActionBar/Shared/SpellFlyout.lua uses native
  GameTooltip:SetSpellByID(spellID, false, true) after SetOwner; the final true
  requests spell subtext. Reminder tooltips use the same native method with the
  public configured ID. OnLeave, OnHide, roster changes and icon replacement
  clear only the tooltip owned by that button. Combat clears presentation,
  without changing protected action attributes.

- Readable labels join UnitName's separate first-name and surname returns using
  CHARACTERNAME_SURNAME_SEPARATOR, matching Camelot NameUtil.FormatUnitNameForDisplay.
  The generic generated API labels the second return unitServer, but the selected
  Camelot implementation uses it as surname. Both parts must pass public-value
  guards before concatenation. Missing/empty surnames leave the first return intact;
  restricted identities stay blank. The loader TOC and Camelot NameUtil source
  are checked export inputs, and a matching-source test compares composition.

- Blizzard_Fonts_Shared/Shared/GameFonts.xml defines Number12Font, a native
  locale-aware sans-serif family used for preview-handle text. Names retain the
  original GameFontHighlightSmall font at 6 logical pixels, consistently for all units.
- UnitClass's class filename is passed to C_ClassColor.GetClassColor only when
  readable. The returned ColorMixin supplies GetRGB for name text. Unknown,
  restricted or unavailable classes reset to white, preventing stale slot colors.
- Full-party preview uses independent unprotected frames anchored to the live
  root, sharing its row construction and fixed geometry. Frame SetAlpha (documented
  AllowedWhenTainted) temporarily fades the live rows without modifying secure
  visibility drivers. A mouse-enabled preview frame consumes clicks over samples.
  Combat hides the preview and restores alpha; sample data never enters live reads,
  calculators, discovery or storage. No protected show/hide/anchor changes occur.
- UnitHealPredictionCalculatorAPI/SharedDocumentation: a calculator per row,
  Default maximum health, MissingHealth incoming clamp, overflow ratio 1, and
  ReducedByIncomingHeals absorption mode. UnitGetDetailedHealPrediction samples
  the unit with no healer filter; GetIncomingHeals supplies only its first return
  (combined amount) to SetValue. All restricted quantities remain native inputs.
  The preview is anchored once to the health fill texture's right edge, at the
  same fixed width/height, and clipped by the health frame. There is no Lua
  arithmetic or combat-time reanchoring. UNIT_HEAL_PREDICTION and
  UNIT_HEAL_ABSORB_AMOUNT_CHANGED invalidate the event-driven presentation.
  ResetPredictedValues prevents failed/empty samples from retaining stale data.
- UnitDocumentation: health/power/name reads, connection/death state, unit events.
  UnitHealthPercent evaluates the health-color curve natively. Restricted values
  go directly to display sinks, never Lua calculations, table keys or storage.
- SimpleStatusBarAPIDocumentation and SimpleFontStringAPIDocumentation:
  SetMinMaxValues, SetValue, SetStatusBarColor and SetText support native display.
- UnitAuraDocumentation: C_UnitAuras.GetAuraDataByIndex(unit, index, HELPFUL)
  requires aura access and can return restricted data. Both aura objects and
  identity fields are checked before ordinary Lua use. Missing optional aura
  access disables the drinking claim while health frames continue working.
- SpellDocumentation: C_Spell.GetSpellInfo resolves each candidate ID to this
  client's spell ID and localized name; unresolved candidates are not used.
- Buff discovery uses UNIT_SPELLCAST_SUCCEEDED's public player/spell identity
  as a ten-second candidate. A complete HELPFUL scan must then find that exact
  aura ID, a public player sourceUnit (literal player or UnitIsUnit alias), and
  a finite public duration >= 300 seconds. There is no static buff catalog.
  IsSpellKnown/in-spellbook/helpful/non-harmful/non-passive checks exclude
  unlearned and non-player actions. Discovery and reminders run outside combat.
  Coverage uses readable IDs/names from a full scan, regardless of caster;
  unreadable or truncated scans establish neither absence nor new learning.
  Duration and source are never inspected before access guards. No remaining
  time calculation, cast-success assumption of coverage or combat snapshot is used.
  Learned ranks with identical client names share a watch entry; differently
  named effects remain separate. C_Spell.IsSelfBuff classifies self-only effects;
  a readable false enables party coverage immediately, including existing learned
  buffs. A readable true limits coverage to player. Unknown values fall back to
  observed party application. Spell identities, enabled
  flags and this scope persist, never aura objects, recipients or timers.
- Each visible buff reminder has its own SecureActionButtonTemplate with an
  immutable row unit. Out-of-combat refresh installs the learned spell ID and
  type1=spell, or clears both. LeftButtonUp/useOnKeyDown=false produces one
  release action; modified left clicks explicitly do nothing. Native visibility
  drivers hide reminders in combat. Combat cleanup touches only icon artwork,
  not protected buttons or attributes. Preview clears reminder actions outside
  combat. The matching-source test exercises native dispatch for all five units.
- SecureTemplates.lua/xml: SecureActionButtonTemplate, unit/type1 attributes,
  native target action. Explicit useOnKeyDown=false pairs with LeftButtonUp,
  regardless of the user's ActionButtonUseKeyDown setting. Optional healing actions
  register Left/Right/Middle/Button4/Button5 releases and install modifier-specific
  type/spell attributes outside combat. The existing explicit unit wins before
  self/focus casting checks. Exact IDs reach the native SECURE_ACTIONS.spell path.
  Empty strings explicitly block unsupported Alt/combined modifiers; cleared
  assignments restore a learned class default, otherwise clear type and spell;
  plain Left without either restores target.
  An unavailable saved Left assignment stays a no-op; it does not target instead.
  No unit click-binding registration,
  global override bindings, SecureUnitButton binding dispatch, or restricted snippets.
- SpellBookDocumentation: IsSpellInSpellBook(Player, includeOverrides=false) and
  IsSpellKnown gate exact player spell IDs. Cursor fallback resolves a player-book
  index through GetSpellBookItemInfo. SpellDocumentation supplies helpful/harmful/
  passive validation, icon/name and GetSpellSubtext rank labels. Public-read guards
  precede inspecting returned values. Helpful classification includes friendly buffs;
  it is not a healing-effect classifier. Manual assignments retain exact ranks.
- Class defaults contain Priest plain Left (Lesser Heal candidates 2053, 2052,
  2050) and plain Right (Power Word: Shield candidates 10901, 10900, 10899,
  10898, 6066, 6065, 3747, 600, 592, 17), resolved highest-first through learned/helpful
  checks. UnitClass's class token must be public. Defaults never write storage;
  manual entries take priority even when unavailable. Spellbook refreshes apply
  outside combat; these candidate identities need live confirmation on Forever.
- Blizzard_RestrictedAddOnEnvironment/SecureStateDriver.lua: native visibility
  resolution for `[group:raid] hide; [@unit,exists] show; hide`. Native handling
  owns combat roster visibility; the addon never changes those attributes then.
- Keybinds UI/Settings.lua is a read-only reference for native AddOns category
  registration. Tank UI/Style.lua, Core/Access.lua and Core/UnitAPI.lua are the
  appearance and restricted-value implementation references, not dependencies.

## Optional matching-source tests

### Purify native-slot rejection (70009)

Live acceptance failed: SecureTemplates.xml:8 emitted five forbidden OnClick
replacement warnings. AuraButton's intrinsic OnClick_Intrinsic is protected by
UntrustedScriptExecution and AlwaysPropagateInput; SecureActionButtonTemplate
attempts to assign SecureActionButton_OnClick. Public template discovery and
initialization hooks do not establish composability. The warning does not throw
a Lua exception, so pcall is not a capability check for this failure.

The revised, explicitly requested UI uses permanent secure buttons with separate
native visual siblings. Each Paladin row creates ordinary SecureActionButtonTemplate
buttons anchored directly to the health bar. Each learned spell is resolved through
existing guarded player spellbook/helpful checks; Purify 1152 admits Poison/Disease,
Cleanse 4987 also admits Magic. LeftButtonUp/useOnKeyDown=false and fixed unit/spell
attributes use native dispatch. Modified left clicks are blocked. Attributes and
visibility drivers change only outside combat, on spell/world/preview changes.

A separate CustomAuraContainerTemplate holds two HARMFUL native slots with dispel
candidate filters. Their callbacks create gold halos and constant spell artwork, disable mouse
input and cancellation, and replace no scripts. They never inherit a secure-action
template. The secure buttons are neither descendants of nor anchored to native aura
frames; both hierarchies anchor independently to public row geometry. Native slot
visibility affects only the gold edge and full-color spell artwork, never button
visibility, attributes or input. The secure sibling's idle texture is permanently
desaturated at 30% alpha; native active artwork is mouse-disabled and above it,
using the same guarded public frame level. It shows the cleansing spell's public
icon, not the matched debuff's icon. No texture is read back or aura state inferred.
No restricted aura data, slot state or visibility is read back. Spellbutton frame
levels use public finite integer guards. Intrinsic forbidden script/input and
layout propagation remain intact; no restriction is removed or bypassed.

Purify and Cleanse show only if learned; both remain visible without matching auras.
A matching type does not promise removability, range, mana or cast success. Native
spell execution chooses effects, not an addon-selected aura. The new layout reserves
two spell positions before the eight-icon debuff strip on Paladins only. Mocks and
matching native filtering/release-dispatch checks cover all five fixed recipients;
actual engine permissions, visual layering, physical clicks and combat glow require
live acceptance. The old failed composition is never constructed.

```powershell
pwsh ./scripts/test-local.ps1 -ForeverExportPath 'C:/Program Files (x86)/World of Warcraft/_classic_beta_/BlizzardInterfaceCode/Interface/AddOns'
```

These read the local source and execute its exact click-dispatch functions,
target action and visibility resolver with mocked engine inputs. Without a
path this portion explicitly reports SKIP; a supplied invalid path fails.
Blizzard source is neither copied into this repository nor redistributed.
Tests do not reproduce secure engine execution, taint, condition parsing,
restricted-value enforcement, rendering or server-specific drinking auras.

Routine build changes within the same Forever family warn and use capability
checks at runtime. Development still requires a fresh matching export review.

## Bandage assignments (70009)

GameCursorDocumentation exposes GetCursorInfo; Blizzard_ArtifactPerks consumes
its item cursor as type, itemID, itemLink. ItemDocumentation.GetItemInfoInstant
returns ID, icon, class and subclass; public guards precede classification against
ItemClass.Consumable and ItemConsumableSubclass.Bandage. GetItemNameByID supplies
the optional localized display name; an uncached name uses the item ID label.
GET_ITEM_INFO_RECEIVED retries unavailable metadata outside combat (deferred to
combat exit otherwise). Saved spell numbers remain unchanged; item entries are
{kind="item", id=positiveInteger} in the existing bindings map. No bag slots,
counts, target state or restricted values are persisted.

SecureTemplates SECURE_ACTIONS.item reads the modified item attribute, resolves
item:ID through SecureCmdItemParse and calls SecureCmdUseItem with the fixed row
unit. Every out-of-combat apply clears the opposite spell/item attribute. Empty
stacks remain assigned; native inventory resolution, range, cooldowns, skill and
Recently Bandaged restrictions decide whether physical input succeeds. Item
assignments disable the spell-only range indicator. Tests execute matching native
item/release source with mocked engine functions; live acceptance is still needed.

## Fixed target frame (70009)

A separate anonymous SecureActionButtonTemplate uses immutable unit=target and
the shared native healing bindings, with [@target,exists] visibility in all group modes.
It stays outside party range polling, buff scans and party preview.
Its 112-logical-pixel row matches the player/party width and shares the existing health/power, font, rail and native
incoming-heal presentation, left-aligned above the player with a full-row
(19.5 logical pixel) gap. Both target rows retain their existing dimensions.
No target event changes protected attributes, anchors or visibility.

The selected Camelot NameUtil uses UnitName's two returns as name and surname,
despite the generic UnitDocumentation unitServer label. Target and party labels
share guarded composition, preserving NPC titles and both character-name parts.
Restricted identity remains blank; no string splitting or restricted-value
comparison occurs.
UnitIsPlayer and UnitReaction(target, player) pass through Access.Read before Lua
branching; public player class tokens use the existing class-color helper, and
public NPC reactions use friendly (5+), neutral (4), hostile (1-3) stripe colors.
Unknown/restricted classification resets the stripe to muted. Level reads retain
the guarded ? fallback. Target names remain visible in combat when readable. All unit names use
the same 6-pixel font, including player, party, preview and unknown targets. The name is
never split or shortened in Lua.
Health and power quantities stay in native display sinks. A public nonpositive
maximum power clears the fill; restricted maxima are never compared in Lua.
PLAYER_TARGET_CHANGED and target unit updates refresh identity and bars; native
visibility owns disappearance. Live rendering, combat switching and long-name
fit require in-game acceptance, separately from mocks and matching-export checks.

## Target of target (70009)

Player/party name and level labels now remain visible during combat as well.
The existing public-value guards still blank restricted names and use ? for
unavailable levels. Dead/offline/out-of-range statuses retain precedence.
Only FontString presentation changes; protected layout and actions stay unchanged.

### Selected-target cast strip (updated for 71619)

UnitCastingInfo return 10 and UnitChannelInfo return 11 are nullable, NeverSecret
castBarIDs. The shared lookup above also accepts the isTradeskill boolean
or a readable nonempty name. Restricted names and timestamps never enter
Lua comparisons or arithmetic. UnitCastingDuration/UnitChannelDuration feed
SetTimerDuration directly, with Immediate interpolation and ElapsedTime for
casts or RemainingTime for channels. SimpleStatusBarConstantsDocumentation.lua
is included in the checked export inventory. Optional API/sink failure restores
power; no timestamp-based fallback or interruptibility inference is used.

An anonymous, mouse-disabled StatusBar occupies exactly the selected target's
power strip. Alpha swaps presentation with the existing power bar; health, name,
unit/action attributes and protected layout do not change. The native timer
animates progress without Lua polling. Start/stop/delay/failure/interruption and
channel events requery current target state, so stale event identities cannot
clear a different current cast. Target changes/show and world entry refresh it;
world exit clears the presentation. Target's target keeps its power strip.
Native restricted-data acceptance, animation, event timing and combat rendering
remain live acceptance checks, separate from mock/native-source verification.

### Target-of-target behavior

The anonymous targettarget row uses fixed native healing actions and independent
[@targettarget,exists] visibility. It is positioned once above target with a
four-logical-pixel gap and no helper label. Width, colors and name sizing
match target. Top-edge position clamping
reserves space for both rows and the drag handle above them. Dragging
subtracts that full handle offset to preserve the party anchor; no combat layout writes occur.

UnitDocumentation defines synchronous UNIT_TARGET with a unit token payload.
Matching Blizzard_UnitFrame/Mainline/TargetFrame.lua refreshes its target-of-target
on UNIT_TARGET and via OnUpdate. Our target/targettarget events refresh these
rows, while a visible-only 0.2-second OnUpdate refreshes just targettarget to
cover unit-alias updates without scanning auras or running party healing logic.
World exit suspends reads; world entry resumes them. Health/power and prediction
use the existing native sinks; identity and reaction retain public-value guards.
No GUID, inferred aggro or protected visibility mutation is added. Native rendering
and combat visibility remain live checks.

## Healing actions on both target rows

Bindings.Apply now applies the same fifteen slots and modifier-blocking matrix to
player, party1-4, target and targettarget. The unit attributes remain immutable;
only action attributes are applied outside combat. Saved edits, learned class
defaults, spell ranks and item assignments share one resolution per slot. Empty
plain Left targets only if no assignment or learned default exists; unavailable
assigned spells remain no-op. Native secure spell/item actions receive the exact
row unit. No helpful/hostile target detection, retargeting or casting is done in
Lua; the client decides legality, range, cooldown and item availability at click.
Matching-export tests exercise spell/item release dispatch on all seven frames.
They do not prove native secure provenance, hostile-target rejection, taint or
physical-click behavior in game; these require live acceptance.

## Healing Mouse input feedback

The native secure recipient buttons use PostClick for cosmetic feedback only,
matching Keybinds' physical input pattern. OnClick is never replaced; no action,
unit, visibility or layout attributes change in that callback. Readable mouse
release and InputDocumentation IsAltKeyDown/IsControlKeyDown/IsShiftKeyDown values
select the existing plain/Shift/Ctrl tile; Alt, combined modifiers and unavailable
reads flash nothing. All seven fixed recipients share the same handler.

The already-open editor shows Keybinds' identical blue (0.35,0.75,1,0.4) overlay
for 0.15 seconds. A serial prevents an old timer hiding a later press. Empty or
unavailable actions also flash, indicating input rather than cast success. Direct
editor tile clicks flash without casting; drag/drop continues its existing edit
behavior. Hidden/uncreated editors stay hidden; closing clears pending visuals.
Combat retains the existing editor-close behavior. Native PostClick delivery and
visual timing still require live acceptance; mock checks do not prove taint safety.

## Settings background

Reviewed SimpleFrame CreateTexture, SimpleTextureBase SetColorTexture and
SimpleScriptRegionResizing SetAllPoints in the current export. The settings
canvas owns one BACKGROUND texture, anchored to its bounds with Essentials'
RGBA (0.035,0.035,0.045,0.96). Controls and other pages keep their alpha.
Native UI scale/contrast remains a live check.

## Forever 70450 review - 2026-10-17

Reviewed the fresh installed Forever 1.60.1.70450 export; interface remains 16001.
Recorded sources postdate WowB.exe. Changed Unit/aura contracts retain nullable
and restricted returns; existing guarded adapters and native display sinks remain
required. UNIT_SPELLCAST_SUCCEEDED keeps unit/cast/spell payloads and adds an
optional trailing castBarID, which existing handlers do not consume. Settings
canvas registration still delegates to SettingsInbound. Native UP/TOGGLEAUTORUN,
OPENALLBAGS and sound binding actions retain their reviewed behavior. Mouse focus,
frame alpha/hit rectangles, minimap roots and native CVar names remain compatible.
No gameplay adapter change was identified in the reviewed contracts. Warning and
export baselines advance; native acceptance on the new client is separate.
Historical source bodies are not retained, so changed hashes establish a need for
current-contract review, not a complete old/new source diff. Detailed local hash
inventory: C:/Temp/apogee-api-20261017/export-review.json.

## Opt-in default spells (2026-10-17)

Reviewed matching 70450 SettingsPanel:GetLayout(category), canvas GetFrame(),
GetServerTime (non-null number), and existing checkbox/combat-event APIs. One
parent checkbox joins both loaded consumers through the existing family registry.
Only the timestamped preference is mirrored in per-character storage; latest
explicit choice wins when a disabled consumer rejoins. Equal conflicting revisions
fail off. Missing preferences start off. Custom assignments and locations are
never modified. Changes are blocked during combat; ordinary rebuilds remain guarded.
Addon-specific resets preserve this shared preference. Native acceptance pending.

October 17 placement correction: only Keybinds supplies the checkbox container,
inside its feature settings page above the rule toggles. Heals still joins the
shared preference without creating a control. No native layout lookup is needed.
## Isolated Era threat debuffs (October 25, 2026)

Fresh Classic Era 1.15.9.70003 authority: UnitAuraDocumentation defines
C_UnitAuras.GetAuraDataByIndex(unit,index,filter) returning nullable AuraData.
The fresh FrameXMLUtil.toc selects shared AuraUtil.lua plus Classic overrides.
Its UnpackAuraData identifies applications, sourceUnit and spellId. The fresh
Blizzard_UnitFrame_Classic.toc selects Classic/TargetFrame.lua, which enumerates
HARMFUL with INCLUDE_NAME_PLATE_ONLY and displays application counts above one.
Stale Vanilla/suffixed utility TOCs are not authority. The current Era export
contains no CustomAuraContainerTemplate implementation; the former shared
PrepareDebuffs guard silently created no live threat aura display on this path.

The private Era adapter replaces only ThreatView.PrepareDebuffs and
ThreatModel.PaintDebuffs. It reads at most 64 harmful auras plus an end probe
per painted row, within the existing 0.1-second threat refresh. It uses the same
Classic rank IDs as the unchanged Forever renderer, verifies readable source
identity with UnitIsUnit(sourceUnit,player), and paints the existing fixed
spell-family artwork. It never stores aura records or changes protected geometry.
Only Sunder has stack text; one/zero are unnumbered and unreadable counts show ?
only after effect/ownership confirmation. Failed/unreadable/truncated scans clear
icons; blank is not a proven absence. Demo stays scripted, and normal lifecycle
clears icons on removal, reuse, disable and zoning. No global replacement API.

Source/generated Era tests reproduce the old missing icon and exercise rank,
stack, ownership, public-data guards, scan bounds, partial failure and lifecycle.
Generated checks execute the fresh native unpack helper under mocks. Default
Forever tests continue to require native containers and prohibit Lua aura scans.
This correction is scoped to the tank threat stack; native acceptance remains
user-owned and does not establish broader Era aura-widget compatibility.

## Fixed debuff categories (November 8, 2026)

The owner accepted fixed type positions with one representative icon and asked
to install DEV while deferring the export refresh. Implementation uses retained
Forever 1.60.1.70790 contracts, not a claimed review of active 1.60.1.70862.
No export/build evidence is advanced. The Era renderer remains unchanged.

Blizzard_AuraContainerShared.lua exposes AuraContainerSortMethod.AuraInstanceIDOnly
and AuraContainerSortDirection.Reverse. Blizzard_AuraContainerUtil.lua maps this
to AuraUtil.AuraInstanceIDOnlyAuraCompare, swapping arguments for reverse order.
Blizzard_FrameXMLUtil/AuraUtil.lua compares instance IDs; this is not an API
guarantee of application time, refresh time or severity. AddAuraSlot uses the
trusted priority table and chooses one candidate. Removal exposes the next
highest ID; refreshing the same instance does not change its position.

Five permanent slots use HARMFUL: includeDispelTypes for Magic, Disease, Poison,
Curse, then excludeDispelTypes for Other (including untyped Weakened Soul).
Four matching native highlight slots use identical sorting and type filters,
enabled only for publicly verified learned player spells. Spell selection is
fixed outside combat: first learned class candidate, highest rank within it.
Cure/Purify precedes Abolish/Cleanse for Disease/Poison; Magic uses Dispel Magic
or Cleanse. Other has no secure button. Highlights express type capability,
not range, resources, immunity, cooldown or guaranteed removal of that icon.

SimpleScriptRegion documents EnableMouse and SetMouseMotionEnabled separately.
During native frame initialization only, icons disable mouse input then enable
motion for intrinsic OnEnter/OnLeave and the native aura tooltip; clicks hit an
ordinary secure sibling below. Gold edge-only native visuals above are entirely
mouse-disabled. SetTooltipAnchorPoint, SetHideTooltipInCombat(false), SetIcon and
SetCancelAuraButtons(nil) are inbound configuration. No native aura frame is
retained, queried, scripted, used as an anchor for a secure action, or composed
with SecureActionButtonTemplate. AlwaysPropagateInput remains forbidden and no
propagation call is used. Secure buttons retain exact row units, release-only
left clicks and blank modified actions. A fixed friendly/living state gate owns
visibility; preview/world/startup cleanup disables native displays. Learned
actions cannot depend on secret icon visibility, so blank slots can still cast.

Source/generated fixtures cover all classes, six recipients, independent slot
geometry, layer/input configuration, unknown spells, rank changes, combat
deferral, target replacement, preview, world transitions and initialization
failure. Retained exported priority-table/slot/comparator/filter implementations
verify newest-instance selection, same-ID refresh, removal/clear and Other
exclusion; native tooltip population and secure release dispatch are executed.
These tests do not simulate native restricted-frame hit testing or establish
taint/tooltip/click-through acceptance on 70862. User reload and in-game testing
remain required; current export review is explicitly deferred.

The follow-up bug sweep reproduced preview-to-combat loss of cleanse bindings:
preview cleared attributes, then automatic locking could not restore them under
combat lockdown. Fixed slots now preserve learned actions during preview and
configure the native gate as [combat,@unit,help,nodead] show; hide before combat.
The gate hides preview input out of combat and restores it through trusted state
evaluation when combat starts. Native icon activity resumes through the existing
auto-lock path; normal gate conditions return after combat. A failing regression
was added before the fix and passes after it. The sweep reproduced the same
loss when zoning out of combat and entering the next world in combat. Temporary
world suspension now uses the same gate and preserves learned actions; native
displays stay disabled during suspension. Failed initialization remains distinct:
it clears actions outside combat, hides the gate and stops native displays.

November 8 countdown follow-up: each fixed icon initializes a white, outlined
7-unit FontString inside its lower edge, then hands it to SetDurationText with
default options. CustomAuraButtonSharedMixin:SetDurationText validates its child
FontString, adds Text/Alpha/VertexColor secret aspects and binds the native aura
duration. The default formatter uses one abbreviated unit (seconds/minutes/etc.).
CustomAuraButtonPrivateMixin:ApplyDurationText reassigns the duration and enables
the binding only for nonzero duration objects, hiding permanent-effect text.
No Lua timer, duration read, text read or extra mouse surface is introduced.
Missing SetDurationText/options-processing capability omits only the timer.
Retained70790 native binding/formatter contracts and source/generated fixtures
cover initialization, timed/permanent/replacement behavior and preserved input;
the owner's active70862 export deferral and separate native acceptance remain.
## Isolated Era party aura correction (October 25, 2026)

Era/PartyAuras.lua is loaded only by the central Era TOC before the private
adapter and startup. Era 1.15.9.70003 lacks CustomAuraContainerTemplate. Archived APHB
PartyFrames/Auras.lua and Reminders/CleanseData.lua use public harmful aura
records and dispelName; current selected AuraUtil/TargetFrame sources confirm
these fields. The new adapter uses HARMFUL scans (64 plus a terminating probe),
shows the first eight icons, and matches all scanned dispel types against the
shared learned cleanse spell definitions. It does not infer unknown absence.

Eight fixed frames per support row and fixed cleanse border textures are created
out of combat. Only alpha/texture/desaturation change during combat. Aura data
never changes action attributes or recipient tokens. Mouse motion is enabled
without mouse clicks, using SimpleScriptRegion's separate motion API; tooltip
records are refreshed/cleared with the snapshot and hidden in combat. Fresh
BuffFrame.toc/BuffFrame.lua select the same aura-instance tooltip method.

The shared coalesced refresh updates artwork even when secure cleansing rebuilds
are deferred. Target swaps clear immediately; leaving world clears and suspended
refreshes cannot repaint. Shared Forever files/TOC are unchanged. Source and
generated Era tests cover all player cleansing classes, non-cleansing warriors,
restricted/failed/truncated reads, types beyond eight icons, secure combat guards,
tooltips, preview, target replacement, death and world transitions.
