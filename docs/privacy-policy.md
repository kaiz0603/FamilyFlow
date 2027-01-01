---
title: FamilyFlow Privacy Policy
---

# FamilyFlow Privacy Policy

[中文](privacy-policy-zh.html) · Last updated: 1 January 2027

FamilyFlow is a free app for parents and for children aged 13 and over. It has no ads. We do not sell your data, and we share it only as described below.

## What we store
- Your email address and how you sign in (email and password, or Google).
- Your display name, role (parent or child), birth year and language.
- The family you belong to.
- Your questionnaire answers. Only you can see them.
- Your scores and parenting style. Members of your family can see them.
- Family challenges, daily check-ins and the family activity list.
- Daily Mood Weather check-ins: your chosen weather mood, optional support need and optional short note (up to 120 characters) for each day. Members of your family can see them.
- Talk Deck rounds: the conversation card drawn and short reflections (up to 160 characters) sealed by family members. Reflections are stored in your family's Firestore space and revealed in the app to family members once a second member answers.
- Kudos: short thank-you notes (up to 120 characters), who sent them, who they are for and when. Members of your family can see them.
- Crash and error reports from release builds: the error, device model, Android version and app version. They contain no names, emails or answers.

On your phone only: your reminder settings, an unfinished questionnaire, your Assistant conversation, and any actions taken in Sample Family Sandbox preview mode (which runs purely in memory and saves nothing). Weekly Family Wrapped summaries are computed on your phone from the family data already listed above and store no extra data.

We do not collect your location, contacts, photos, phone number, full birth date or advertising ID, and we use no analytics or advertising services.

## AI Assistant
The Assistant is a private chat for users aged 18 and over. It is not shown to younger users.
- When you send a message (including in Say It Better rehearsal mode), the message, the earlier messages of the conversation and a short summary of your family's scores and styles (the ones you can already see on the Compare screen) are sent to Google's Gemini API through our relay on Cloudflare. Other family members appear only as labels such as "your child 1"; no names, emails, mood notes, Talk Deck answers, Kudos or individual questionnaire answers are sent.
- The relay runs on Cloudflare Workers. It checks that you are signed in and 18 or over (it reads the birth year in your profile), passes the message to Google and the reply back to you, and stores neither. Cloudflare, Inc. operates it as our data processor and, like any web service, sees your IP address.
- The Assistant is not available in countries or regions where Google does not offer the Gemini API.
- We use Gemini's free tier. Under Google's terms, Google may use these messages and replies to provide, improve and develop its products, and human reviewers may read them. Do not enter real names, addresses or other personal details.
- If you are a child and a parent in your family (or another adult member) uses the Assistant, your scores and style about that parent are part of the summary sent to Google. Your individual answers and your name are never sent.
- The conversation (including any Say It Better or Challenge suggestion cards) is kept only on your phone. Nobody in your family can see it. It is deleted when you clear it, sign out or delete your account.
- The Assistant is an AI. It is not a counsellor, doctor or other professional.

## Who can see it
Members of your family see your display name, role, scores, style, challenges, check-ins, Daily Mood Weather check-ins, Talk Deck reflections and Kudos. Nobody else can see your individual questionnaire answers or your Assistant conversation, including your parents or children in the app. We, as the operator, can technically access the stored data and look at it only to keep the app running or when the law requires it.

## Where it is stored
In Google Firebase (Authentication, Cloud Firestore and Crashlytics), operated by Google LLC as our data processor. Firestore data is stored in Singapore (asia-southeast1). Assistant messages pass through Cloudflare (Cloudflare, Inc., our data processor) at the Cloudflare location nearest you and are not stored there.

## How long we keep it
- Your assessments, Daily Mood Weather check-ins and Talk Deck reflections: until you leave (or are removed from) the family. You can also clear today's mood check-in at any time. When the last parent leaves, the whole family and all its data are deleted.
- Talk Deck rounds (the card drawn, who started it and the reflections of people still in the family), challenges and activity entries: until the family is deleted (or a parent/starter deletes a Talk Deck round).
- Kudos: until the sender, the recipient or a parent deletes them, or until the sender or the recipient leaves (or is removed from) the family.
- Everything else (account and profile): until you delete your account.
- Crash and error reports: 90 days.

## Your choices
You can delete your account and all your data inside the app at any time: Settings → Delete account. You can leave a family at any time: Settings → Leave family. You can clear today's mood weather check-in at any time from the Mood Weather screen. You can delete Kudos you sent or received from the Kudos Jar, which lists the 50 newest. Older ones are deleted when you leave the family.

## Children
FamilyFlow is not for children under 13. Sign-up asks for the birth year and stops if the user is under 13. Because only the year is asked, someone a few months short of 13 could get through. If you believe a child under 13 has an account, contact us and we will delete it.

## Changes
If this policy changes, we update the date above and the policy here. Important changes are also announced in the release notes.

## Contact
kkzkkz130@gmail.com
