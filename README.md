# FamilyFlow

**English** · [中文](#中文)

FamilyFlow helps parents and teenagers see how each of them experiences the family's parenting style, stay emotionally connected day to day, and turn perception gaps into small weekly habits together.

- **Two views, one chart.** A parent rates their own parenting. Each child (13+) rates each parent. Both land on the same Warmth × Demandingness chart, with perception gap insights and longitudinal history.
- **Private by design.** Parents see a child's overall scores, never individual questionnaire answers.
- **Real families.** Invite codes with parent approval, multiple parents and children per family, live sync across phones.
- **Act on it.** A parenting advice library for every style and topic, plus one-week Family Challenges with daily check-ins and reminders.
- **Talk Deck.** Bilingual conversation cards across four themes (Warmth, Boundaries, Appreciation, Curiosity) with sealed answers that reveal together once a second family member replies, plus parent listening tips and teen sentence starters.
- **Daily Mood Weather.** One-tap daily weather check-ins with optional support needs, short notes, gentle empathy prompts on rough days, and a 7-day family sky forecast.
- **AI Assistant with Coach Cards (18+).** Private on-device chat powered by Gemini via Cloudflare Workers, with *Say It Better* before/after phrasing rehearsal cards and inline 7-day challenge suggestions.
- **Weekly Family Wrapped.** A 4-slide interactive weekly review of challenge check-ins, perception alignment highlights, progress trends, and a privacy-safe shareable summary.
- **Sample Family Sandbox.** Explore Home, Compare, Advice, and Weekly Wrapped with realistic demo data and a Parent/Teen perspective switcher — no account or family required.
- **Bilingual.** Simplified Chinese and English, with light & dark warm themes and 200% text-scale accessibility support.

<p>
  <img src=".github/screenshots/welcome-en.png" width="200" alt="Welcome screen">
  <img src=".github/screenshots/home-en.png" width="200" alt="Home with this week's Challenge">
  <img src=".github/screenshots/compare-en.png" width="200" alt="Compare: Mom's self-check and two children's views">
  <img src=".github/screenshots/advice-en.png" width="200" alt="Advice for a screen-time situation">
</p>

### Tech
Flutter (Android + iOS) · Firebase Auth, Cloud Firestore, Crashlytics · Cloudflare Workers (Gemini AI Assistant relay) · go_router · provider (MVVM, official Flutter architecture) · fl_chart · Firestore security rules with emulator tests · GitHub Actions CI & automated releases.

### Getting started
You will need the Flutter SDK (stable), Android Studio, Node 20+, and the Firebase CLI.

```bash
npm i -g firebase-tools
firebase emulators:start --only auth,firestore
flutter run --flavor dev --dart-define=ENV=dev
```

FamilyFlow is a self-reflection tool, not a psychological assessment.

---

## 中文

FamilyFlow 帮助父母和青少年子女看清彼此眼中的家庭教养方式，在日常生活中保持情绪联结，并把差距变成每周一个小小的亲子习惯。

- **两个视角，一张图**：家长自评，每个孩子（13 岁以上）分别评每位家长，结果落在同一张“温暖回应 × 规则要求”四象限图上，并附感知差异解读与历史趋势。
- **隐私优先**：家长只能看到孩子的总体得分，永远看不到孩子每道题的具体答案。
- **真正的家庭**：邀请码 + 家长审批加入，支持多位家长和多个孩子，多台手机实时同步。
- **落到行动**：按教养方式与日常场景分类的建议库，以及每周亲子挑战、每日打卡和提醒。
- **今晚聊一句（Talk Deck）**：涵盖温暖倾听、边界商量、看见欣赏、轻松好奇四个主题的双语破冰卡，各自写下想法封存，第二位家人回复后双向同时揭晓，附家长倾听提示与孩子开头句式。
- **今日情绪天气（Daily Mood Weather）**：一键记录每日情绪晴雨，可选支持需求与简短备注，遇到低谷天气时给家人温和提醒，并提供近 7 天家庭晴雨表。
- **AI 助手与沟通建议卡（18 岁以上）**：通过 Cloudflare Workers 转发至 Gemini 的私密对话（仅存本机），支持“开口前预演（Say It Better）”改写卡与对话内一键发起 7 天亲子挑战。
- **每周家庭回顾（Weekly Family Wrapped）**：4 页互动故事卡片，汇总本周挑战打卡、感知默契与趋势变化，支持生成不含隐私明细的可分享摘要。
- **示例家庭体验模式（Sample Family Sandbox）**：无需注册或创建家庭，即可切换家长/孩子视角交互体验首页、对比图、建议库与每周回顾。
- **双语与无障碍**：简体中文与英文，支持浅色/深色温暖主题与 200% 大字号无障碍适配。

<p>
  <img src=".github/screenshots/welcome-zh.png" width="200" alt="欢迎页">
  <img src=".github/screenshots/home-zh.png" width="200" alt="首页：本周亲子挑战">
  <img src=".github/screenshots/compare-zh.png" width="200" alt="对比：妈妈自评与两个孩子的视角">
  <img src=".github/screenshots/advice-zh.png" width="200" alt="建议：屏幕时间情境">
</p>

技术栈：Flutter（Android + iOS）、Firebase Auth、Cloud Firestore、Crashlytics、Cloudflare Workers（Gemini AI 助手中转）、go_router、provider（MVVM，Flutter 官方架构）、fl_chart、带模拟器测试的 Firestore 安全规则、GitHub Actions CI 与自动发布。

本应用是帮助家庭自我反思的工具，不是心理诊断。
