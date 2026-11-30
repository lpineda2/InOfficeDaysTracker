# Delta spec: weekly policy alignment with the IT in-office FAQ

- **Status:** Draft v2 (2026-11-30). All open questions resolved. Implemented on
  `feature/weekly-starter-preset-and-calendar-access`; automated tests pass. Verified by hand on
  iPhone 16 Pro, iOS 18.6 (2026-11-30): AC10, AC11 (with auto-calculate on and off), AC12,
  AC13, and the G5 preset (stock policy, then Monthly to Weekly, showed time-away on, PTO 2,
  holidays 0, waiver on). Not checked on a device or simulator: AC15 (unit tests only),
  VoiceOver for the row in its new position, and the widget. Rewritten after reading the primary sources.
  v1 assumed a narrower holiday rule and proposed a new setting (Option B); withdrawn, confirmed 2026-11-30.
- **Branch:** `feature/weekly-starter-preset-and-calendar-access` (spec started on `feature/holiday-anchor-delta-spec`)
- **Related:** issue #9 (waiver gating, multi-holiday weeks, week-isolation test), #6 (business travel)
- **Code:** `Models/WeeklyPolicy.swift`, `Models/WeeklyComplianceEvaluator.swift`
- **Tests:** `InOfficeDaysTrackerTests/AnchorDayExcusalTests.swift`, `PTOHolidayAdjustmentTests.swift`

> **About this format.** A delta spec covers one change to shipped behavior: the source
> rule, what the app does today, what should change, and testable acceptance criteria.
> Write it *before* editing code. Skip it for typos, copy tweaks and obvious one-line fixes.

## 1. Source of truth

Precedence, highest first. Hybrid associates only; resident (80%) and remote are exempt.

1. **IT Associate In-Office Expectations FAQ.pdf**, attached to Andy Zolper's 2026-08-18
   email "PLEASE READ: In-Office Changes Coming Soon". Read directly. Full enforcement
   from Mon 2026-09-14 (soft launch Sept 1-13).
2. **Andy Zolper, IT-ALL Teams thread "In-Office Expectations"**, 2026-11-20: asked
   whether the FAQ's Thanksgiving-week rule (2 days, Mon/Fri waived) still holds, he
   answered "yes that document is correct for IT". Verified directly in Teams.
3. **Same thread, 2026-06-16 replies** (holiday and PTO scenarios), relayed through a
   Copilot export, not verified by me. Its holiday wording only names Mon/Fri holidays and
   is superseded by the FAQ. Andy also said (2026-08-06, relayed) that IT guidance differs
   from the corporate RJ FAQ because of space.

Key FAQ text:

- "If a week includes one holiday, associates are expected to be in the office two days
  that week, and the Monday/Friday requirement is waived."
- PTO (sick, vacation) in the week: 1 day = 3, 2 days = 3, 3 days = 2, 4 days = 1,
  5 days = no requirement.
- PTO on Mon or Fri: come in the other of the two, still 3 days. PTO on both: Tue/Wed/Thu.
- Each week is evaluated independently; nothing carries over. Three is a minimum, and
  Monday plus Friday together is allowed.
- Approved business travel counts toward the requirement.

## 2. Intended behavior (IT)

| Week contains | Required days | Mon-or-Fri anchor |
|---|---|---|
| Nothing | 3 | At least one |
| One holiday, any weekday | 2 | **Waived** |
| 1-2 PTO days | 3 | Required unless PTO covers it (below) |
| 3 / 4 / 5 PTO days | 2 / 1 / 0 | As above |
| PTO on Mon xor Fri | 3 | The other day |
| PTO on Mon and Fri | 3 (Tue, Wed, Thu) | Excused |
| 2+ holidays, or holiday plus PTO | **Not stated** | **Not stated** |

Holiday and PTO are separate in the FAQ (the June HR table folded holidays into PTO; the
FAQ does not). Which days count as company holidays is also not stated in the sources; Luis
confirmed (2026-11-30) that the app's NYSE default is correct for RJ IT.

## 3. Current behavior versus the source

With `honorsHolidaysAndPTO` on, `unavailabilityAllowance` 2, `holidayAllowance` 0,
`waivesAnchorDaysOnHolidayWeeks` on, weekly minimum 3 and anchor `[[.monday, .friday]]`,
the evaluator matches every stated row by my reading of the code. Not every row has a test
yet (section 5). The existing any-holiday waiver is the correct IT behavior.

v1 wrongly called that waiver "too lenient" and said a Wed/Thu holiday keeps the anchor.
Both were based on excerpts that showed only the Mon/Fri case.

Remaining gaps:

| # | Gap | Effect |
|---|---|---|
| G3 | The waiver is consulted only when `honorsHolidaysAndPTO` is on (#9 item 1). | Low for IT, since time-away handling is always on there. |
| G4 | In Weekly cadence there is no way to view or edit the holiday calendar. `PolicySettingsView` links to it only for Monthly with auto-calculate; `WeeklyPolicySettingsView` has no link. The evaluator still reads `settings.holidayCalendar` (default NYSE). | Weekly users get holiday-reduced weeks from a calendar they cannot see or customize. |
| G5 | New weekly users start with `WeeklyPolicy()` defaults (time-away off, allowance 0, waiver off), which do **not** match IT. | Matching IT takes four settings changes. |

## 4. Proposed change

- **No evaluator change for IT.** v1's Option B (new Bool) is withdrawn.
  That also means no Codable migration and no widget-target impact.
- **Add regression tests** that encode the FAQ, so the behavior is pinned to its source.
- **G4 (decided 2026-11-30): the holiday calendar must be viewable and editable
  regardless of tracking cadence.** In `PolicySettingsView`, the
  Holiday Calendar row appears once, right below the Weekly Policy row, for any cadence
  that includes Weekly. Monthly-only keeps it where it was (with the auto-calculated
  goal); Monthly with a manual goal still hides it. The rule is
  `TrackingCadence.holidayCalendarPlacement(autoCalculateGoal:)`.
  `HolidaySettingsView` is unchanged.
- **G5 (decided 2026-11-30): new weekly users start from an IT-style preset.**
  - Add a static preset on `WeeklyPolicy` with a generic name (for example
    `threeDayMondayFridayStarter`): minimum 3, anchor `[[.monday, .friday]]`,
    `honorsHolidaysAndPTO` on, `unavailabilityAllowance` 2, `holidayAllowance` 0,
    `waivesAnchorDaysOnHolidayWeeks` on, no effective dates. The name does not mention RJ.
  - Apply it in `PolicySettingsView.saveTrackingCadence` when the cadence changes from
    Monthly to one that includes Weekly **and** the saved `weeklyPolicy` still equals
    `WeeklyPolicy()` (never customized). A customized policy is never overwritten.
  - No new persisted fields and no change to the `WeeklyPolicy()` initializer defaults or
    to decoding, so existing users and saved data are unaffected (see `lessons.md`).
  - Known trade-off: a user who deliberately kept the stock defaults and later switches
    Monthly to Weekly gets the preset. They can change it in Weekly Policy.

## 5. Acceptance criteria (tests to add)

Policy as in section 3. Weeks: Sept 7-11 2026 (Mon Sep 7 holiday), Nov 23-27 (Thu Nov 26
holiday), Dec 21-25 (Fri Dec 25 holiday).

| AC | Given | Expect |
|---|---|---|
| AC1 | Holiday Thu Nov 26; in office Tue, Wed | Required 2; anchor satisfied; complete |
| AC2 | Holiday Mon Sep 7; in office Tue, Wed | Same |
| AC3 | Holiday Fri Dec 25; in office Tue, Wed | Same |
| AC4 | 1, 2, 3, 4, 5 PTO days (no holiday) | Required 3, 3, 2, 1, 0 |
| AC5 | PTO Mon; in office Tue, Wed, Thu | Anchor not satisfied (Friday needed) |
| AC6 | PTO Mon and Fri; in office Tue, Wed, Thu | Complete |
| AC7 | In office Mon, Thu, Fri | Complete |
| AC8 | Short week followed by a normal week | Second week evaluates independently (#9 item 3) |
| AC9 | Two holidays; holiday plus PTO | Pin current behavior, labeled an extrapolation (decided 2026-11-30, #9 item 2) |
| AC10 | Cadence Weekly | Holiday Calendar row is visible and opens `HolidaySettingsView` |
| AC11 | Cadence Monthly & Weekly, auto-calculate on | Holiday Calendar row appears exactly once |
| AC12 | Cadence Monthly, auto-calculate off | No Holiday Calendar row (calendar unused) |
| AC13 | Change the preset or exclude a holiday while on Weekly | Weekly requirement for an affected week updates without relaunch (verify manually; `AppData.getHolidays(inWeekOf:)` reads settings live) |
| AC14 | Monthly to Weekly (or to Both), `weeklyPolicy == WeeklyPolicy()` | `weeklyPolicy` equals the preset |
| AC15 | Monthly to Weekly, `weeklyPolicy` customized (any field differs) | `weeklyPolicy` unchanged |
| AC16 | Weekly to Both, or Both to Weekly | `weeklyPolicy` unchanged |
| AC17 | The preset versus the FAQ policy written out field by field | Equal, and one Thanksgiving-week scenario run on the preset gives 2 days with the anchor waived. AC1 to AC6 already prove the evaluator for those values. |
| AC18 | Persisted settings JSON saved before this change | Decodes identically; `WeeklyPolicy()` defaults and decoding untouched |

Manual check for G5: after the switch, the Weekly Policy screen shows time-away on with
allowances 2 and 0, and the dashboard "time away" discovery prompt does not appear
(`honorsHolidaysAndPTO` is already on). Confirm the user can still find what time-away
handling does from the Weekly Policy screen.

## 6. Impact checks

- **Privacy:** none. Tests plus a navigation-row visibility change; no network, location,
  calendar-permission or storage change. G5 may touch existing local settings values only.
- **Widget duplication:** G5 and G4 helpers go in new app-only files (the project uses
  file-system-synchronized groups, so a new file joins the app target only). No shared
  model file (`WeeklyPolicy.swift`, `AppSettings.swift`, `WeeklyComplianceEvaluator.swift`)
  is edited, so there is no widget copy to sync. Still build both paths and say so in the summary.
- **Accessibility:** G4 reuses the existing row (`DesignTokens`, existing label). Confirm
  VoiceOver reads it in the new position. G5 control needs a label and hint.
- **Release:** G4 and G5 are user-visible; a What's New entry (`weeklyStarterPreset`, 1.17.2)
  is added. Ships as 1.17.2 for TestFlight device validation (version bump in commit 5322943);
  no Fastlane or signing change. 1.17.2 (1) is already on TestFlight and has not been submitted
  for App Store review; later TestFlight uploads get a higher build number.
- **Validation:** `./scripts/test.sh` and the `xcodebuild` command from CLAUDE.md.

## 7. Out of scope

Business travel (#6; the FAQ confirms travel counts), `.both` cadence (#7). One-off
org-level waivers (leadership waived the Friday after Thanksgiving, which is not a
company holiday) cannot be expressed: custom holidays are fixed month/day.

## 8. Open questions

1. ~~Confirm withdrawing Option B.~~ Resolved: withdrawn (Luis, 2026-11-30).
2. ~~G4~~ Resolved: calendar viewable regardless of cadence (section 4).
3. ~~G5 form~~ Resolved: starting preset applied on first switch to a weekly cadence (section 4).
4. ~~Two holidays, holiday plus PTO~~ Resolved: accept current behavior as an extrapolation (AC9).
5. ~~Which holidays does RJ IT recognize?~~ Resolved: NYSE default is correct (not source-verified).
