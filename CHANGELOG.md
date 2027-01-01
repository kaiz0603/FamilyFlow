# Changelog

Versions follow `MAJOR.MINOR.PATCH`; the build number in `pubspec.yaml` goes up by one with every release.

## 1.3.0 — not released yet

- Pulse Check: 30 days after an Assessment, Home invites you to repeat it. After any retake, the result shows what changed since last time.
- Kudos Jar: thank one family member in a short note that the whole family can see. The sender, the recipient or a parent can delete it.

## 1.2.0 — 2026-12-27

- UI/UX redesign: warm botanical-teal and porcelain palette (light & dark modes), ambient backdrops, smooth motion respecting reduced-motion settings, and 200% text-scale accessibility polish across all screens.
- Talk Deck: bilingual family conversation cards across four themes (Warmth, Boundaries, Appreciation, Curiosity) with sealed answers that reveal together once a second family member replies, plus parent listening tips and child sentence starters.
- AI Coach Cards & Say It Better: structured before/after phrasing rehearsal cards and inline 7-day Family Challenge suggestions directly inside the Assistant chat.
- Daily Mood Weather: one-tap daily weather check-ins with optional support needs, short notes, gentle empathy prompts on rough days, and a 7-day household forecast grid.
- Weekly Family Wrapped: a 4-slide interactive weekly review summarizing challenge check-ins, perception alignment highlights, longitudinal trends, and a privacy-safe shareable summary.
- Sample Family Sandbox: an interactive zero-account and no-family preview mode with Parent/Teen perspective switching across Home, Compare, Advice, and Weekly Wrapped.
- Crashlytics: report unknown errors to Crashlytics in release builds for faster diagnostics.

## 1.1.0 — 2026-12-07

- Assistant (users 18 and over): a private chat that helps a parent or an adult child see the other side and find the words, using the family's Compare results. Powered by Google Gemini (free tier) through FamilyFlow's relay on Cloudflare, so it works on every install without App Check; conversations stay on the phone and are cleared on sign-out.
- Privacy policy: new AI Assistant section, including Cloudflare as the relay.
- Answering an Assessment and checking in no longer wait for the network.
- Deleting the account also clears unfinished Assessment drafts on the phone.
- When the Assistant cannot answer for safety reasons, it points to emergency services, a school counsellor or a professional.
- Fixes: a Challenge's day count across time zones, History points from the same day, and two errors right after signing out.

## 1.0.1 — 2026-11-26

- New app icon (replaces the Flutter default).
- Privacy policy: activity entries are kept until the family is deleted.

## 1.0.0 — 2026-11-26

First release of the rebuilt app (Android APK; iOS builds but is not distributed).

- Accounts: email and Google sign-in, password reset, profile with role and birth year (13+ for children), language switch (中文 / English), account deletion inside the app.
- Families: create a family, invite code (7 days), join requests approved by a parent, leave, remove a member, the family is deleted with its last parent.
- Assessment: 24 questions per role, Warmth and Demandingness scores, parenting style, resumable drafts. A child's answers stay private; parents see only scores and style.
- Compare and History: the parent's self view and each child's view on one chart, perception gap per dimension, history lines.
- Advice library: 25 cards per role and style, filter by style and topic.
- Challenges: start a one-week family challenge from any advice card, daily check-ins, totals at the end of the week, live activity list.
- Reminders: weekly check-in and daily challenge check-in notifications, restored after a reboot.
- Privacy policy in Chinese and English, crash reports from release builds (no personal content).
