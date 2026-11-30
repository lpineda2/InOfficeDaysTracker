//
//  WeeklyPolicyStarterTests.swift
//  InOfficeDaysTrackerTests
//
//  Tests for the weekly starting preset (G5) and the holiday-calendar
//  placement rule (G4). See docs/specs/holiday-anchor-day-waiver.md, AC10-AC18.
//

import XCTest
import CoreLocation
@testable import InOfficeDaysTracker

final class WeeklyPolicyStarterTests: XCTestCase {

    // MARK: - Fixtures

    /// The IT FAQ policy, written out field by field, independent of the preset.
    /// `ITWeeklyPolicyFAQTests` proves the evaluator matches the FAQ for these values.
    private var faqPolicy: WeeklyPolicy {
        WeeklyPolicy(
            weeklyMinimumDays: 3,
            anchorDayGroups: [[.monday, .friday]],
            honorsHolidaysAndPTO: true,
            unavailabilityAllowance: 2,
            holidayAllowance: 0,
            waivesAnchorDaysOnHolidayWeeks: true
        )
    }

    private func settings(cadence: TrackingCadence, policy: WeeklyPolicy = WeeklyPolicy()) -> AppSettings {
        var settings = AppSettings()
        settings.trackingCadence = cadence
        settings.weeklyPolicy = policy
        return settings
    }

    // MARK: - AC14: first switch to weekly applies the preset

    func testSwitchingMonthlyToWeeklyAppliesThePresetToAStockPolicy() {
        let result = settings(cadence: .monthly).changingTrackingCadence(to: .weekly)
        XCTAssertEqual(result.trackingCadence, .weekly)
        XCTAssertEqual(result.weeklyPolicy, .threeDayMondayFridayStarter)
    }

    func testSwitchingMonthlyToBothAppliesThePresetToAStockPolicy() {
        let result = settings(cadence: .monthly).changingTrackingCadence(to: .both)
        XCTAssertEqual(result.trackingCadence, .both)
        XCTAssertEqual(result.weeklyPolicy, .threeDayMondayFridayStarter)
    }

    // MARK: - AC15: a customized policy is never overwritten

    func testCustomizedPolicyIsLeftAlone() {
        let customizations: [(String, (inout WeeklyPolicy) -> Void)] = [
            ("minimum days", { $0.weeklyMinimumDays = 4 }),
            ("anchor days", { $0.anchorDayGroups = [[.friday]] }),
            ("required days", { $0.requiredWeekdays = [.wednesday] }),
            ("time away on", { $0.honorsHolidaysAndPTO = true }),
            ("PTO allowance", { $0.unavailabilityAllowance = 1 }),
            ("holiday allowance", { $0.holidayAllowance = 1 }),
            ("anchor waiver", { $0.waivesAnchorDaysOnHolidayWeeks = true }),
            ("effective date", { $0.effectiveStartDate = Date(timeIntervalSince1970: 1_800_000_000) })
        ]

        for (name, change) in customizations {
            var custom = WeeklyPolicy()
            change(&custom)
            let result = settings(cadence: .monthly, policy: custom).changingTrackingCadence(to: .weekly)
            XCTAssertEqual(result.weeklyPolicy, custom, "Changing \(name) should keep the user's policy")
        }
    }

    // MARK: - AC16: moves that don't start weekly tracking change nothing

    func testSwitchingBetweenCadencesThatAlreadyIncludeWeeklyKeepsThePolicy() {
        let weeklyToBoth = settings(cadence: .weekly).changingTrackingCadence(to: .both)
        XCTAssertEqual(weeklyToBoth.weeklyPolicy, WeeklyPolicy())

        let bothToWeekly = settings(cadence: .both).changingTrackingCadence(to: .weekly)
        XCTAssertEqual(bothToWeekly.weeklyPolicy, WeeklyPolicy())
    }

    func testSwitchingToMonthlyDoesNotApplyThePreset() {
        let result = settings(cadence: .weekly).changingTrackingCadence(to: .monthly)
        XCTAssertEqual(result.trackingCadence, .monthly)
        XCTAssertEqual(result.weeklyPolicy, WeeklyPolicy())
    }

    func testChangingCadenceLeavesEveryOtherSettingAlone() {
        var original = settings(cadence: .monthly)
        original.monthlyGoal = 11
        original.autoCalculateGoal = true
        original.officeAddress = "123 Example St"

        let result = original.changingTrackingCadence(to: .weekly)
        XCTAssertEqual(result.monthlyGoal, 11)
        XCTAssertTrue(result.autoCalculateGoal)
        XCTAssertEqual(result.officeAddress, "123 Example St")
        XCTAssertEqual(result.holidayCalendar, original.holidayCalendar)
    }

    // MARK: - AC17: the preset is the FAQ policy

    func testPresetMatchesTheFAQPolicyExactly() {
        XCTAssertEqual(WeeklyPolicy.threeDayMondayFridayStarter, faqPolicy)
    }

    func testPresetGivesTwoDaysAndNoAnchorInAHolidayWeek() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .current
        func day(_ d: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 11, day: d))! }

        let result = WeeklyComplianceEvaluator.evaluate(
            policy: .threeDayMondayFridayStarter,
            weekContaining: day(23),
            inOfficeDates: [day(24), day(25)],
            evaluationDate: day(27),
            unavailableDates: [day(26)],
            holidayDates: [day(26)],
            calendar: calendar
        )
        XCTAssertEqual(result.requiredDays, 2)
        XCTAssertTrue(result.anchorDaysSatisfied)
        XCTAssertEqual(result.status, .complete)
    }

    // MARK: - AC18: no change to defaults or decoding

    func testStockWeeklyPolicyDefaultsAreUnchanged() {
        let stock = WeeklyPolicy()
        XCTAssertEqual(stock.weeklyMinimumDays, 3)
        XCTAssertEqual(stock.anchorDayGroups, [[.monday, .friday]])
        XCTAssertFalse(stock.honorsHolidaysAndPTO)
        XCTAssertEqual(stock.unavailabilityAllowance, 0)
        XCTAssertEqual(stock.holidayAllowance, 0)
        XCTAssertFalse(stock.waivesAnchorDaysOnHolidayWeeks)
    }

    func testSettingsSavedBeforeWeeklyTrackingStillDecodeWithStockDefaults() throws {
        let data = try JSONEncoder().encode(AppSettings())
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        json.removeValue(forKey: "trackingCadence")
        json.removeValue(forKey: "weeklyPolicy")
        let oldData = try JSONSerialization.data(withJSONObject: json)

        let decoded = try JSONDecoder().decode(AppSettings.self, from: oldData)
        XCTAssertEqual(decoded.trackingCadence, .monthly)
        XCTAssertEqual(decoded.weeklyPolicy, WeeklyPolicy())
    }

    // MARK: - AC10-AC12: where the holiday calendar row appears

    func testHolidayCalendarIsReachableInWeeklyCadenceWhateverTheMonthlySetting() {
        XCTAssertEqual(TrackingCadence.weekly.holidayCalendarPlacement(autoCalculateGoal: false), .afterWeeklyPolicy)
        XCTAssertEqual(TrackingCadence.weekly.holidayCalendarPlacement(autoCalculateGoal: true), .afterWeeklyPolicy)
    }

    func testHolidayCalendarAppearsOnceInBothCadence() {
        XCTAssertEqual(TrackingCadence.both.holidayCalendarPlacement(autoCalculateGoal: true), .afterWeeklyPolicy)
        XCTAssertEqual(TrackingCadence.both.holidayCalendarPlacement(autoCalculateGoal: false), .afterWeeklyPolicy)
    }

    func testMonthlyCadenceKeepsTheCalendarWithTheAutoCalculatedGoal() {
        XCTAssertEqual(TrackingCadence.monthly.holidayCalendarPlacement(autoCalculateGoal: true), .withMonthlyGoal)
    }

    func testHolidayCalendarIsHiddenWhenNothingUsesIt() {
        XCTAssertEqual(TrackingCadence.monthly.holidayCalendarPlacement(autoCalculateGoal: false), .hidden)
    }
}
