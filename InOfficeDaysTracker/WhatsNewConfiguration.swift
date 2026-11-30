//
//  WhatsNewConfiguration.swift
//  InOfficeDaysTracker
//
//  WhatsNew configuration for showcasing new features
//

import SwiftUI
import WhatsNewKit

struct WhatsNewConfiguration {

    // MARK: - Version 1.17.2: Weekly Starter Preset

    /// The WhatsNew instance for version 1.17.2 weekly starter preset and
    /// holiday calendar visibility. See docs/specs/holiday-anchor-day-waiver.md (G4, G5).
    ///
    /// The preset only applies when someone switches from Monthly to a cadence
    /// that includes Weekly while their weekly policy is still untouched, so
    /// the copy explains it for people who will hit that change silently.
    static var weeklyStarterPreset: WhatsNew {
        WhatsNew(
            version: "1.17.2",
            title: WhatsNew.Title(
                text: "A Better Start for Weekly Tracking",
                foregroundColor: DesignTokens.textPrimary
            ),
            features: [
                // Starter preset
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "wand.and.stars",
                        foregroundColor: DesignTokens.cyanAccent
                    ),
                    title: "A Common Hybrid Starting Point",
                    subtitle: "Switching to Weekly now starts you at 3 office days a week, with one on Monday or Friday, and PTO and holidays lowering your goal"
                ),

                // Customization is preserved
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "slider.horizontal.3",
                        foregroundColor: DesignTokens.successGreen
                    ),
                    title: "Your Own Settings Stay Put",
                    subtitle: "A weekly policy you've already changed is never overwritten. Adjust the starting point in Settings → Goals & Policy → Weekly Policy"
                ),

                // Holiday calendar visibility
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "calendar.badge.exclamationmark",
                        foregroundColor: DesignTokens.orangeAccent
                    ),
                    title: "Holiday Calendar in Weekly Tracking",
                    subtitle: "See and manage your company holidays whenever weekly tracking is on, right below the Weekly Policy row"
                )
            ],
            primaryAction: WhatsNew.PrimaryAction(
                title: "Got It",
                backgroundColor: .accentColor,
                foregroundColor: .white,
                hapticFeedback: .notification(.success),
                onDismiss: {
                    debugLog("✅", "[WhatsNew] Weekly starter preset showcase dismissed")
                }
            )
        )
    }

    // MARK: - Version 1.16.0: Time Away

    /// The WhatsNew instance for version 1.16.0 PTO/holiday handling.
    ///
    /// Weekly tracking shipped in 1.15.0 without any notion of time off, so
    /// existing weekly users have no reason to revisit their policy settings.
    /// This is the main way they'll learn the capability exists.
    static var weeklyTimeAway: WhatsNew {
        WhatsNew(
            version: "1.16.0",
            title: WhatsNew.Title(
                text: "Weekly Goals Understand Time Off",
                foregroundColor: DesignTokens.textPrimary
            ),
            features: [
                // Goal reduction
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "calendar.badge.minus",
                        foregroundColor: DesignTokens.cyanAccent
                    ),
                    title: "PTO Lowers Your Weekly Goal",
                    subtitle: "Vacation, sick days, and company holidays can reduce that week's office-day goal instead of counting against you"
                ),

                // Anchor-day excusal
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "flag.slash.fill",
                        foregroundColor: DesignTokens.orangeAccent
                    ),
                    title: "Anchor Days Are Excused",
                    subtitle: "Away on your anchor day? The app expects the other one—or waives the rule if you're out for both"
                ),

                // Where to turn it on
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "slider.horizontal.3",
                        foregroundColor: DesignTokens.successGreen
                    ),
                    title: "Off Until You Turn It On",
                    subtitle: "Your goals don't change unless you enable this. Find it in Settings → Goals & Policy → Weekly Policy → PTO & Holidays"
                )
            ],
            primaryAction: WhatsNew.PrimaryAction(
                title: "Got It",
                backgroundColor: .accentColor,
                foregroundColor: .white,
                hapticFeedback: .notification(.success),
                onDismiss: {
                    debugLog("✅", "[WhatsNew] Weekly time-away showcase dismissed")
                }
            )
        )
    }

    // MARK: - Version 1.15.0: Weekly Hybrid Policies

    /// The WhatsNew instance for version 1.15.0 weekly hybrid policy support
    static var weeklyHybridPolicy: WhatsNew {
        WhatsNew(
            version: "1.15.0",
            title: WhatsNew.Title(
                text: "Weekly Hybrid Policies",
                foregroundColor: DesignTokens.textPrimary
            ),
            features: [
                // Weekly tracking mode
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "calendar.badge.clock",
                        foregroundColor: DesignTokens.cyanAccent
                    ),
                    title: "Weekly Tracking Mode",
                    subtitle: "Set a minimum number of in-office days per week—track weekly alongside or instead of monthly"
                ),

                // Anchor-day rules
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "flag.fill",
                        foregroundColor: DesignTokens.orangeAccent
                    ),
                    title: "Anchor-Day Rules",
                    subtitle: "Require at least one office day on key days, such as Monday or Friday"
                ),

                // Weekly compliance on the dashboard
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "checkmark.seal.fill",
                        foregroundColor: DesignTokens.successGreen
                    ),
                    title: "Weekly Compliance",
                    subtitle: "See this week's status on your dashboard, with guidance on what's still needed to finish the week"
                ),

                // Monthly stays the default
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "calendar",
                        foregroundColor: DesignTokens.purpleAccent
                    ),
                    title: "Monthly Stays the Default",
                    subtitle: "Nothing changes unless you opt in. Switch anytime in Settings → Goals & Policy → Tracking Cadence → Weekly or Both"
                )
            ],
            primaryAction: WhatsNew.PrimaryAction(
                title: "Configure in Settings",
                backgroundColor: .accentColor,
                foregroundColor: .white,
                hapticFeedback: .notification(.success),
                onDismiss: {
                    debugLog("✅", "[WhatsNew] Weekly hybrid policy showcase dismissed")
                }
            )
        )
    }

    // MARK: - Version 1.9.0: Auto-Calculate Office Days
    
    /// The WhatsNew instance for version 1.9.0 auto-calculate office days
    static var autoCalculateGoal: WhatsNew {
        WhatsNew(
            version: "1.9.0",
            title: WhatsNew.Title(
                text: "Smart Goal Calculation",
                foregroundColor: DesignTokens.textPrimary
            ),
            features: [
                // Auto-Calculate Feature
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "function",
                        foregroundColor: DesignTokens.cyanAccent
                    ),
                    title: "Auto-Calculate Goals",
                    subtitle: "Set your company's hybrid policy and let the app calculate your required office days automatically"
                ),
                
                // Holiday Calendar
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "calendar.badge.clock",
                        foregroundColor: DesignTokens.orangeAccent
                    ),
                    title: "Holiday Calendar",
                    subtitle: "Built-in US holiday presets (NYSE, Federal). Customize to match your company"
                ),
                
                // PTO Tracking
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "figure.walk",
                        foregroundColor: DesignTokens.successGreen
                    ),
                    title: "PTO & Sick Days",
                    subtitle: "Mark your time off and the goal adjusts automatically—no manual recalculation needed"
                ),
                
                // Multiple Office Locations
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "building.2",
                        foregroundColor: DesignTokens.purpleAccent
                    ),
                    title: "Multiple Offices",
                    subtitle: "Configure up to 2 office locations. Visits to any location count toward your goal"
                )
            ],
            primaryAction: WhatsNew.PrimaryAction(
                title: "Configure in Settings",
                backgroundColor: .accentColor,
                foregroundColor: .white,
                hapticFeedback: .notification(.success),
                onDismiss: {
                    debugLog("✅", "[WhatsNew] Auto-calculate goal showcase dismissed")
                }
            )
        )
    }
    
    // MARK: - Version 1.13.0: PTO Management & Rounding Options
    
    /// The WhatsNew instance for version 1.13.0 PTO management and rounding control
    static var ptoManagementAndRounding: WhatsNew {
        WhatsNew(
            version: "1.13.0",
            title: WhatsNew.Title(
                text: "Enhanced Control & Flexibility",
                foregroundColor: DesignTokens.textPrimary
            ),
            features: [
                // View and Delete PTO/Sick Days
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "calendar.badge.minus",
                        foregroundColor: DesignTokens.successGreen
                    ),
                    title: "Manage Your Time Off",
                    subtitle: "View all your PTO and sick days in one place. Easily delete past entries when plans change"
                ),
                
                // Rounding Mode Control
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "arrow.up.arrow.down.circle",
                        foregroundColor: DesignTokens.cyanAccent
                    ),
                    title: "Goal Rounding Control",
                    subtitle: "Choose how to round fractional office days—round up (default) or down. Find it in Settings → Goals"
                )
            ],
            primaryAction: WhatsNew.PrimaryAction(
                title: "Got It",
                backgroundColor: .accentColor,
                foregroundColor: .white,
                hapticFeedback: .notification(.success),
                onDismiss: {
                    debugLog("✅", "[WhatsNew] PTO management and rounding showcase dismissed")
                }
            )
        )
    }
    
    // MARK: - Version 1.7.0: Lock Screen Widgets
    
    /// The WhatsNew instance for version 1.7.0 lock screen and home screen widgets
    static var lockScreenWidgets: WhatsNew {
        WhatsNew(
            version: "1.7.0",
            title: WhatsNew.Title(
                text: "New Lock Screen & Home Widgets",
                foregroundColor: DesignTokens.textPrimary
            ),
            features: [
                // Lock Screen - Circular Widget
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "chart.line.uptrend.xyaxis",
                        foregroundColor: DesignTokens.cyanAccent
                    ),
                    title: "Lock Screen Progress",
                    subtitle: "See your monthly office progress at a glance on your lock screen"
                ),
                
                // Lock Screen - Rectangular Widget  
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "list.bullet.rectangle",
                        foregroundColor: DesignTokens.successGreen
                    ),
                    title: "Lock Screen Status",
                    subtitle: "Detailed view with office status, progress count, and visual ring"
                ),
                
                // Home Screen - Medium Widget
                WhatsNew.Feature(
                    image: WhatsNew.Feature.Image(
                        systemName: "rectangle.grid.3x2",
                        foregroundColor: DesignTokens.orangeAccent
                    ),
                    title: "Enhanced Home Widgets",
                    subtitle: "Rich interface with office status and weekly stats. Also available on Mac with macOS Tahoe"
                )
            ],
            primaryAction: WhatsNew.PrimaryAction(
                title: "Get Started",
                backgroundColor: .accentColor,
                foregroundColor: .white,
                hapticFeedback: .notification(.success),
                onDismiss: {
                    debugLog("✅", "[WhatsNew] Lock screen widgets showcase dismissed")
                }
            )
        )
    }
    
    /// Custom layout matching app design
    static var customLayout: WhatsNew.Layout {
        WhatsNew.Layout(
            showsScrollViewIndicators: false,
            contentSpacing: 30,
            contentPadding: EdgeInsets(
                top: 60,
                leading: 20,
                bottom: 20,
                trailing: 20
            ),
            featureListSpacing: 25,
            featureImageWidth: 60,
            featureHorizontalSpacing: 16,
            footerActionSpacing: 16
        )
    }
}

// MARK: - WhatsNewCollectionProvider Extension

extension InOfficeDaysTrackerApp: WhatsNewCollectionProvider {
    
    /// Provide all WhatsNew instances for different versions
    var whatsNewCollection: WhatsNewCollection {
        WhatsNewConfiguration.weeklyStarterPreset         // 1.17.2
        WhatsNewConfiguration.weeklyTimeAway              // 1.16.0
        WhatsNewConfiguration.weeklyHybridPolicy         // 1.15.0
        WhatsNewConfiguration.ptoManagementAndRounding  // 1.13.0
        WhatsNewConfiguration.autoCalculateGoal          // 1.9.0
        WhatsNewConfiguration.lockScreenWidgets          // 1.7.0
    }
}