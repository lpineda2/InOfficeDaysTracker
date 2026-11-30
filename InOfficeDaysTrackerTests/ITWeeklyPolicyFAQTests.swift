//
//  ITWeeklyPolicyFAQTests.swift
//  InOfficeDaysTrackerTests
//
//  Pins the weekly evaluator to the written IT in-office FAQ
//  (see docs/specs/holiday-anchor-day-waiver.md, section 2 and AC1-AC9).
//
//  These are characterization tests: they describe the policy as published and
//  should pass against the current evaluator. A failure here means the app
//  disagrees with the policy, not that the test is stale.
//

import XCTest
@testable import InOfficeDaysTracker

final class ITWeeklyPolicyFAQTests: XCTestCase {

    // MARK: - Fixtures

    private var calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 1 // Sunday
        cal.timeZone = TimeZone(identifier: "America/New_York") ?? .current
        return cal
    }()

    private func date(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day))!
    }

    /// The IT policy: 3 days, Monday-or-Friday anchor, 2 PTO days absorbed,
    /// every holiday reduces the goal, and a holiday waives the anchor.
    private var itPolicy: WeeklyPolicy {
        WeeklyPolicy(
            weeklyMinimumDays: 3,
            anchorDayGroups: [[.monday, .friday]],
            honorsHolidaysAndPTO: true,
            unavailabilityAllowance: 2,
            holidayAllowance: 0,
            waivesAnchorDaysOnHolidayWeeks: true
        )
    }

    private func evaluate(
        inOffice: [Date],
        pto: [Date] = [],
        holidays: [Date] = [],
        reference: Date,
        evaluationDate: Date? = nil,
        policy: WeeklyPolicy? = nil
    ) -> WeeklyComplianceResult {
        WeeklyComplianceEvaluator.evaluate(
            policy: policy ?? itPolicy,
            weekContaining: reference,
            inOfficeDates: inOffice,
            evaluationDate: evaluationDate ?? reference,
            unavailableDates: pto + holidays,
            holidayDates: holidays,
            calendar: calendar
        )
    }

    // A week with no holiday: Mon Sep 14 - Fri Sep 18, 2026.
    private var normalMon: Date { date(9, 14) }
    private var normalTue: Date { date(9, 15) }
    private var normalWed: Date { date(9, 16) }
    private var normalThu: Date { date(9, 17) }
    private var normalFri: Date { date(9, 18) }

    // MARK: - AC1-AC3: one holiday, any weekday -> 2 days, anchor waived

    func testThursdayHolidayRequiresTwoDaysAndWaivesAnchor() {
        // Thanksgiving week: Thu Nov 26, 2026.
        let result = evaluate(
            inOffice: [date(11, 24), date(11, 25)],
            holidays: [date(11, 26)],
            reference: date(11, 23),
            evaluationDate: date(11, 27)
        )
        XCTAssertEqual(result.requiredDays, 2)
        XCTAssertTrue(result.anchorDaysSatisfied, "A holiday waives Monday/Friday for the week")
        XCTAssertEqual(result.status, .complete)
    }

    func testMondayHolidayRequiresTwoDaysAndWaivesAnchor() {
        // Labor Day: Mon Sep 7, 2026.
        let result = evaluate(
            inOffice: [date(9, 8), date(9, 9)],
            holidays: [date(9, 7)],
            reference: date(9, 8),
            evaluationDate: date(9, 11)
        )
        XCTAssertEqual(result.requiredDays, 2)
        XCTAssertTrue(result.anchorDaysSatisfied)
        XCTAssertEqual(result.status, .complete)
    }

    func testFridayHolidayRequiresTwoDaysAndWaivesAnchor() {
        // Christmas observed: Fri Dec 25, 2026.
        let result = evaluate(
            inOffice: [date(12, 22), date(12, 23)],
            holidays: [date(12, 25)],
            reference: date(12, 22),
            evaluationDate: date(12, 24)
        )
        XCTAssertEqual(result.requiredDays, 2)
        XCTAssertTrue(result.anchorDaysSatisfied)
        XCTAssertEqual(result.status, .complete)
    }

    // MARK: - AC4: the PTO table (1-2 = 3, 3 = 2, 4 = 1, 5 = 0)

    func testPTOTableMatchesTheFAQ() {
        // Days taken as PTO, in an order that never repeats a day.
        let ptoOrder = [normalTue, normalWed, normalThu, normalMon, normalFri]
        let expectedRequired = [3, 3, 2, 1, 0]

        for count in 1...5 {
            let result = evaluate(
                inOffice: [],
                pto: Array(ptoOrder.prefix(count)),
                reference: normalMon
            )
            XCTAssertEqual(
                result.requiredDays,
                expectedRequired[count - 1],
                "\(count) PTO day(s) should require \(expectedRequired[count - 1]) office day(s)"
            )
        }
    }

    // MARK: - AC5-AC6: PTO on Monday and/or Friday

    func testPTOOnMondayStillRequiresFriday() {
        let result = evaluate(
            inOffice: [normalTue, normalWed, normalThu],
            pto: [normalMon],
            reference: normalMon,
            evaluationDate: normalThu
        )
        XCTAssertEqual(result.requiredDays, 3)
        XCTAssertFalse(result.anchorDaysSatisfied, "PTO on Monday leaves Friday as the anchor")
        XCTAssertEqual(result.status, .needsAnchorDay)
    }

    func testPTOOnMondayIsSatisfiedByAttendingFriday() {
        let result = evaluate(
            inOffice: [normalTue, normalWed, normalFri],
            pto: [normalMon],
            reference: normalMon,
            evaluationDate: normalFri
        )
        XCTAssertEqual(result.status, .complete)
    }

    func testPTOOnMondayAndFridayRequiresTuesdayWednesdayThursday() {
        let result = evaluate(
            inOffice: [normalTue, normalWed, normalThu],
            pto: [normalMon, normalFri],
            reference: normalMon,
            evaluationDate: normalFri
        )
        XCTAssertEqual(result.requiredDays, 3, "Two PTO days are absorbed")
        XCTAssertTrue(result.anchorDaysSatisfied, "Both anchor days are excused")
        XCTAssertEqual(result.status, .complete)
    }

    // MARK: - AC7: Monday and Friday together are allowed

    func testAttendingBothMondayAndFridayIsAllowed() {
        let result = evaluate(
            inOffice: [normalMon, normalThu, normalFri],
            reference: normalMon,
            evaluationDate: normalFri
        )
        XCTAssertEqual(result.status, .complete)
    }

    // MARK: - AC8: weeks are independent

    func testAttendanceDoesNotCarryOverToTheNextWeek() {
        // A full week in the office (Sep 7-11) must not count toward Sep 14-18.
        let previousWeek = (7...11).map { date(9, $0) }
        let result = evaluate(
            inOffice: previousWeek,
            reference: normalMon,
            evaluationDate: normalMon
        )
        XCTAssertEqual(result.officeDaysCompleted, 0)
        XCTAssertEqual(result.requiredDays, 3)
        XCTAssertNotEqual(result.status, .complete)
    }

    // MARK: - AC9: cases the FAQ does not state (current behavior, extrapolation)
    //
    // The FAQ is silent on two holidays in one week and on a holiday plus PTO.
    // These pin what the app does today so a change is deliberate. They are NOT
    // statements of policy. See issue #9 item 2.

    func testTwoHolidaysReduceTheGoalByTwoAndWaiveAnchor() {
        let result = evaluate(
            inOffice: [date(11, 24)],
            holidays: [date(11, 25), date(11, 26)],
            reference: date(11, 23),
            evaluationDate: date(11, 27)
        )
        XCTAssertEqual(result.requiredDays, 1)
        XCTAssertTrue(result.anchorDaysSatisfied)
    }

    func testHolidayPlusOnePTODayOnlyCountsTheHoliday() {
        // One PTO day is inside the allowance of 2, so only the holiday reduces the goal.
        let result = evaluate(
            inOffice: [date(11, 25), date(11, 27)],
            pto: [date(11, 24)],
            holidays: [date(11, 26)],
            reference: date(11, 23),
            evaluationDate: date(11, 27)
        )
        XCTAssertEqual(result.requiredDays, 2)
        XCTAssertTrue(result.anchorDaysSatisfied)
    }
}
