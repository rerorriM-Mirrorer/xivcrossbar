# XIVCrossbar — Settings cleanup test

The current test adds friendly settings/commands with old XML compatibility,
fixed trigger-field alpha 210, corrected preset defaults and the latest visibility
and credits patches. See [settings findings and scope](docs/SETTINGS-CLEANUP.md),
[command inventory](docs/COMMAND-AUDIT.md), and [TESTING.md](TESTING.md).

Switch complete settings with `//xb legacy`, `//xb default`, or `//xb me`.
Each saves for the current character and reloads the addon, preserving bindings
and controller selection. Default is the fresh-install public configuration;
Legacy restores original presentation, and Me applies the personal snapshot.
The optional global settings XML in the test package is separate from the code
patch; see TESTING.md before replacing an existing settings.xml.

Start with [BETA-QUICKSTART.md](BETA-QUICKSTART.md) and [TESTING.md](TESTING.md).
This isolated Windower 4 build uses AutoHotkey v2 DirectLink messages for
all supported Windows profiles. An x86 bridge filters only the addon-owned
buttons in the focused client. FFXI handles ordinary gamepad input.

Keep your native Gamepad Config assignments. Switch profiles with buttons
released and use the same reader profile/device across clients. Install the
complete test folder with its matching `native/xb_gamepad_messages.dll`.
The reloadable hook trial also requires `native/xb_controller_logic_1.dll`.
After the first FFXI restart, use `//xb nativepad logic 2` to try the
second revision and `//xb nativepad status` to see the active revision.
Revisions 1 and 2 use the same filtering rules. Revision 3 tests the new
shoulder targeting gestures. With revision 3 loaded, use `//xb bank targeting on`.
Press L1+R1 to acquire an NPC when you have no target. Press R1 or L1
alone to cycle forward or backward when a target is already selected.

## Unified diagnostics

`//xb diagnose` starts a 30-second input capture. It records the focused
client's AHK samples, Lua button sequences, route decisions, action results,
native mask changes and slow reader stages. Use `//xb diagnose start render`
for layout, text and drawing issues, or `//xb diagnose start full` for both.
Render-only capture does not request a shared reader feed.

Use `//xb diagnose mark <note>` to mark the issue and `//xb diagnose stop`
to finish early. `status` shows capture progress, and `snapshot` saves state
without arming either trace. Wait for “Diagnostic saved” before sharing
the one new file in `data/diagnostics/`. Other clients keep normal input.
Captures report missing feeds and dropped events. Character names, local
paths, saved binding text and captions are omitted by default. User marks
are included verbatim. Rendering records Lua drawing calls and input
captures record addon decisions. Live observation still establishes
whether the game drew or acted on them.

Use `//xb nativepad probe` for an explicit filtering test. The older
controller and render trace commands remain available as capture aliases.

## Gamepad controls

- Keep movement, camera, D-pad, and native face assignments in FFXI Gamepad Config.
- L2/R2 select the addon crossbar. View/Share opens the binder. Menu/Options opens
  the set chooser. The XInput alternate profile uses RB for the chooser.
- Both XInput profiles use physical LT and RT. LB remains available to FFXI.
- Ordinary targeting, NPC dialogue, and login navigation use native controls.
- If the reader or hook is unavailable, native controls remain available.
  Use `//xb controller status` and `//xb nativepad status` to inspect the two sides.

## Appearance and visibility

**Always-on controller access in Auto:** Holding L2/R2 or an enabled L1/R1
shoulder crossbar selects its bound eight slots even with FFXI chat open, a
native FFXI menu open, while in Event status 4, or on the death/Raise prompt.
An unmodified D-pad/face button still belongs to FFXI. XIVCrossbar routes
bound commands in these states; FFXI itself can reject abilities while dead,
zoning, or in a cutscene. The native hook's foreground ownership, matched
reader and lease heartbeat are still required to avoid multibox input leaks.

`//xb cutscene on` optionally hides crossbar artwork during cutscene-like
Event status while using `//xb show`; `//xb cutscene off` leaves Show
visible. **Cutscene never changes Auto, action availability, or PS window
switching.** Because Windower does not provide a cutscene-only flag, the
Show-only detector is deliberately conservative: Event status 4 while
alive, with neither chat nor a native game menu open. Death/raise and
ordinary menus are never classified as cutscenes by this rule.
Bare `//xb cutscene` toggles; `//xb cutscene status` reports the setting.
Legacy defaults it on, Default/Me off. The old `//xb eventbars` command
remains as an inverse compatibility alias (`eventbars on` = `cutscene off`).

In Auto, `//xb autohold 1.5` keeps the ordinary crossbars visible for 1.5 seconds
after releasing the final trigger or visible shoulder. Released banks return to the normal idle layout. Set any duration
from 0 to 30 seconds. The default, 0, starts the fade immediately. Hold
is independent of the center-bank handoff and applies during regular
gameplay. Slot names keep a fixed font size while banks animate.
Use `//xb costalign left`, `center`, or `right` to set the anchor for
costs and item counts. `//xb costoffset <x> <y>` applies to each anchor.


`//xb display xi` tightens compact spacing, uses a recessed frame for
empty slots, and fits a warm-white trigger field behind the active bank.
`//xb display legacy` restores the original spacing, field and frame
artwork, and thicker square-ended combat ribbons. The saved compact
setting remains available in Legacy.


Use `//xb recastflash on` to flash a visible slot white when its observed
recast reaches zero. The soft white fill and feathered edge fade together in 150 ms. Use
`//xb recastflash off` or `//xb recastflash status` to control the saved option.


The skillchain, lockout, and autoattack strips have thin rounded ends.
`//xb skillchain 255`, `//xb lockout 255`, and `//xb autoattack 255` set
their fill opacity independently. All three accept `on`, `off`, `status`,
and values from `0` to `255`. Lockout `on` restores the per-action opacity
settings. Autoattack `off` or `0` also stops swing estimation.

XI uses translucent white with a black edge before a skillchain opens, then
a stronger TP-blue-to-white flash while the window is open. XI lockouts keep
their action-specific tints, and XI autoattack uses soft pink and pale green.
Legacy uses the configured colors.


Use `//xb slotglow on` to show a gold border on slot press and hold.
The border is softer on unavailable actions and faintest on empty slots.
Use `//xb slotglow off` or `//xb slotglow status` to control the saved
option. It can run alongside either display preset and trigger scaling.


Use `//xb triggerscale on` to animate the single-trigger banks with fades
on or off. `//xb triggerscale 1` means the held bank grows to 101% and
the other shrinks to 99%, relative to HUD scale. Both rest at 100%.
The command accepts a shift of 0–25%, and existing saved small scales
carry over as the same distance from 100%. `//xb triggerscale status`
reports the saved option and shift. Combined and double-tap banks also
grow while selected. When they close and the regular pair is visible,
it bounces from the smaller size back to rest.


Drag a visible crossbar with the left mouse button; release saves its position.
Dragging also works while addon menus are open.

`AutoHideExtraBars` defaults to true: extra double-tap crossbars stay hidden until activated.

- `//xb autohide [on|off]`: show crossbars with trigger input; defaults ON. There is currently no post-trigger hold delay; release starts the normal fade-out immediately. Bare command toggles.
- `//xb fade [on|off]`: enable or disable regular crossbar fading; bare command toggles.
- `//xb textfade [on|off|status]`: fade captions and their strokes/backgrounds with slot artwork. Defaults ON; `off` restores endpoint-only captions, `status` reports without changing settings.
- `//xb textsettle [on|off|status]`: hide newly changed centered text until its native width settles, then reveal at its correct position. Defaults ON; bare toggles.
- `//xb compact [on|off]`: switch layout immediately; bare command toggles.
- `//xb scale <number>`: change crossbar scale, from 0.25 to 2. Menus keep their own layout.
- `//xb hide`, `//xb show`, `//xb auto`: manually hide, show continuously, or use autohide.
  Bindings remain active in each mode.

Defaults for fading in and out are **FadeIn 0.1s, FadeOut 0.5s, LoadFadeIn 2s**, adjustable in the `data/settings.xml`; existing saved values are preserved. Compact layout, themes, fonts and animation durations can also be changed in
`data/settings.xml`. Reload the addon after manual edits.

Text fading is independently saved as `Animation.TextFade` in `data/settings.xml`.
It only interpolates during an actual fade (including startup); it does not
change label positioning or install personal text-settling behavior.

Startup uses LoadFadeIn even when regular fades are off. A trigger interrupts the
intro with the quick FadeIn when fades are on, or immediate full visibility when
fades are off. After startup, normal visibility settings resume.

## Custom actions

Use `//xb ca` to create a new custom action. `//xb ca <name>` also works; for example,  `//xb ca "Bow"` opens a creation screen with the Name already set to Bow, OR edits the existing action with that name.

Select Edit Name, Edit Alias or Edit Command to type directly into the review; then choose Save Only or Save & Bind.
Enter commits the active text field; Circle cancels it.
Save Only (Save Changes for an existing action) returns to the editable catalog
with the saved entry selected, ready to edit another action. Save & Bind opens
slot binding as before. A failed save keeps the draft open.

Switch Crossbars and Quick XB Switch offer Default, Job Default and All Jobs
Default alongside custom sets. Newly bound switches use the actual set key,
independently of its display label. Quick XB Switch returns after one action.

While the review is open, you can also edit fields with these commands:

| Field | Purpose | Command alternative |
| --- | --- | --- |
| Name | Unique name in the custom-action catalog | `//xb ca name <value>` — or `//xb ca n <value>` |
| Alias | Label displayed on the crossbar slot | `//xb ca alias <value>` — or `//xb ca a <value>` |
| Command | Windower console command to execute | `//xb ca command <value>` — or `//xb ca c <value>` |

Blank Alias defaults to Name. Blank Command defaults to Alias, then Name. If Bow
is already a Windower alias, an action named Bow can execute it without an explicit
Command.

For commands containing semicolons, type into the inline Command field to avoid
chat/console command splitting. Options can change the destination crossbar
without discarding your draft.

`//xb ca new <name>` remains available for names that would otherwise
be read as field commands.

## Help

Bare `//xb`, `//xb help`, and `//xb ?` show a short guide to using slots, binding
actions, and changing sets. A mistyped command shows the same guide below its error.
Use `//xb help sets`, `bindings`, `display`, `controller`, or `diagnostics` to
open a topic. `//xb help all` prints the full reference. `//xb status` reports
the version and configuration.
`//xb reload` refreshes crossbar data.
`//xb restart` closes menus and fades out before reloading the entire addon.
`//lua r xivcrossbar` performs the same full reload immediately.
Superwarp bindings require the separate Superwarp addon.

## Install or upgrade

Requires **Windower 4** and **AutoHotkey v2.0.19 or later in the v2 series**. The Windows bootstrap selects a verified interpreter independently of the `.ahk` file association.

This isolated Public Beta AHK v2 test build uses the five existing public controller
profiles. Stop the old reader on all clients, unload the addon, and back up the
entire existing `addons/xivcrossbar` folder outside the addons directory. Install
the complete test folder in its place. For the first pass, start with fresh settings.

The launcher checks the standard AutoHotkey v2 install locations. To use a portable
or custom interpreter, create `data/controller-runtime.ini` with:

```ini
[Runtime]
executable=C:\Path\To\AutoHotkey64.exe
```

Use `//xb controller status` for profile and device. The reader also writes its
PID, phase, version and interpreter path to `data/controller-status.ini`.
Discovery failures go to `data/controller-launch-error.log`.
To roll back, stop the v2 reader with `//xb controller stop` or Ctrl+Alt+F12,
unload all clients, restore the complete backed-up v1 folder, and restart it
using its original AutoHotkey v1.1 setup.


1. Stop your current AutoHotkey controller script and unload XIVCrossbar on all clients.
2. Back up the existing `addons/xivcrossbar` folder, then move it out of the addons folder.
3. Extract the complete new `xivcrossbar` folder into Windower's `addons` folder.
4. To keep your settings and bindings, copy `data/` and `config.ini` from your backup
   into the new folder. Restore any custom icons you added or replaced. Keep the
   new Lua and AutoHotkey files.
5. Load with `//lua l xivcrossbar`. A fresh installation opens setup: choose the
   input profile, then button artwork, then confirm the requested combinations.
   Existing mappings are retained; `//xb remap` reopens setup.
6. Test bare menu navigation and a trigger-held binding.

The shared AutoHotkey script starts automatically. Unloading one client leaves it
running for the others.
`//xb controller stop` stops it for all clients; `//xb controller start` restarts it. Ctrl+Alt+F12 also exits this script.
To roll back, stop the script, unload on all clients and restore your backed-up
folder. Keep a separate copy of any newer bindings you want to retain.

## Controller profiles

Choose a profile during setup, or change it with a command such as
**`//xb controller profile ps5`**. The addon stops and restarts the shared script
automatically. Release the buttons before resuming play. Use the same profile
across clients sharing a controller.

| Profile command | Controller mapping | Test status |
| --- | --- | --- |
| `ps5` | PlayStation 5 DirectInput, DirectLink | Live retest pending |
| `f710` | Logitech F710 DirectInput | Experimental |
| `fightpadpro` | FightPadPro DirectInput | Experimental |
| `xinput` | Xbox-style XInput; Start opens the chooser | Experimental |
| `xinputalt` | XInput; R1 opens the chooser instead of Start | Experimental |

Legacy upstream controller scripts are preserved under `compat/upstream/` as
**optional reference utilities only**, not as simultaneously running profiles.
The separate `FFXI_Input.py` and `FFXI_Input.sh` support the original Linux
path and do not implement DirectLink; they are untested here.
See `compat/README.md` before running anything from that directory.

The profile selects how the script reads the controller; the button artwork selection in the setup wizard only selects the labels shown by the addon. The first four profiles are offered in setup;
`xinputalt` is available through its command.

`//xb controller profiles` lists choices.
`//xb controller status` reports the selected and running profiles.
If needed, an optional device number selects which controller to read: `//xb controller profile xinput 2`. Omit it to use device 1.

## Credits and license

Thank you to SirEdeonX for the original xivhotbar, Aliekber for XIVCrossbar, and
upstream contributors including Aeliya, BlueSummersC, FionaBrightgrass, grayfox2510,
Icydeath, qEagleStrikerp, Sylvebits and XerevNonori. Akirane maintained XIVHotbar;
posimagi contributed upstream Skillchains updates. Public update contributions: A.

See LICENSE and NOTICE. Menu asset attribution, license links and cursor provenance
are retained under `images/assets/menu/`. Original game artwork belongs to its respective owners.

## Maintenance changelog

2026-10-16: Save Only / Save Changes returns to the editable custom-action list
with the saved entry selected (including renamed or later-page entries). This
also applies to `//xb ca` entry. Save & Bind still opens binding; failed saves
keep the draft open. Public catalog storage/ownership is unchanged.

2026-10-16: Switch Crossbars and Quick XB Switch include Default, Job Default
and All Jobs Default. Bindings store stable environment keys while showing
readable labels, including renamed sets. Existing bindings remain unchanged;
rebind an old label-based switch if its destination was unreliable.

2026-10-16: character XML loads wait for a matching in-world entity and a stable
server/name/ID tuple (0.75 seconds, sampled every 0.25 seconds). Login navigation
remains available; a later identity correction requests one normal Lua reload.
Unconfirmed character writes are blocked. `//xb status` reports profile readiness.

2026-10-16: shorter target lists clamp to their available pages; Back restores
the selected spell and its original page. Public port of personal 2f462fa.

2026-10-15: immediate `//xb compact [on|off]` preserves the active set, drafts, drag position and fade state.

Stroke alpha now uses Windower's 0..255 alpha API for text outlines, preventing the invalid transparency values associated with fade flicker.

Menu transitions and crossbar rebuilds now explicitly release replaced drawing objects. `//xb resources` reports live text/image counts for diagnostics; compare the same screen after repeated edits. This fixes demonstrated retained objects and does not establish the cause of earlier native crashes.

2026-10-25: Beta 1 test candidate ports the ordered, acknowledged DirectLink
message transport for ordinary PS5 DirectInput only. Login/setup and other
hardware profiles retain Apps+F1-F12. Includes PS5 diagonal D-pad continuity,
non-blocking AutoHotkey polling, stream cancellation/watchdog tests, untouched
upstream auxiliary references and a reproducible single-folder CI package.
No personal shoulder banks, movement controls or controller shortcuts ship.
**In-game Beta 1 acceptance is still pending.**

2026-10-25: Beta 1 Diagnostic Test 1 adds `//xb diagnose` single-file
30-second per-character captures: focused AHK raw/route events, Lua message
sequences and native key requests, lifecycle snapshots, render object changes,
native text extents and frame gaps. Includes restart-safe bounded buffers,
manual markers and scoped CI tests. Personal rendering algorithms remain
outside the release candidate; native Windows/Windower/FFXI acceptance
is still pending.


2026-10-29: Beta 1 Diagnostic Test 1 local-module loading hotfix.
The complete package already contained `libs/xml2.lua` and the other private
Lua libraries, but Windower's shared `addons/libs/` search root could attempt
`addons/libs/libs/xml2.lua` rather than the addon's own nested copy.
XIVCrossbar now appends its own install-folder Lua module path before importing
bundled `libs/*` modules. This preserves standard Windower library priority;
nothing needs to be copied into `Windower/addons/libs/`, and no XML DLL is required.
Install the full ZIP directly as `Windower/addons/xivcrossbar/` (not nested).
Added a simulated missing-module regression test. Native FFXI/Windower smoke
testing is still required.


2026-10-29: Beta 1 stabilization, no new features. The button-hint show method
now refuses to reveal Options/Share hints while compact, including requests
made during a menu transition or fade. Unified diagnostics now merge Lua,
render and AHK streams directly into an adjacent temporary file, emitting
bounded lines in chronological order before the completed file is renamed.
This avoids allocating the entire sorted/concatenated diagnostic log in memory
at save time. Linux simulated load/regression checks cover a busy capture;
native Windower 4 and PS5 in-game verification remain pending. If a diagnostic
still fails to save, preserve the complete console error and any temporary
file. Do not enable `//xb inputtest` for normal diagnosis; `//xb diagnose`
observes real actions without converting them into dummy actions.

The community Beta 1 retains the public RC3's chat/help formatting and its
endpoint-visible caption fade. The personal branch's structured chat formatting
and `//xb textfade` switch have **not** been ported; no feature additions or
broad renderer changes are included in this stabilization batch.


2026-10-29: Beta 1 text fade comparison option. `//xb textfade on|off|status`
controls whether caption glyphs, background and stroke alpha interpolate with
crossbar artwork instead of appearing only at the fully visible endpoint.
Defaults OFF for compatibility and persists in `Animation.TextFade`. Turning
it on/off updates current labels without recreating bars or changing input,
layouts, or timing. Regression coverage includes startup/regular fade logic,
mid-fade labels, fade-out retention, baseline default and image parity.
No personal text-measurement or settling algorithm has been imported.


2026-10-29: Public Beta 1 text flicker stabilization. Ported the previously
personal centered-caption measurement system (a bounded stable-width cache,
frame-separated width confirmation, transparent pending labels and a capped
fallback) to the existing public UI resource/geometry code. It is enabled by
default and independently toggled by `//xb textsettle [on|off|status]`;
`//xb textfade` stays opt-in and retains requested alpha during settling.
The Save/Review inline keyboard editor was already included and is unchanged.
Added [BETA-QUICKSTART.md](BETA-QUICKSTART.md) as the terse new-user guide.
Automated tests are simulated, not live FFXI acceptance.


2026-10-29: Beta 1 release presentation and review keyboard input. The physical
keyboard arrows now navigate the custom-action Save/Review and confirmation
screens; Enter selects the highlighted option, Escape goes back, and held keys
are owned through release so they do not leak native game input or activate
the next screen. Inline field typing and controller action binding are unchanged.
No other menu or native gameplay keyboard mapping has been expanded.

Public command help, controller status, addon status, notices, bindings, custom
action messages, XML validation and console-only argument errors now use the
existing BattleStations-inspired formatting conventions: purple identity and
headings, blue syntax and labels, white descriptions/values, green ON/Ready,
yellow transitions and red errors. The shared helpers are
`libs/chat_help.lua` and `libs/chat_status.lua`. InputTrace test chatter
and diagnostic file contents retain their own debug representation.
No alterations to personal `development/directlink`, stable/master, PS5
routing, text measurement, compact geometry, or settings are included.
CI exercises real keyboard dispatch in a mocked Windower environment and the
colored message output; actual FFXI/AutoHotkey acceptance remains unverified.


2026-10-29: Focused public Beta 1 combat/Options UI parity with personal.
Setting `SkillchainIndicator.Opacity = 0` now hides both the skillchain
progress indicator and its background. New `//xb autoattack [on|off|status]`
separately disables/enables automatic swing estimation, including incoming
swing/buff/pause tracking; it preserves the prior default of Enabled=true.
The existing `AutoAttackIndicator.Opacity = 0` still hides the entire bar while
allowing estimation when enabled. Re-enabling resets estimation instead of
showing a stale average. Delayed pause callbacks from an older session cannot
mutate a newly enabled session.

Animated skillchain slot frames now restore the base image whenever their
skillchain property is absent, including during warmup. The existing valid
skillchain animation stays unchanged. The Options/set chooser also gained the
previously missing physical cancel-button mapping for PS/GameCube/Xbox/Nintendo
artwork; the root input router had called this method without providing it.

All updates are isolated to the public Beta 1 branch. The extra personal
blood-pact selection filtering, Main chooser label for Basic, personal
companion banks and extended reader-profile choices remain separate.
Simulated Lua source/regression tests are not native FFXI live verification.


2026-10-29: Fresh-install default choices for the public Beta 1, after the
combat overlay and chat presentation fixes. Bare gameplay D-pad now defaults
to `ijkl` (assign I/J/K/L to FFXI Menu/Target Cursor or select `//xb dpad arrows`),
`Animation.TextFade=true` so labels fade with slots,
`AutoAttackIndicator.Enabled=false` so swing estimation and associated tracking
start disabled (the already-zero bar opacity remains unchanged), and
`VisibilityMode='oninput'` so the crossbar appears on trigger input.
These are *defaults*: settings explicitly saved by a user for these fields
remain in effect. Users upgrading from a version that did not yet save these
fields will inherit the new defaults for the missing values. `//xb show`
restores always-visible bars, `//xb textfade off` restores endpoint labels,
`//xb autoattack on` re-enables estimation, and `//xb dpad arrows` uses arrows.
AutoHide currently has no post-release delay (visibility switches on release,
then the existing 0.5s fade-out). A future delay of 3/9/15/30 seconds is only
under discussion, NOT implemented or claimed in this build. Existing
fade-in/fade-out/startup durations and text-settling behavior are unchanged.

2026-11-07: Re-extracted the golden menu cursor using the original atlas DXT3
transparency. See TESTING.md for the in-game appearance check.

2026-11-07: Aligned the golden cursor crops to the transparent divider rows
in the atlas to preserve both arrow tips through all six frames.

2026-11-07: Restored the golden cursor’s downward bounce and moved it above
the menu caption line to avoid overlap from long neighboring labels.

2026-11-07: Restored the menu cursor’s normal height with an overlap fallback.
Added a session-only slot acceptance tap for testing with separate GripRumble.

2026-11-06: Added a centered action preview and green tentative slot tint
to the binder, a padded menu title backing, and space for the bouncing cursor.

2026-11-07: Added PID-scoped DirectLink and selective native blocking for all five Windows profiles. Retired the injected keyboard transport.

2026-11-07: Cleared the binding preview and combo panel when backing out.

2026-11-07: Added saved `//xb display legacy|xi` presets and allowed
trigger-held Auto bars to show during Event status.

2026-11-07: Lockout strips stay visible during Auto while the slots are hidden.

2026-11-07: Temporary wired Xbox 360/XInput test: LB substitutes for
logical L2; noisy physical LT is discarded by the reader and masked by the
active native guard. Other profiles and crossbar bindings stay unchanged.
The DLL's resident/pinned lifecycle remains a separate follow-up request.

2026-11-07: Binder sorting experiment: preserve user-approved White Magic
ascending spell-ID ordering and try descending weaponskill resource-ID ordering.
All other action categories retain alphabetical sorting.

2026-11-07: Binder order experiment: Job Abilities and Songs ascending ID.
Trusts prefer existing portrait images in the selected icon pack, then sort
each portrait/no-portrait group by passive, healer, tank, support, caster,
ranged, attacker/unclassified and ascending ID. White Magic ascending and
weaponskills descending remain unchanged. No icon files or binding data changed.

2026-11-07: Icon picker folder entries and breadcrumb paths now show friendly
names (Blue Magic, Weapon Skills, UI, etc.). Physical folder paths and saved
icon names remain unchanged. Personal curated icon pack not committed.

2026-11-07: Restored physical LT/RT for standard XInput and removed the
Xbox 360 diagnostic substitution. An unavailable DirectInput D-pad sample
now cancels held input and rearms after neutral.

2026-11-07: Centralized native hook cleanup under the addon lifecycle and
added hook residency to native pad status. The DLL remains pinned so
callbacks can safely finish after detachment.

2026-11-07: The Windows reader and native guard now generate their physical
controller mappings from one definition. Existing logical bindings retain
their profile behavior.

2026-11-07: Added opt-in trigger scaling for fade-off mode, with a saved
small scale shared by the two regular banks.

2026-11-07: Added opt-in gold slot borders with separate brightness for
available, unavailable, and empty slots during controller holds.

2026-11-07: Increased held slot-pulse opacity and added a feathered gold
outline that follows the slot as it moves or scales.

2026-11-07: Rounded and thinned the combat strips, added individual opacity
commands and XI ribbon colors, and brightened the gold slot frame with a
white core and feathered halo.

2026-11-07: Added an optional white recast-ready flash and fixed Circle
and Square clearing each other’s slot glow.

2026-11-07: Softened the recast-ready flash with a translucent warm-white
fill and brighter feathered edge, fading together over 150 ms.

2026-11-07: Added tighter XI compact spacing, recessed empty slots and
warm trigger fields. Legacy restores original spacing and ribbon shapes.

2026-11-07: TriggerScale now works with fades on, and single-trigger
banks scale symmetrically around a full-size resting layout.

2026-11-07: Extended TriggerScale to combined and double-tap banks, with
a 60 ms return bounce for the regular pair.

2026-11-07: Compact layout keeps Options and Share hints hidden during
interrupted fades. Fully hidden surfaces skip crossbar fade opacity updates.

2026-11-07: The shoulder-bank integration adds optional R1 targeting.
Use `//xb bank targeting on` to acquire an NPC when no target is selected
or tap Tab when a target is selected. It defaults off and respects menu,
trigger, and chord priority. The matching controller reader and native
DLL are required. `//xb bank status` reports the saved shoulder-bank
preferences. The bank selector is available to diagnostics while the
binder, slot dispatch, and drawing are still under development.

2026-11-07: Added playable L1, R1 and L1+R1 banks. Choose an action in
the regular binder, then hold the shoulder combo and select a slot.
Use `//xb bank <l1|r1|both> on` to enable the bank. `show` and `hide`
control visibility separately. Shoulder bindings are shared across the
character's jobs and sets. The alternate RB chooser profile supports L1.

2026-11-08: `//xb triggerbanks 5` shares both trigger orders on bank 3
and keeps both double taps on their existing banks. With TriggerScale on,
the side pair and centered bank slide and crossfade when swapping.

2026-11-08: Typed Trust, avatar and spirit slots now follow party/pet state.
Pet attacks can pair with standard Attack or Disengage. Use `//xb jobsets`
to add missing editable category sets for the current job combination.

2026-11-08: Optional Trust movement, Trust menu navigation and DualSense
PS focus switching use `//xb bridge <movement|menu|ps|all> <off|test|on>`.
They default off. Test mode reports decisions with native input intact.
Use `//xb bridge status` to check the menu lease and reader decisions.

2026-11-09: Native guard attachment failures now show the failed operation
and error code in `//xb nativepad status`. DirectInput can recover a failed
joystick-ID lookup or device open when the selected Windows joystick slot is
the only responsive slot and DirectInput sees exactly one attached device.
Use `//xb nativepad auto` to retry with the intended controller connected.

2026-11-09: Setup Welcome accepts Enter or a click. Input Profile and Button
Artwork share an amber selection and animated gold cursor across arrow-key
and mouse navigation. The selection panel keeps mouse presses and releases
together when the pointer crosses its edge.

2026-11-09: Applying the XI preset enables Slot Glow, Recast Flash, and
TriggerScale. Set choosers display ALL, the main job, the job/subjob pair,
and Main. Existing set keys and saved names retain their original values.

2026-11-09: Remap and custom-action review hold the native keyboard block
while they own navigation. Keyboard arrow taps move once without starting
the controller hold-repeat timer.

2026-11-09: Edit Custom Action review offers Delete Custom Action after
Link Action. It opens the existing confirmation for the saved entry,
and Back restores the draft.

2026-11-09: Choose Icon shows the custom action name and folder path.
Entering the picker from review clears the previous screen's trigger gesture.

2026-11-09: Restored the Superwarp city folders for Bastok, San d'Oria,
and Windurst in the Public Beta binder. The remaining destinations still
appear alphabetically below them.

2026-11-09: Set changes refresh slot art without restarting the crossbar
reveal. Only banks selected by the renderer participate in the set
chooser's ordinary fade.

2026-11-09: The binding preview gives inherited-set badges exclusive use of
the slot's recast overlay and hides the cost until the preview closes.

2026-11-09: Compact mode leaves the Options and Share HUD hints out of its
draw objects. The full layout still displays them and the set chooser
remains accessible in both layouts.

2026-11-09: Auto keeps the combined trigger bank drawn for a 75 ms visual
grace period after the first release. A quick second release dismisses only
the center. A sustained trigger replaces it with the side pair.

2026-11-09: Visible crossbars have white trigger labels with an amber
outline between their upper slots. Combined banks show a plus for a shared
bank or the trigger order for separate banks.

2026-11-09: Bank labels are smaller, use a brighter amber outline, and
stay anchored while banks slide or change size. Use
`//xb banklabels [on|off|status]` to control them and
`//xb slotlabelstroke [black|amber|status]` for slot action names. Bank
labels default to on and slot captions default to black outlines.

2026-11-09: Bank and slot labels have independent offsets through
`//xb banklabeloffset <x> <y>` and `//xb slotlabeloffset <x> <y>`.
`//xb slotlabelalign left|center` aligns slot action names.
`//xb banklabelopacity <0-255>` dims both the bank label fill and outline.
The amber slot outline uses the original darker amber.

2026-11-10: HUD text objects keep independent outline colors and opacity.
Centered captions keep stable font metrics through TriggerScale. Recast
timers are centered, white, size 10, with a black outline. Use
`//xb costoffset <x> <y>` to move MP, TP, and item counts.

2026-11-10: Centered captions wait for native width after they become
drawable and can recover from a late measurement. Recast timer anchors
are nudged two pixels right.

2026-11-10: A dismissible Trust keeps its portrait and shows a pink X in
the recast timer position while its slot says Return. Recast flash textures
are configured during the cooldown before the flash becomes visible.

2026-11-10: Enabled shoulder banks can draw and dispatch slots under
FFXI's battle menu flag. Automatic DirectInput matching is quiet.
`//xb nativepad status` still shows its matching detail.

2026-11-10: `//xb eventbars on` enables held bank access during FFXI
Event status. Show temporarily uses Auto visibility while the event
is active. Use `//xb eventbars off` to restore the prior behavior.


2026-11-10: Added `controller-discovery.ahk` for inspecting all reader slots
and button edges. Confirm a row and profile to copy a selection command.
Save its report after pressing PS. This diagnostic retains duplicate entries
and resets observation when the connected-device list changes.


2026-11-10: Targeting key injection now lives in the numbered controller policy.
The discovery utility can explicitly arm its observed PS button for application
switching and a return to the originating client. Device-list changes
disarm the probe. Set the addon's PS bridge off when testing the probe.


Settings inheritance fix: character sections inherit omitted values from global
settings. XIVCrossbar uses an addon-local Windower config copy with its original
license retained. Reload the addon on every client after installation. Existing
explicit overrides retain their values.

2026-11-11: Isolate private and shared config registries. Addon modules keep
explicit local imports so later shared-library loads cannot redirect settings
saves. Reload every client after applying the config ownership patch.

2026-11-11: During Level Sync/Level Restriction, known job abilities and WS
missing from the game's available-action lists use dim red icons and labels.
Normal appearance returns as availability changes; bindings remain intact.

2026-11-11: Use grey for known unavailable JA/WS inside and outside level sync.
Visibility captions now read On Input/Always/Hidden. Controller startup uses
short feedback and confirms connected reader readiness before showing green Ready.

2026-11-11: Avoid availability flicker by applying each slot's final colour once,
instead of briefly restoring white before reapplying grey on every frame.

2026-11-11: Black Magic now sorts by ID. Summoning lists regular summons before
spirits. Rage/Ward binding lists use SMN level and learned avatars independently
of the active pet/Astral Flow, sorted by level, avatar and ID, with icon fallbacks.

2026-11-11: Optional controller-all-slots.ahk experiment scans every address of
the saved profile's backend with that mapping. Normal startup stays single-device.
See TESTING.md for launch, logging, native-guard limits and rollback.

2026-11-11: Normal reader startup now scans every slot of the selected profile's
backend. Profile commands/reloads preserve scanning, and same-profile clients
may use different saved device numbers. The number still selects the native guard
attachment; automatic native matching is separate. See TESTING.md for limits.

2026-11-11: Blood Pact Rage/Ward slots display base MP costs from installed
Windower resources, including with older generated metadata. Ready charges are
not treated as MP. Reload the addon after applying the MP-cost patch.

2026-11-11: Added repeatable Legacy, Default and Me behavior/appearance presets,
job/subjob startup selection, aligned legacy extra banks and optional personal
global settings delivery. Preserved hardware selection and saved bindings.

2026-11-11: Preset reload confirmations now use capitalized ASCII text. Legacy
extra banks spread outward and adapt their height in compact mode; compact
headers match the XI gap while full Legacy labels retain their placement.

2026-11-11: Added held L1/R1/L2/R2 handoff between FFXI clients, retaining
compatible bank state and consuming preheld action buttons until release.
Requires matching reader/hook/policy files and an FFXI restart for installation.

2026-11-12: Combined held-modifier handoff with optional Me personal controls:
R2 TargetNPC, targetless shoulder Tab/Shift-Tab, trigger-then-shoulder set cycling,
rebuilt bare-PS window toggle and selectable client/neutral stick-message arming.
Use //xb me status and //xb me controls/r2target/ps/sets on|off or movement client|neutral.
Matching hook/policy/reader install and full FFXI restart required; Trust interpretation unchanged.


### 2026-11-12 Shoulder correction
Restored revision 3 L1/R1 Tab/Shift-Tab only with an existing target.
L1+R1 TargetNPC stays removed. Removed R2 TargetNPC dispatch and its private
toggle; stale saved flags are inert. PS, set cycling and movement modes remain.
This Lua-only correction needs addon reload, not an FFXI restart.


### 2026-11-12 Extra control routing test
Expanded reader/native routing for L3/R3, PS5 extras and four right-stick
directions, preserving unassigned native functions. Me adds L1 + right-stick
Up/Down period/comma zoom and L1 + touchpad toggle ffxidb. Use //xb me zoom
on|off and //xb me map on|off for live switches. Install matching DLLs with
all FFXI processes closed once; see TESTING.md for driver limitations and tests.


### 2026-11-12 Permissive PS and fresh held-trigger arrival
PS again switches to the remembered other application (or a suitable fallback),
and returns to the last FFXI client without a timer or gameplay/lease readiness
gate. Shoulder/trigger PS chords remain excluded, matching the old personal
AHK v1 behavior. Held modifiers enter the destination through fresh press
handling; the switching D-pad/face press remains consumed until release.
Source double-tap banks are not silently restored as a destination double tap.
This Lua/AHK patch requires addon reload and reader restart, no client restart.
The separately reported intermittent native targeting leak still needs testing.

2026-11-12: Consolidated compact/full trigger captions across Legacy, Default and Me. Added uppercase current-set name centered between L2/R2 with the trigger caption's opacity/stroke and one smaller font size. Added //xb setname bare toggle/on/off/status. Set name and full-mode Share/Options hints disappear immediately for combined, double-tap and shoulder banks, and return for idle/single triggers. Uses existing HUD fades and scale, refreshes on set or job changes. No AHK/native/input routing change. Existing saved -63 offset can be reset with //xb banklabeloffset 0 0 without reapplying a preset.

2026-11-12 (set-name HUD refinement): Added //xb setnameoffset <x> <y> to move only the centered set-name caption, preserving trigger label positions. Bare //xb setnameoffset reports saved values; 0 0 resets. The new fields follow character configuration and remain compatible with all display presets. Regression fixture update keeps the display-only UI mock aligned with the new set-name API.

2026-11-12 (set-name HUD follow-up): When AutoHideExtraBars=false (as in Legacy), selecting a double-tap bank no longer hides the set-name caption or full-layout Share/Options hints. When extras are hidden by default, double-tap selection still suppresses that rail. Combined L2/R2 banks and shoulder banks always suppress it outside addon menus. The set name now remains visible while binder and set chooser menus are open, updating when the active set changes; menus still suppress the full-mode hints. Layout offset references from live user observations: 0 3 is ideal for Default Compact/Full, about 0 9 for Legacy Compact; a future three-mode Full/Compact/Tight system may persist offsets separately. This test intentionally leaves existing character positions, preset defaults and compact geometry untouched.


### 2026-11-12 Contributor portraits and forum draft
Preserved original role/library/testing credits and added supplied contributor
portraits plus A's current GitHub portrait. Default icon pack now includes a
Credits folder with 19 selectable portraits and exact display names. Credits
screen has 20 rows (Aliekber retains separate programming/art acknowledgments).
Portrait source notes are in images/credit_avatars/SOURCES.md. The working
FFXIAH beta-post draft is in docs/FFXIAH-Beta-Post-Draft.bbcode.txt; release
links/dependency review and known-issue status are deliberately unfinished.
2026-11-12: Cutscene is now a Show-only visibility preference; Auto does
not suppress crossbars for Event status, chat input, death/Raise or native
FFXI menus. DirectLink capture and shoulder banks now follow held modifiers
in those states, with bare FFXI controls, addon-menu ownership, PS switching
and focus/heartbeat safety preserved. Deprecated EventBars command remains
as an inverse alias. Tests added; live FFXI acceptance pending.


2026-11-12: Settings cleanup test. Friendly XML names and commands translate to
established runtime fields; old XML/commands are accepted and character scopes
remain independent. Trigger fields use alpha 210 in gameplay/binder and still
fade with the HUD. Legacy labels/feedback are off; STPC and text fading are
internal on. Latest Cutscene/Auto access and credit centering are consolidated.
Personal zoom/map and controller behavior are retained. Simultaneous settings
saving and remaining advanced/private exposure are separate unfinished work;
see docs/SETTINGS-CLEANUP.md. Optional Default/Me XML examples are references,
not replacements for installed character settings.

2026-11-15: Trust dialogue pass-through. While Trust reports its controller lease
as `paused` (NPC dialogue or cutscene), the bridge no longer claims pad buttons:
Circle reaches FFXI and crossbar binds, including the `//trust menu` bind, keep
firing. Circle cancelling dialogue and Trust menu navigation afterwards were
confirmed live; other checks are listed in TESTING.md.

2026-11-15: Optional GripRumble cues. `//xb rumble <slot|trigger|set|bind|all>
<on|off>` saves each cue for the character (all off by default); `//xb rumble`
shows status. Cues append `slotpress`, `triggerpull`, `setswitch` and `binding`
to GripRumble/events.txt, so GripRumble decides what each feels like. `//xb
slotrumble` remains a this-load override that GripRumble sets when it loads.
Lua simulation only; live testing pending.

2026-11-16: Target picker order. Weaponskills use the game's own target data, so
self-only weaponskills (Myrkr, Dagan, Moonlight, Starlight) offer `<me>` then
`<st>` only. Other actions that can use `<t>` list it first. The main menu title
is now "XIV Crossbar". Lua simulation only; live testing pending.

2026-11-16: Edit mode, step 1 (slot selection). While the XIV Crossbar menu is
open, hold L2, R2 or both and press a slot button to select that slot as the
binding destination. It is highlighted in amber, and the footer shows the set
name and the slot's button pictures. Pressing it again deselects it, and closing
the menu clears it. Tapping a trigger still turns the page. Nothing binds
differently yet; the existing Bind-to-Slot flow is unchanged. Lua simulation
only; live testing pending.

2026-11-16: Edit mode, step 2 (bind to the selected slot). With a slot selected
in the menu, choosing an action (and its target, when there is a choice) binds it
to that slot at once. There are no button-combo or confirm screens. The slot
flashes gold/white and its icon fades from full brightness to the menu dim. You
return to the same action list with the cursor where it was, and the slot stays
selected, so choosing again replaces it. Check, Switch Target, View Map, Last
Synth, Attack, Ranged Attack and Assist return to the main menu. With no slot
selected, the old Bind-to-Slot screens work as before. Remove a Binding, the two
icon tools, Create New Set and the custom action editor's Save & Bind keep their
old screens for now. Lua simulation only; live testing pending.

2026-11-16: Edit mode: set chooser carry-over and ghost preview. With a slot
selected, opening the set chooser keeps that slot selected and the footer up. The
footer's set name follows the sets you browse, and choosing again binds to the
same slot position on the new set. Slot presses wait until the chooser closes.
While you browse an action list, the highlighted action's icon breathes faintly
in the selected slot (1.5 s pulse, under the amber selection). It pauses during
the bind flash and doesn't repeat the action you just bound until the cursor
moves. Lua simulation only; live testing pending.

2026-11-16: Edit mode fixes from the first live test, plus every bank.
- The footer's set name is the crossbar label's display name, in the label's
  own style (bold white with amber stroke), fully opaque. A newly shown name no
  longer stays invisible until the set is visited twice. The footer objects
  are reused, so choosing a new slot no longer flashes, and the name follows set
  changes made by any route (chooser, set cycling, command, Start/Options).
- Closing the menu by any route clears the selected slot.
- Every bank can be selected: L2/R2, both combined banks, both double-tap banks
  (the second tap puts back the page the first tap turned), and L1, R1 and
  L1+R1 shoulder banks (native controller).
- L2>L1 and R2>R1 cycle sets inside the menu too (with SetCycling on); the slot
  stays selected and the trigger turns no page.
- The amber selection is 60% lighter whenever the next Confirm would bind
  (target screen, Assist's player list, no-target actions, and Check, View Map,
  Switch Target and Last Synth on the main menu). Those four also show a ghost.
- The set name steps aside for combined/double-tap/shoulder bank labels in the
  menu, as it does in legacy mode.
- Main menu: "Remove a Binding" is now "Clear", "Change Slot Icon" is now
  "Change Icon".
Lua simulation only; live testing pending.

2026-11-16: Edit mode: bind hold, Clear/Change Icon on the slot, Undo, new main menu.
- The confirmed menu row flashes gold/white together with the slot. The screen
  holds until the flash ends (0.4 s, input waits), then changes.
- With a slot selected, Clear clears it at once, and Change Icon changes its
  icon in place. You stay on the icon list, and the highlighted icon is shown
  on the slot as a ghost first. With no slot selected, both use their old screens.
- Undo (main menu, or //xb undo) restores the slot touched by the last menu
  change and selects that slot. Each character keeps its last 9 changes in
  data/hotbar/<server>/<name>/EditUndo.lua.
- Main menu order: Custom Action, Create, Edit, Delete Custom Action / your job's
  actions, Call Trust, Call Mount, Warps, Use Item, Trade Item, Attack, Ranged
  Attack, Assist, Switch Target, View Map, Last Synth, Check, Switch, Quick
  Switch / Clear, Change Icon, Undo / Create Set, Delete Set, Move Crossbar,
  Credits. Each group starts on a new row. Change Action Icon is no longer in
  the menu.
- Delete Set lists your own sets (not the built-in ones). The first Confirm on a
  set arms it; a second Confirm on the same set deletes it.
- On the custom action edit screen, "Delete Custom Action" is now "Delete".
- Menu titles follow one rule on every screen: left-aligned by default, or
  //xb menutitle center (//xb menutitle left to return).
Lua simulation only; live testing pending.

2026-11-16: Edit mode: menu order, Clear Slot, option glow, styling.
- The main menu flows in this order with no forced rows: Custom Action, Job
  Ability, Weaponskills, White Magic, Black Magic, Songs, Dances, Summon, Rages,
  Wards, Pet Commands, the other job categories, Trusts, Warps, Mounts, Switch,
  Quick Switch, Use Item, Trade Item, Attack, Ranged Attack, Assist, Switch
  Target, View Map, Check, Last Synth, Change Icon, Clear Slot, Undo, Move
  Crossbar, Delete Set, Credits.
- Create and Edit Custom Action now lead the Custom Action list, with Edit
  dummied out while no custom actions exist. Delete is on the edit screen.
  Create Set is in the set chooser only.
- Clear Slot (none.png icon): a red X breathes over a bound selected slot.
  While the selected slot is empty, Clear Slot is dummied out and says the slot
  is already empty.
- The highlighted entry glows like a pressed slot whenever Confirm would bind
  it. There's no glow, no ghost and full amber when the slot already holds it.
- Footer: "Choose a crossbar slot to bind to:" and the "SETNAME: [buttons]"
  group are centred on the menu. The set name is amber with a black outline,
  two points larger. L1/R1 banks use placeholder trigger pictures.
- Menu list icons fill their frame like crossbar slots, so smaller icon packs
  line up.
- Titles are always centred (//xb menutitle removed). Set names on the
  review screens and default sets in the set chooser are amber. The default-set
  tooltip is gone, and "Choose Crossbar" is larger and sits right above the
  sets.
- //xb diagnose alone starts a full log (input and drawing); //xb diagnose again
  stops and saves it.
Lua simulation only; live testing pending.

2026-11-16: Edit mode: custom action Save & Bind, review grid, keyboard everywhere.
- The custom action review screen is four across: Save & Bind, Save Changes,
  Link Action, Choose Icon / Edit Name, Edit Alias, Edit Command, Delete Custom
  Action. The fields below sit nearer the middle, with Linked above Icon. The
  Icon field notes when the icon comes from the linked action.
- With a slot selected, Save & Bind saves and binds straight to it: flash,
  short hold, then you stay on the (now Review and Edit) screen. Save & Bind
  glows and the slot breathes the action's icon (or the gear). An assigned
  icon also replaces Save & Bind's own picture. Without a slot selected, the
  old screens are used.
- Select Action Target shows the action's name in amber after the title.
- Arrow keys, Enter and Esc work on every menu screen. Esc on the main menu
  still closes the menus.
- The set chooser has no "Choose Crossbar" heading; its background fits the
  list.
- In Switch and Quick Switch, the JOB default set uses the main job's icon,
  JOB/SUB the subjob's, and ALL its cover. Sets named like a main menu entry use
  that entry's icon.
- Clear Slot looks like an empty slot; Undo uses none.png.
- In the menu, the crossbar's set name steps aside for double-tap and combined
  bank labels as in play.
Lua simulation only; live testing pending.

2026-11-16: Swap, main title styling, title band, menu fade option.
- Swap, right after Custom Action, works with a bound slot selected. The Swap
  Slot Bindings screen shows that slot's icon and "SETNAME: [buttons]". Hold a
  trigger and press any slot, on any set (the set chooser and set cycling still
  work), to choose the second slot. The crossbar highlights it with the moved
  action breathing there. Confirm swaps the two: the icon flashes and you
  return to the main menu with the selection on the action's new place. Circle
  first clears the second slot, then leaves. Swapping onto an empty slot moves
  the action. One Undo restores both slots.
- Main menu title "X I V   C R O S S B A R": amber with a black outline, two
  points larger. Inner screen titles stay white.
- Titles sit on a slimmer dark band with soft faded ends and a thin amber
  line underneath.
- //xb menufade [on|off]: the menu background fades to nearly opaque (245) at
  the bottom. Off by default; saved.
- Switch / Quick Switch list ALL, JOB, JOB/SUB first, and leave out Shared
  when UseSharedSet is off.
Lua simulation only; live testing pending.

2026-11-16: The deeper menu background fade is now the default. //xb menufade off
turns it off (saved), and //xb menufade on turns it back on.

2026-11-16: Chain glows, Swap with an empty slot, quick-tap paging.
- Crossbar slot borders glow on visible banks while the menu is closed.
  Magic Burst glows in the spell's element colour, breathing, and quicker in
  the window's last 1.5 s. A weaponskill that will close a skillchain glows
  white and brightens until the window opens, then flickers blue/white with
  random white arcs, sputtering out at the end. //xb chainglow [on|off] and
  //xb burstglow [on|off]; both on by default.
- Swap works with an empty first or second slot (a move). Confirm is dummied
  out until a second slot is chosen, and when both slots are empty.
- L2/R2 turn the menu page only on a quick, clean tap (released within 0.25 s
  with no other button). A held trigger, or one used to pick a slot, never
  turns the page.
Lua simulation only; live testing pending.

2026-11-18: Menu return paths and mouse option.
- Create Custom Action and Edit Custom Action are back on the main menu, right
  after Custom Action, and only there (the Custom Action list now shows just
  your saved actions). Custom Action and Edit are dummied out when none exist.
- Back puts the cursor on the entry that opened the screen (main menu entries,
  the custom action you were editing, Choose Icon, Link Action, Edit Name/
  Alias/Command, Delete Custom Action).
- Deleting a custom action returns to the Custom Action list (or the main menu
  when it was the last one) instead of closing the menu. The Delete screen
  shows the action's icon and its name in amber under the title.
- The old Bind-to-Slot flow (no slot selected first) now keeps the menu open
  after binding: it returns to the main menu with that slot selected, flashes
  the slot, and records the change for Undo. Clear and Change Icon do the same.
- Mouse input in the menu is off by default. //xb menumouse on turns it on
  (saved); //xb menumouse off turns it back off.
Lua simulation only; live testing pending.

2026-11-18: //xb menufade, menumouse, chainglow, burstglow and undo no longer
also print "Unknown command". L1+touchpad (map toggle) and L1+right stick
(camera zoom) now work with an FFXI menu open, battle menus included; they stay
off while chat is open, in cutscenes, and in the Trust and XIV Crossbar menus.
Lua simulation only; live testing pending.

2026-11-18 (later): L1+touchpad (map toggle) works everywhere in-world: chat,
cutscenes, FFXI menus, the Trust menu and XIV Crossbar menus. L1+right stick
zoom does too, except while you are typing (FFXI chat or an XIV Crossbar text
field), because zoom is sent as the '.' and ',' keys. With chat open, Enter goes
to chat and never picks an option in an XIV Crossbar menu. Moving the mouse over
the menu no longer moves the selection unless //xb menumouse on. Requires
//lua r xivcrossbar and a reader restart (//xb controller stop, then start).
Lua simulation only; live testing pending.

2026-11-18: Attack slots with nothing targeted now only target (/targetnpc); the
second press attacks. Applies to every Attack slot on <t>, <bt> or no target,
with or without an avatar or spirit out; <st> slots, /attack off and Attack
while engaged are unchanged. //xb diagnose now records the camera zoom
decisions (gate, keys sent, blocked attempts).


2026-11-18: Attack slots show Target when nothing is targeted, Attack when a
target is selected, and Disengage while engaged. The target-only press flashes
the slot once the target is acquired and prints "[XIVCrossbar] Targeting <name>."

2026-11-21: Trust Controls. The main menu has a new **Trust Controls** entry
with two toggles for the Trust addon: **Ready / Stand Down** and **Start / Stop**.
Each slot switches its label, icon and command with the party state Trust
publishes (needs Trust with control-state publishing, `test/control-publish`).
Ready sends `trust actall`, Stand Down `trust pauseall`, Start `trust startall`
and Stop `trust stopall`. Ready shows after Pause; Stand Down after Act, Start
or Stop. Stop shows in Act and Start and whenever you are engaged; Start shows
otherwise. A Custom Action whose command is one of those four (or
`trust standdown`) toggles the same way. Your own label or icon on the slot is
kept. Without Trust's file the slot simply works as bound.

2026-11-21: Set switch cue. When the active set really changes (Switch, Quick
Switch, set cycling, the set chooser), the set name between L2 and R2 gives a
brief, subtle flash: its amber outline brightens toward pale gold and its
opacity lifts part of the way to full, over about 0.4 s, then returns exactly
to your settings. At the same moment the visible crossbars start one pixel
above their place and settle in (0.12 s), following trigger scale and a held
trigger. Reloads, rebinds and job-change reloads of the same set do not cue.
//xb setflash [on|off] and //xb setsettle [on|off]; both on by default (saved).
Lua simulation only; live testing pending.

2026-11-21: Edit-mode entry and set-switch transition. A slot's dim now eases
instead of snapping: opening the menu dims the slots over 0.15 s, closing
brightens them over 0.1 s, and a set switch or a change in availability
(MP, TP, recast) glides over 0.15 s. The ALL / JOB / JOB/SUB covers fade in
just after the dim starts. A bank that appears when you hold a trigger shows
at once. Opening the menu and a real set change (Share, set chooser) also play
an all-slots glow: every visible slot lights with the pressed-slot border glow
and fades out together over 0.4 s.
//xb dimfade [on|off|<seconds>] and //xb slotwave [on|off|<seconds>|test];
both on by default (saved). Lua simulation only; live testing pending.

2026-11-21: Covers, labels and chat Enter (second pass). Inherited-slot covers
now name your jobs (ALL, WHM, and WHM over SCH on two lines, centred on the
slot) and look recessed the further down the inheritance they come from: on
the JOB/SUB set, JOB covers are one layer down and ALL two; on any other set,
JOB/SUB one, JOB two, ALL three, each a little darker and dimmer. Covers fade
in just after a set switch or menu open and fade out quickly (0.06 s) on set
switch and menu close. In the menu the bank labels and set name brighten by
about as much as the slots dim. The all-slots glow is now 0.9 s at 80% of the
pressed-glow brightness, and opening the set chooser no longer plays it (a
real set change still does). With FFXI chat open, the menu lets go of the
keyboard so typing and Enter reach chat; for 0.3 s after that Enter, further
Enter presses (a held key or a double press) are ignored by both the menu and
the game. //xb coverdepth [on|off], //xb coverlift <px> (default 7; replaced
2026-11-22 by //xb coveroffset),
//xb labellift <0-255|on|off> (default 50). Lua simulation only; live testing pending.

2026-11-22: Edit mode glow and cover polish. The job/subjob cover now reads
/SCH (slash = subjob) on one line like the others; every cover label is
centred on the slot (//xb coveroffset <x> <y> nudges them). Depth steps are
stronger. The menu fade is 0.9 s in and 0.6 s out (//xb dimfade); set switches
and availability changes keep their quick 0.15 s (new //xb dimchange). The
all-slots glow now plays only on a set change. In edit mode every slot's
border eases to a subtle dark amber over the menu fade (//xb editglow
on|off|<alpha>, default 70), and selecting a slot shows the normal press
animation while the amber selection fades in (0.06 s) and out (0.14 s). With
chat open, Esc now closes chat rather than the menu, and the Enter/Esc grace is
0.45 s. Lua simulation only; live testing pending.

2026-11-22: Console, chat keys and small polish. Insert with the menu open
now lets the menu's keyboard block step aside while the console is open, so a
second Insert (Windower's own) closes it. With chat open, the arrow keys go to
chat (message history) instead of the menu, and Esc no longer goes dead after
closing chat. ALL is named in a slightly darker amber (set chooser, menu title,
crossbar cover). Cover labels default to the 1, -3 px offset. The custom action
review screens no longer show the "<set> Crossbar" title. //xb glowfade
<seconds> lets the pressed-slot border glow fade out after release (default 0,
the old cut). Lua simulation only; live testing pending.

2026-11-22: Brighter job sets and a late chat Enter. JOB and JOB/SUB are named
in a slightly brighter amber than other sets (crossbar covers, set chooser,
menu title, the footer set name and the swap screen), with ALL still a little
darker. An Enter that reaches XIV Crossbar a moment after FFXI has already
closed chat (seen after refocusing the window) now still counts as the chat
Enter and no longer selects a menu row. Lua simulation only; live testing
pending.

2026-11-22: Selected slot breathes. In edit mode the slot you have chosen
keeps the faint amber border glow but slowly brightens and fades again (one
breath every 2.4 s, up to +45 alpha), starting from the plain glow each time
you choose a slot. Every other slot stays steady. //xb editbreath on|off, or
//xb editbreath <seconds> [alpha]. Lua simulation only; live testing pending.

2026-12-03: The set follows your avatar. As SMN (or any job with a summon),
the crossbar switches to the set named for an avatar or spirit only once it is
actually out, not when you start casting, so an interrupted summon leaves the
bar alone. When it is released or dies, the bar goes back to Job Default
(after .3 s, so swapping Ifrit for Garuda does not bounce through it). This
happens even if that summon had no set of its own. Menus and the set chooser
are never switched under you; the change waits until they close.
//xb avatarsets on|off | return <set> | delay <seconds>. With it off, the old
switch-on-cast comes back. Lua simulation only; live testing pending.

2026-12-04: Hide sets. Each set can be shown (everywhere), chooser (in the
Options set chooser and its D-pad, but skipped by L2>L1 / R2>R1 cycling) or
hidden (in neither). Hidden sets still work from Switch slots, the avatar
auto-switch and //xb bar, and they all show again while the edit menu is open
so you can still edit them. The ability sets //xb jobsets makes (White Magic,
Rage, Ward, Pet and so on) are hidden unless you show them.
//xb sethide lists this job; //xb sethide <set> hidden|chooser|shown|default;
//xb sethide abilities on|off. Lua simulation only; live testing pending.

2026-12-04: Summoned sets. //xb sethide <set> summoned keeps an avatar's or
spirit's set in the set chooser and L2>L1 / R2>R1 cycling only while that
summon is out, and hides it otherwise. //xb sethide avatars <mode> sets every
avatar and spirit set in the job at once. Lua simulation only; live testing
pending.

2026-12-13: More chooser jumps, either order. Options plus L2 = ALL, L1 = Job
Default, R2 = JOB/SUB (the job/subjob Default set), R1 = the last set in the
chooser list. Press Options first (chooser opens) or hold the trigger first
and tap Options (jumps without opening the chooser). Touchpad heal: R1 +
touchpad toggles /heal; L1 + R1 + touchpad sends /heal on or off to every
client through the Send addon (off if this character is resting). Me preset;
//xb me heal on|off. Lua simulation only; live testing pending.

2026-12-04: Set chooser jumps. While holding Options (set chooser open), L2
jumps straight to All Jobs Default (ALL) and L1 to Job Default (JOB). Nothing
else fires from those presses. //xb chooserjumps on|off. Lua simulation only;
live testing pending.

2026-11-21: Default-set text covers. In the menu, a slot that shows an action
inherited from a default set now says which one in amber text with a black
outline, centred like a recast timer: ALL (All Jobs Default), JOB (Job
Default) or JOB/SUB (the job/subjob Default set). A light dark wash sits
behind the text so the inherited icon stays visible underneath. These replace
the opaque "Default Set" cover pictures on the crossbar. Binding the slot
locally, or closing the menu, removes the cover. Lua simulation only; live
testing pending.

2026-11-21: Basic set hidden by default. Basic works like any set you create
(it inherits JOB/SUB, then JOB, then ALL, and nothing inherits from it), so
it now stays out of the set chooser, Switch / Quick Switch lists, set cycling
and startup fallbacks unless you turn it on. Hiding never deletes it: if it
holds bindings, a chat line says so at load. //xb basicset [on|off] and
//xb sharedset [on|off] show or hide Basic and Shared (saved as BasicSet /
SharedSet in settings.xml). Shoulder banks keep using Shared either way.
Creating a set named Basic or Shared while it is hidden explains how to show
it; "Main" (Basic's name in the XI display preset) can't be used for a new
set. Lua simulation only; live testing pending.

2026-11-21: Polish batch from A's live notes.
- Insert opens the Windower console even while an XIV Crossbar menu has the
  keyboard (the menu blocks keys while you navigate; Insert now toggles the
  console directly).
- Default-set covers: the text is slightly see-through (alpha 200), and
  JOB/SUB is two centred lines, JOB over SUB.
- Trust Controls: Start uses the same assist icon as Ready, and a toggle slot
  plays the success flash once when it changes face (Ready <-> Stand Down,
  Start <-> Stop).
- Set switch settle is off by default (//xb setsettle on to use it); the set
  name flash stays on.
- Switch / Quick Switch: ALL uses the face-button picture like any set
  without its own icon.
