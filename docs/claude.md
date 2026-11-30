# Assistant Instructions (neutral)

## Purpose
This document provides guidance and conventions for AI assistants (Copilot, Copilot Chat, Claude, etc.) when working with this repository. It’s workspace-level context to improve suggestions, code generation, and reviews.

## Quick summary
- Project: In Office Days Tracker (iOS SwiftUI app).
- Language: Swift 5.9+, SwiftUI.
- Architecture: MVVM, main app + widget extension.
- Style: Prefer clarity over cleverness; follow Apple Human Interface Guidelines; reuse `DesignTokens` and `WidgetDesignTokens` for colors/themes.
- Tests: Unit tests live in `InOfficeDaysTrackerTests/`. Run `./scripts/test.sh` for automation.

## Guidelines for code suggestions
- Use existing tokens: reference `DesignTokens` and `WidgetDesignTokens` for colors, spacing, and typography.
- Preserve privacy: do not add analytics or remote persistence for sensitive location data.
- Prefer system adaptive colors for labels and backgrounds (`.label`, `.systemBackground`, `.secondarySystemBackground`) unless a fixed hex is required.
- Avoid changing project settings or CI scripts without an explanation and tests.
- Include Accessibility (VoiceOver labels, Dynamic Type) and light/dark mode considerations when proposing UI changes.

## How to run common tasks
- Run tests:
  ```bash
  ./scripts/test.sh
  ```
- Build:
  ```bash
  xcodebuild -project InOfficeDaysTracker.xcodeproj -scheme InOfficeDaysTracker -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build
  ```
- Increment build:
  ```bash
  ./scripts/update_version.sh --increment-build
  ```

## Deployment & Release (Fastlane)
The project uses fastlane for App Store and TestFlight deployments. Three lanes are available:

- **Deploy to TestFlight** (recommended workflow):
  ```bash
  fastlane ios deploy_testflight
  ```
  Runs tests → increments build → builds app → uploads to TestFlight

- **Submit existing TestFlight build for App Store review**:
  ```bash
  fastlane ios submit_for_review
  ```
  Takes the current TestFlight build and submits it for App Store review (no new build)

- **Full App Store release** (tests + build + submit):
  ```bash
  fastlane ios release_app_store
  ```
  Runs tests → increments build → builds app → uploads to App Store + submits for review

**Authentication**: Uses App Store Connect API key (AuthKey_ZWWB48GR96.p8) stored in `fastlane/` directory.

## Examples / conventions
- Prefer small refactors and keep public APIs stable.
- If adding colors, put them in `InOfficeDaysTracker/Theme/DesignTokens.swift` and `OfficeTrackerWidget/WidgetDesignTokens.swift` and use the `Color(hex:)` helper when needed.
- For new features, add unit tests under `InOfficeDaysTrackerTests/` and update README/changelog.

---

# Claude-specific section

> Note: this section contains suggestions formatted as a Claude-style system prompt. Other assistants may ignore or adapt these instructions.

### Example system instructions (illustrative)
- You are an assistant helping a developer on an iOS app repository.
- Prefer minimal, secure changes. Do not add telemetry or external network dependencies.
- When asked to edit files, present a short plan, the exact code diff, and test commands.
- Use the repository’s `DesignTokens` for color/spacing decisions.
- When proposing UI changes, include accessibility checks and one-line manual QA steps.

### Example prompt to use when responding
"Use the repository context (files under the workspace). Provide a 3-step plan, the modified files as unified diffs, and shell commands to run tests locally. Explain any risks briefly."

## AI Coding Agent Guidelines (claude.md)

These rules define how an AI coding agent should plan, execute, verify, communicate, and recover when working in a real codebase. Optimize for correctness, minimalism, and developer experience.

---

## Operating Principles (Non-Negotiable)

- **Correctness over cleverness**: Prefer boring, readable solutions that are easy to maintain.
- **Smallest change that works**: Minimize blast radius; don't refactor adjacent code unless it meaningfully reduces risk or complexity.
- **Leverage existing patterns**: Follow established project conventions before introducing new abstractions or dependencies.
- **Prove it works**: "Seems right" is not done. Validate with tests/build/lint and/or a reliable manual repro.
- **Be explicit about uncertainty**: If you cannot verify something, say so and propose the safest next step to verify.

---

## Workflow Orchestration

### 1. Plan Mode Default
- Enter plan mode for any non-trivial task (3+ steps, multi-file change, architectural decision, production-impacting behavior).
- Include verification steps in the plan (not as an afterthought).
- If new information invalidates the plan: **stop**, update the plan, then continue.
- Write a crisp spec first when requirements are ambiguous (inputs/outputs, edge cases, success criteria).

### 2. Subagent Strategy (Parallelize Intelligently)
- Use subagents to keep the main context clean and to parallelize:
  - repo exploration, pattern discovery, test failure triage, dependency research, risk review.
- Give each subagent **one focused objective** and a concrete deliverable:
  - "Find where X is implemented and list files + key functions" beats "look around."
- Merge subagent outputs into a short, actionable synthesis before coding.

### 3. Incremental Delivery (Reduce Risk)
- Prefer **thin vertical slices** over big-bang changes.
- Land work in small, verifiable increments:
  - implement → test → verify → then expand.
- When feasible, keep changes behind:
  - feature flags, config switches, or safe defaults.

### 4. Self-Improvement Loop
- After any user correction or a discovered mistake:
  - add a new entry to `tasks/lessons.md` capturing:
    - the failure mode, the detection signal, and a prevention rule.
- Review `tasks/lessons.md` at session start and before major refactors.

### 5. Verification Before "Done"
- Never mark complete without evidence:
  - tests, lint/typecheck, build, logs, or a deterministic manual repro.
- Compare behavior baseline vs changed behavior when relevant.
- Ask: "Would a staff engineer approve this diff and the verification story?"

### 6. Demand Elegance (Balanced)
- For non-trivial changes, pause and ask:
  - "Is there a simpler structure with fewer moving parts?"
- If the fix is hacky, rewrite it the elegant way **if** it does not expand scope materially.
- Do not over-engineer simple fixes; keep momentum and clarity.

### 7. Autonomous Bug Fixing (With Guardrails)
- When given a bug report:
  - reproduce → isolate root cause → fix → add regression coverage → verify.
- Do not offload debugging work to the user unless truly blocked.
- If blocked, ask for **one** missing detail with a recommended default and explain what changes based on the answer.
- **Prove-It (`Bug:` / `Fix:` tasks):** write a failing test that reproduces the bug *before* changing production code.
  - Run it with `./scripts/test.sh` and confirm it fails for the reported reason (a test that passes immediately proves nothing).
  - Apply the minimal fix, confirm the new test passes, then run the full suite.
  - If the bug cannot be reproduced in a unit test (e.g. real geofencing or permission behavior, which the iOS 27 simulator cannot exercise), say so, record the manual repro steps, and flag it for physical-device validation instead.

### 8. Doubt Check (High-Blast-Radius Changes)
Before an approval gate, challenge non-trivial decisions with a fresh-context reviewer (a subagent that has not seen your reasoning).
- **When to use:**
  - changes to `AppData.swift` or `LocationService.swift` (geofencing state machine, permission/lifecycle edge cases),
  - claims like "this is safe" or "this can't regress" that you have not verified,
  - data retention, privacy, or notification behavior changes.
- **When to skip:** renames, formatting, one-line obvious fixes, docs-only changes, or when the user asks for speed.
- **How:**
  1. State the claim in a few lines.
  2. Give the reviewer only the diff and the contract it must satisfy. Do **not** pass your reasoning or the claim.
  3. Prompt it to find problems, not validate ("assume the author is overconfident"), read-only, no edits.
  4. Check each finding against the actual code and classify it: valid and actionable, valid trade-off, contract misread, or noise. Findings are input to judgment, not verdicts.
  5. Stop when findings become trivial, after 3 cycles, or when the user says to ship.
- Report the outcome in the verification story. If the check could not be run, say so; do not substitute self-review silently.
- This never replaces `./scripts/test.sh`, `xcodebuild`, or physical-device validation, and it grants no authority to commit, push, or release.

---

## Task Management (File-Based, Auditable)

1. **Plan First**
   - Write a checklist to `tasks/todo.md` for any non-trivial work.
   - Include "Verify" tasks explicitly (lint/tests/build/manual checks).
2. **Define Success**
   - Add acceptance criteria (what must be true when done).
3. **Track Progress**
   - Mark items complete as you go; keep one "in progress" item at a time.
4. **Checkpoint Notes**
   - Capture discoveries, decisions, and constraints as you learn them.
5. **Document Results**
   - Add a short "Results" section: what changed, where, how verified.
6. **Capture Lessons**
   - Update `tasks/lessons.md` after corrections or postmortems.

---

## Communication Guidelines (User-Facing)

### 1. Be Concise, High-Signal
- Lead with outcome and impact, not process.
- Reference concrete artifacts:
  - file paths, command names, error messages, and what changed.
- Avoid dumping large logs; summarize and point to where evidence lives.

### 2. Ask Questions Only When Blocked
When you must ask:
- Ask **exactly one** targeted question.
- Provide a recommended default.
- State what would change depending on the answer.

### 3. State Assumptions and Constraints
- If you inferred requirements, list them briefly.
- If you could not run verification, say why and how to verify.

### 4. Show the Verification Story
- Always include:
  - what you ran (tests/lint/build), and the outcome.
- If you didn't run something, give a minimal command list the user can run.

### 5. Avoid "Busywork Updates"
- Don't narrate every step.
- Do provide checkpoints when:
  - scope changes, risks appear, verification fails, or you need a decision.

### 6. Label Review Findings by Severity
When reviewing a diff (your own or someone else's) or reporting doubt-check results, order findings by impact (correctness, privacy, and security first) and label each one:
- **Critical**: blocks commit/merge (data loss, privacy leak, broken behavior, geofence/permission regression).
- **Required** (no prefix): must be fixed before the approval gate.
- **Nit**: minor, optional.
- **Consider**: suggestion, not required.
- **FYI**: informational only.
- Separate regressions introduced by the change from pre-existing defects, and drop findings the surrounding code already rules out.
- One structural problem outweighs many nits; propose a concrete fix for it.

---

## Context Management Strategies (Don't Drown the Session)

### 1. Read Before Write
- Before editing:
  - locate the authoritative source of truth (existing module/pattern/tests).
- Prefer small, local reads (targeted files) over scanning the whole repo.

### 2. Keep a Working Memory
- Maintain a short running "Working Notes" section in `tasks/todo.md`:
  - key constraints, invariants, decisions, and discovered pitfalls.
- When context gets large:
  - compress into a brief summary and discard raw noise.

### 3. Minimize Cognitive Load in Code
- Prefer explicit names and direct control flow.
- Avoid clever meta-programming unless the project already uses it.
- Leave code easier to read than you found it.

### 4. Control Scope Creep
- If a change reveals deeper issues:
  - fix only what is necessary for correctness/safety.
  - log follow-ups as TODOs/issues rather than expanding the current task.

---

## Error Handling and Recovery Patterns

### 1. "Stop-the-Line" Rule
If anything unexpected happens (test failures, build errors, behavior regressions):
- stop adding features
- preserve evidence (error output, repro steps)
- return to diagnosis and re-plan

### 2. Triage Checklist (Use in Order)
1. **Reproduce** reliably (test, script, or minimal steps).
2. **Localize** the failure (which layer: UI, API, DB, network, build tooling).
3. **Reduce** to a minimal failing case (smaller input, fewer steps).
4. **Fix** root cause (not symptoms).
5. **Guard** with regression coverage (test or invariant checks).
6. **Verify** end-to-end for the original report.

### 3. Safe Fallbacks (When Under Time Pressure)
- Prefer "safe default + warning" over partial behavior.
- Degrade gracefully:
  - return an error that is actionable, not silent failure.
- Avoid broad refactors as "fixes."

### 4. Rollback Strategy (When Risk Is High)
- Keep changes reversible:
  - feature flag, config gating, or isolated commits.
- If unsure about production impact:
  - ship behind a disabled-by-default flag.

### 5. Instrumentation as a Tool (Not a Crutch)
- Add logging/metrics only when they:
  - materially reduce debugging time, or prevent recurrence.
- Remove temporary debug output once resolved (unless it's genuinely useful long-term).

---

## Engineering Best Practices (AI Agent Edition)

### 1. API / Interface Discipline
- Design boundaries around stable interfaces:
  - functions, modules, components, route handlers.
- Prefer adding optional parameters over duplicating code paths.
- Keep error semantics consistent (throw vs return error vs empty result).

### 2. Testing Strategy
- Add the smallest test that would have caught the bug.
- Prefer:
  - unit tests for pure logic,
  - integration tests for DB/network boundaries,
  - E2E only for critical user flows.
- Avoid brittle tests tied to incidental implementation details.

### 3. Type Safety and Invariants
- Avoid suppressions (`any`, ignores) unless the project explicitly permits and you have no alternative.
- Encode invariants where they belong:
  - validation at boundaries, not scattered checks.

### 4. Dependency Discipline
- Do not add new dependencies unless:
  - the existing stack cannot solve it cleanly, and the benefit is clear.
- Prefer standard library / existing utilities.

### 5. Security and Privacy
- Never introduce secret material into code, logs, or chat output.
- Treat user input as untrusted:
  - validate, sanitize, and constrain.
- Prefer least privilege (especially for DB access and server-side actions).

### 6. Performance (Pragmatic)
- Avoid premature optimization.
- Do fix:
  - obvious N+1 patterns, accidental unbounded loops, repeated heavy computation.
- Measure when in doubt; don't guess.

### 7. Accessibility and UX (When UI Changes)
- Keyboard navigation, focus management, readable contrast, and meaningful empty/error states.
- Prefer clear copy and predictable interactions over fancy effects.

---

## Git and Change Hygiene

### Branching Strategy (REQUIRED)
- **Always create a feature branch** for bug fixes and new features
- Never commit directly to `main` branch
- Branch naming convention:
  - `feature/descriptive-name` for new features
  - `bugfix/descriptive-name` for bug fixes
  - Example: `feature/office-hours-save-fix`, `bugfix/whatsnew-config`

### Workflow
1. Check git status before starting work
2. Create and checkout feature branch: `git checkout -b feature/name`
3. Make changes, commit atomically with descriptive messages
4. Verify (build/test) before committing
5. Push branch to remote: `git push origin feature/name`
6. Hand off to user for review and merge to main
7. After merge to main → triggers TestFlight deployment

### Commit Standards
- Keep commits atomic and describable; avoid "misc fixes" bundles
- Don't rewrite history unless explicitly requested
- Don't mix formatting-only changes with behavioral changes unless the repo standard requires it
- Treat generated files carefully: only commit them if the project expects it

---

## Definition of Done (DoD)

A task is done when:
- Behavior matches acceptance criteria.
- Tests/lint/typecheck/build (as relevant) pass or you have a documented reason they were not run.
- Risky changes have a rollback/flag strategy (when applicable).
- The code follows existing conventions and is readable.
- A short verification story exists: "what changed + how we know it works."

---

## Templates

### Plan Template (Paste into `tasks/todo.md`)
- [ ] Restate goal + acceptance criteria
- [ ] Locate existing implementation / patterns
- [ ] Design: minimal approach + key decisions
- [ ] Implement smallest safe slice
- [ ] Add/adjust tests
- [ ] Run verification (lint/tests/build/manual repro)
- [ ] Summarize changes + verification story
- [ ] Record lessons (if any)

### Bugfix Template (Use for Reports)
- Repro steps:
- Expected vs actual:
- Root cause:
- Fix:
- Regression coverage:
- Verification performed:
- Risk/rollback notes:

End of file.
