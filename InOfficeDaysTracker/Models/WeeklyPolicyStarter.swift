//
//  WeeklyPolicyStarter.swift
//  InOfficeDaysTracker
//
//  Starting-point weekly policy for people who switch to weekly tracking, and
//  the rule for where the holiday calendar is shown.
//
//  Lives in its own app-only file on purpose: `WeeklyPolicy.swift` and
//  `AppSettings.swift` are compiled into the widget too, and nothing here is
//  needed there. Nothing in this file changes how settings are stored or
//  decoded, so existing saved data is unaffected.
//  See docs/specs/holiday-anchor-day-waiver.md (G4, G5).
//

import Foundation

extension WeeklyPolicy {

    /// A common hybrid pattern: three office days a week with one on Monday or
    /// Friday, two PTO days absorbed before the goal drops, every company
    /// holiday lowering the goal, and a holiday week waiving the anchor day.
    ///
    /// Deliberately generic (no employer name). It is a starting point that
    /// the user can change in Weekly Policy.
    static var threeDayMondayFridayStarter: WeeklyPolicy {
        WeeklyPolicy(
            weeklyMinimumDays: 3,
            anchorDayGroups: [[.monday, .friday]],
            honorsHolidaysAndPTO: true,
            unavailabilityAllowance: 2,
            holidayAllowance: 0,
            waivesAnchorDaysOnHolidayWeeks: true
        )
    }
}

extension AppSettings {

    /// Settings after the user changes their tracking cadence.
    ///
    /// When someone moves from a monthly-only cadence to one that includes
    /// weekly tracking, and their weekly policy is still the untouched stock
    /// default, it is replaced with `WeeklyPolicy.threeDayMondayFridayStarter`.
    /// A policy the user has changed in any way is never overwritten, and
    /// switching between cadences that already include weekly changes nothing.
    func changingTrackingCadence(to newCadence: TrackingCadence) -> AppSettings {
        var updated = self
        updated.trackingCadence = newCadence

        let isStartingWeekly = !trackingCadence.includesWeekly && newCadence.includesWeekly
        if isStartingWeekly && weeklyPolicy == WeeklyPolicy() {
            updated.weeklyPolicy = .threeDayMondayFridayStarter
        }
        return updated
    }
}

/// Where the Holiday Calendar row appears on the Goals screen.
enum HolidayCalendarPlacement: Equatable {
    /// Right below the Weekly Policy row (any cadence that includes weekly).
    case afterWeeklyPolicy
    /// Inside the monthly goal section (monthly only, auto-calculate on).
    case withMonthlyGoal
    /// Not shown: nothing in the current setup uses the calendar.
    case hidden
}

extension TrackingCadence {

    /// The holiday calendar drives weekly requirements as well as the monthly
    /// auto-calculated goal, so it must be reachable whenever either uses it.
    /// It is placed once, so Monthly & Weekly never shows it twice.
    func holidayCalendarPlacement(autoCalculateGoal: Bool) -> HolidayCalendarPlacement {
        if includesWeekly { return .afterWeeklyPolicy }
        if includesMonthly && autoCalculateGoal { return .withMonthlyGoal }
        return .hidden
    }
}
