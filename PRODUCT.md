# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Primary: a single person building a daily push-up habit at home. They open the app before or during a set, often with the phone lying flat on the floor, and want the day's count and plan without breaking posture to tap the screen.

## Product Purpose

Push-up Tracker records daily push-up volume hands-free and turns it into a simple progressive program. Success is a completed session that advances the working target, plus a daily goal and streak the user keeps returning to.

## Positioning

The proximity sensor counts a rep on the near-to-far transition (the body leaves the sensor on the push up), and each logged set feeds a Greyskull-style double-progression plan. A manual tap counter cannot truthfully claim hands-free counting tied to the same progression.

## Operating Context

- The phone lies flat on the floor, screen up, in front of the user; the front proximity sensor detects the body at the bottom of a rep.
- Sessions are short: a handful of sets with a default 60-second rest between them.
- The phone is the only device. Data lives in local SharedPreferences; no account, network, or sync step is part of the workflow.
- A daily reminder at a user-set time is the usual re-entry point.
- Presets (Greyskull, 500 Challenge, Pyramid, Endurance, Strength, Volume) quickly change the working plan.

## Capabilities and Constraints

- Confirmed: daily count and goal, manual +1/+10, hands-free session counter with per-set history and rest timer, progressive plan, presets, streaks, achievements, calendar heat map, 14-day bar chart, body-weight log with estimated volume, daily local notification, a custom adaptive launcher icon, and a locally generated push-up illustration on tall portrait workout screens.
- Rep counting is a heuristic (near/far threshold plus a 350 ms minimum gap), not form or depth detection.
- The proximity sensor is optional on the device; when absent the app must remain fully usable through tapping.
- Android only. iOS has no proximity sensor access and is not a release target; the `ios/` folder is inherited Flutter scaffolding.
- Data is local-only; there is no backend, account, or sync.
- Undecided: localization, user data export/backup, and any future cloud sync. Do not add these without a product decision.

## Brand Commitments

- Product name: Push-up Tracker.
- Privacy promise already made in the UI: "Your workout data never leaves this device."

## Evidence on Hand

- A working Flutter app with source, widget/unit/asset tests, bundled Inter font weights, a locally generated brass push-up launcher icon (legacy, adaptive, and monochrome layers), and one locally generated editorial push-up illustration bundled as WebP for the workout screen.
- No testimonials, user counts, press, analytics, or marketing claims exist; future work must not fabricate them.
- No photographic assets, third-party brand assets, or other illustrations exist beyond the locally generated icon and workout artwork.

## Product Principles

1. A set should not require looking at or touching the phone; tapping is the fallback, not the default.
2. Consistency over intensity: the daily goal, streak, and small rep-step progression are the core loop.
3. Local and private by default; no account or cloud dependency.
4. Show only real logged data; never invent progress, comparisons, or social proof.
5. Stay honest to Android expectations while keeping the app's own visual identity.
