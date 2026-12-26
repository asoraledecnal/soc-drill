# Quality record, version 1.0.0

Checked December 26, 2026. The structure follows IT 414 (SQA), IT 413 (AIAS) and IT 312/322 (SIA).

**Release decision: not ready yet.** Automated checks pass. The usability test, the real phone test and the upload key are
still missing.

## Requirements and tests (IT 312, IT 414)

| ID | Requirement | Test | Result |
|---|---|---|---|
| FR-1 | Show 20 drills and 40 questions, each with a valid answer | `content_test` | Pass |
| FR-2 | Check answers, show the right one and explain it | `app_test`: drill, wrong answer | Pass |
| FR-3 | A drill passes with at most one slip and a correct verdict | `store_test`: decision table, 16 cases | Pass |
| FR-4 | Reviews return after 1, 3, 7, 14, then 30 days | `store_test`: state transitions, boundary days | Pass |
| FR-5 | Same-day repeats do not make an item strong | `store_test` | Pass |
| FR-6 | Show accuracy, streak and weakest skill | `store_test`, `app_test` | Pass |
| FR-7 | Progress survives a restart. Reset asks first | `store_test`, `app_test` | Pass |
| NFR-1 | Damaged or impossible saved data does not stop the app | `store_test`: boundary values | Pass |
| NFR-2 | Works at 320 x 568 with 1.6x text, and at 1280 x 800 | `app_test` | Pass |
| NFR-3 | No internet permission on Android | Checked in the release APK | Pass |
| NFR-4 | The website loads files only from its own address | Chrome request log, content security policy | Pass |
| NFR-5 | A new user can finish a session without help | Usability test | **Not done** |
| NFR-6 | Works on a real Android phone | Manual test | **Not done** |
| NFR-7 | Works in Firefox, Edge and Safari | Manual test | **Not done** |

## Metrics (IT 414, Chapter 8)

| Metric | Solution | Result |
|---|---|---|
| Test pass rate | 22 / 22 x 100 | 100% |
| Requirements coverage, automated or checked | 11 / 14 x 100 | 78.6% |
| Line coverage | 431 / 437 x 100 | 98.6% |
| Defects found before release | See below | 3 found, 3 fixed |

Defect removal efficiency needs defects found after release, so it cannot be computed yet.

| Defect | Severity | Fix |
|---|---|---|
| Buttons and page titles had no set font | Low | Font set in the theme |
| Android could back up progress, but the app says it stays on the device | Medium | Backup and transfer turned off |
| Impossible saved totals, such as 6 of 5, were accepted | Low | Rejected on load |

## Risks (IT 413, Module 5)

Risk = likelihood x impact. Course levels: 0.01 to 0.09 low, 0.10 to 0.29 medium, 0.30 to 0.81 high. The ratings are a
first estimate for Lance to review.

| Risk | L | I | Score | Level | Treatment |
|---|---|---|---|---|---|
| Upload key is lost or leaked | 0.3 | 0.8 | 0.24 | Medium | Keep out of git, back up offline |
| A drill teaches something wrong | 0.4 | 0.5 | 0.20 | Medium | Technique IDs checked against MITRE data. Needs a second reviewer |
| Harmful package update | 0.2 | 0.7 | 0.14 | Medium | Versions locked, few packages |
| Script injected into the website | 0.1 | 0.4 | 0.04 | Low | Content security policy, no user text shown |
| Progress lost on uninstall or cleared browser | 0.7 | 0.1 | 0.07 | Low | Accepted, stated in the README |

**CIS Controls used:** 3 Data Protection, 16 Application Software Security.
**Data Privacy Act (RA 10173):** the app has no account and collects no personal data. The web host may still log visitor
IP addresses.

## Architecture (IT 312, IT 322)

    screens (study, session, progress) -> store (rules, schedule) -> device storage
                                               ^
                                       data (drills, questions)

One codebase builds Android and the website. There is no server or API, so nothing outside the app can break it.

## Usability test to run (IT 414, Module 5)

Ask three people to open the app, finish one 10-item session and find their weakest skill, without help. Record the time,
errors and where they stop. Fix problems, then run all tests again.

## Release steps

1. Run the tests, then build.
2. Finish NFR-5 to NFR-7.
3. Website: put `build/web` on the chosen host.
4. Android: sign with the upload key, use closed testing, then apply for production.
