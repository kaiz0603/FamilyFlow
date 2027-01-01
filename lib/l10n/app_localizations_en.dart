// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FamilyFlow';

  @override
  String get tabHome => 'Home';

  @override
  String get tabCompare => 'Compare';

  @override
  String get tabAdvice => 'Advice';

  @override
  String get tabSettings => 'Settings';

  @override
  String get welcomeTagline => 'See your family through each other\'s eyes.';

  @override
  String get signIn => 'Sign in';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordBody =>
      'We\'ll email you a link to set a new password.';

  @override
  String get sendLink => 'Send link';

  @override
  String get resetEmailSent =>
      'If an account exists for that email, a reset link is on its way.';

  @override
  String get noAccountYet => 'New to FamilyFlow? Create an account';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get continueAction => 'Continue';

  @override
  String get profileSetupTitle => 'About you';

  @override
  String get profileSetupIntro =>
      'This sets which questionnaire and advice you get. Your role and birth year can\'t be changed later.';

  @override
  String get roleLabel => 'I am a';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleChild => 'Child';

  @override
  String get displayName => 'Name shown to your family';

  @override
  String get birthYear => 'Birth year';

  @override
  String get childPrivacyNote =>
      'Your parents will only see your overall scores, never your individual answers.';

  @override
  String get useAnotherAccount => 'Use a different account';

  @override
  String get underAgeTitle => 'FamilyFlow is for ages 13 and up';

  @override
  String get underAgeBody =>
      'Thanks for your interest! FamilyFlow is not available for children under 13 yet. This account will be removed and no information is kept.';

  @override
  String get parentTooYoung =>
      'Parents must be 18 or older. If you\'re under 18, choose Child.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get invalidEmailField => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get textTooLong => 'Too long. Please shorten it';

  @override
  String nameTooLong(int max) {
    return '$max characters at most';
  }

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageZh => '中文';

  @override
  String get languageEn => 'English';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'This permanently deletes your profile and sign-in. It cannot be undone. Enter your password to confirm.';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get errNetwork => 'No connection. Check your internet and try again.';

  @override
  String get errInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get errEmailInUse =>
      'An account with this email already exists. Try signing in.';

  @override
  String get errWeakPassword =>
      'That password is too weak. Use at least 8 characters.';

  @override
  String get errInvalidEmail => 'That email address doesn\'t look right.';

  @override
  String get errTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errRequiresRecentLogin =>
      'For your security, sign in again and retry.';

  @override
  String get errPermissionDenied => 'You don\'t have permission to do that.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';

  @override
  String get familySetupTitle => 'Set up your family';

  @override
  String get familySetupParentBody =>
      'Create a family and invite your children, or join your partner\'s family with their invite code.';

  @override
  String get familySetupChildBody =>
      'Ask a parent for your family\'s invite code, then send a request to join.';

  @override
  String get createFamily => 'Create family';

  @override
  String get familyName => 'Family name';

  @override
  String get familyNameHint => 'e.g. The Lins';

  @override
  String get joinFamily => 'Join with a code';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get sendRequest => 'Send request';

  @override
  String get requestPendingTitle => 'Waiting for approval';

  @override
  String get requestPendingBody =>
      'A parent in the family needs to approve your request. You\'ll move in automatically.';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get requestRejectedTitle => 'Request declined';

  @override
  String get requestRejectedBody =>
      'A parent declined your request. Check the code with them and try again.';

  @override
  String get inviteTitle => 'Invite family members';

  @override
  String get inviteBody =>
      'Share this code. You\'ll approve each person before they join.';

  @override
  String inviteExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get generateCode => 'Get an invite code';

  @override
  String get newCode => 'New code';

  @override
  String get share => 'Share';

  @override
  String inviteShareText(String code) {
    return 'Join our family on FamilyFlow with invite code $code';
  }

  @override
  String get pendingRequestsTitle => 'Waiting to join';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Decline';

  @override
  String get membersTitle => 'Members';

  @override
  String get youSuffix => '(you)';

  @override
  String get removeMember => 'Remove';

  @override
  String removeMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeMemberBody =>
      'They lose access to this family\'s results and challenges. Kudos they sent or received are deleted.';

  @override
  String get leaveFamily => 'Leave family';

  @override
  String get leaveFamilyBody =>
      'You\'ll stop seeing this family\'s results and challenges. Your own results here are removed, and so are the Kudos you sent or received.';

  @override
  String get leaveFamilyLastParentBody =>
      'If you are the last parent, the family is removed for everyone.';

  @override
  String get deleteAccountGoogleNote =>
      'Next, confirm with your Google account.';

  @override
  String get deleteAccountFamilyNote =>
      'You will also leave your family. If you are its last parent, the family is removed for everyone.';

  @override
  String get errInvalidInviteCode =>
      'That code doesn\'t work. It may have expired — ask for a new one.';

  @override
  String get assessmentTitleSelf => 'Parenting self-check';

  @override
  String assessmentTitleChild(String name) {
    return 'How you see $name';
  }

  @override
  String get assessmentIntro =>
      '24 statements, about 5 minutes. Answer how things usually are. There are no right or wrong answers.';

  @override
  String get assessmentDisclaimer =>
      'This is a self-reflection tool for families, not a psychological assessment. If you or someone in your family feels persistently distressed or unsafe, please reach out to a school counsellor or a professional.';

  @override
  String assessmentChildPrivacy(String name) {
    return '$name will see your overall scores and style, never your individual answers.';
  }

  @override
  String get startAssessment => 'Start';

  @override
  String get resumeAssessment => 'Continue where you left off';

  @override
  String questionProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get previousQuestion => 'Back';

  @override
  String get seeResult => 'See my result';

  @override
  String get resultTitle => 'Your result';

  @override
  String get resultLeadSelf => 'Your style is closest to';

  @override
  String resultLeadChild(String name) {
    return 'In your eyes, $name\'s style is closest to';
  }

  @override
  String get dimWarmth => 'Warmth';

  @override
  String get dimDemandingness => 'Demandingness';

  @override
  String sinceLastTitle(String date) {
    return 'Since last time ($date)';
  }

  @override
  String sinceLastSame(String dimension) {
    return '$dimension: about the same';
  }

  @override
  String sinceLastDiff(String dimension, String direction, int from, int to) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'higher': 'higher',
      'other': 'lower',
    });
    return '$dimension: $_temp0 than last time ($from → $to)';
  }

  @override
  String get styleAuthoritative => 'Authoritative';

  @override
  String get styleAuthoritarian => 'Authoritarian';

  @override
  String get stylePermissive => 'Permissive';

  @override
  String get styleNeglectful => 'Neglectful';

  @override
  String get styleDescAuthoritative =>
      'High warmth and high demandingness: caring about feelings while keeping clear rules that are explained.';

  @override
  String get styleDescAuthoritarian =>
      'High demandingness, lower warmth: discipline and obedience come first, with less explaining and listening.';

  @override
  String get styleDescPermissive =>
      'High warmth, lower demandingness: a close relationship, with few rules or little follow-through.';

  @override
  String get styleDescNeglectful =>
      'Lower warmth and lower demandingness: little day-to-day attention or structure, which is common when a family is busy or under stress.';

  @override
  String get tryThis => 'Try this';

  @override
  String get seeAllAdvice => 'See all advice';

  @override
  String get done => 'Done';

  @override
  String get selfCheckTitle => 'Your self-check';

  @override
  String get notDoneYet => 'Not done yet';

  @override
  String lastResult(String style, String date) {
    return 'Last: $style · $date';
  }

  @override
  String pulseDue(int days) {
    return 'Last time was $days days ago. See what changed';
  }

  @override
  String get takeIt => 'Start';

  @override
  String get retake => 'Retake';

  @override
  String get rateParentsTitle => 'Rate your parents';

  @override
  String get notRatedYet => 'Not rated yet';

  @override
  String get rateAction => 'Rate';

  @override
  String get allStyles => 'All styles';

  @override
  String get allTopics => 'All topics';

  @override
  String get tagBedtime => 'Bedtime';

  @override
  String get tagScreens => 'Screens';

  @override
  String get tagStudy => 'Study';

  @override
  String get tagFriends => 'Friends';

  @override
  String get tagChores => 'Chores';

  @override
  String get tagEmotions => 'Emotions';

  @override
  String get tagMoney => 'Money';

  @override
  String get tagRespect => 'Respect';

  @override
  String get weeklyChallenge => 'This week\'s challenge';

  @override
  String get adviceEmpty => 'No advice matches these filters.';

  @override
  String get compareNoFamily =>
      'Create or join a Family on Home to compare views.';

  @override
  String compareSelfName(String name) {
    return '$name (self)';
  }

  @override
  String get compareInviteSelf =>
      'Take your self-check to put your own view on the chart.';

  @override
  String get compareInviteChildren =>
      'Ask your Children to rate you. Their views show up here.';

  @override
  String get compareNoChildren =>
      'No Children in the Family yet. Invite one from Home.';

  @override
  String compareParentNoSelf(String parent) {
    return '$parent has not done a self-check yet. Ask them to take it.';
  }

  @override
  String get compareChildNone => 'Rate a Parent to see how your views compare.';

  @override
  String compareRateParent(String parent) {
    return 'Rate $parent';
  }

  @override
  String gapSame(String child, String parent, String dimension) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': 'warmth',
      'other': 'demandingness',
    });
    return '$child and $parent see $_temp0 about the same way.';
  }

  @override
  String gapDiff(
    String child,
    String parent,
    String dimension,
    String size,
    String direction,
  ) {
    String _temp0 = intl.Intl.selectLogic(size, {
      'large': 'much',
      'other': 'a bit',
    });
    String _temp1 = intl.Intl.selectLogic(direction, {
      'more': 'more',
      'other': 'less',
    });
    String _temp2 = intl.Intl.selectLogic(dimension, {
      'warmth': 'warmth',
      'other': 'demandingness',
    });
    return '$child experiences $_temp0 $_temp1 $_temp2 than $parent sees in their self-check.';
  }

  @override
  String get chartQuadrantLabel =>
      'Quadrant chart. Warmth runs across, demandingness up, the midpoint is 50.';

  @override
  String chartPoint(String name, int warmth, int demandingness, String style) {
    return '$name: warmth $warmth, demandingness $demandingness, $style.';
  }

  @override
  String get chartEmpty => 'No results yet.';

  @override
  String get historyTitle => 'History';

  @override
  String historySummary(String dimension, String series) {
    return '$dimension over time. $series';
  }

  @override
  String get historyNotComparable =>
      'A dashed line marks a new question version. Scores on either side of it are not directly comparable.';

  @override
  String historyVersion(String major) {
    return 'v$major';
  }

  @override
  String get startChallenge => 'Start as a Family Challenge';

  @override
  String get newChallengeTitle => 'New Challenge';

  @override
  String get challengeWeekInfo =>
      '7 days from today. Each Participant checks in once a day.';

  @override
  String get challengeParticipants => 'Who takes part?';

  @override
  String get challengeNeedParticipant => 'Pick at least one person.';

  @override
  String get startAction => 'Start';

  @override
  String get errChallengeActive =>
      'Your family already has a Challenge this week. Finish that one first.';

  @override
  String get challengeTitle => 'This week\'s Challenge';

  @override
  String challengeDay(int day) {
    return 'Day $day of 7';
  }

  @override
  String get checkInToday => 'Check in today';

  @override
  String get checkedInToday => 'You checked in today.';

  @override
  String get challengeNone => 'No Challenge yet. Pick one from an Advice card.';

  @override
  String get browseAdvice => 'Browse Advice';

  @override
  String get challengeFinishedTitle => 'Week finished';

  @override
  String challengeRowSummary(String name, int count) {
    return '$name: $count of 7 days';
  }

  @override
  String get startNextChallenge => 'Start the next one';

  @override
  String get formerMember => 'Former member';

  @override
  String get activityTitle => 'Recent activity';

  @override
  String get activityEmpty => 'Nothing yet.';

  @override
  String activityMemberJoined(String name) {
    return '$name joined the family';
  }

  @override
  String activityMemberLeft(String name) {
    return '$name left the family';
  }

  @override
  String activityAssessmentDone(String name) {
    return '$name finished an Assessment';
  }

  @override
  String activityChallengeStarted(String name) {
    return '$name started a Challenge';
  }

  @override
  String get activityChallengeFinished => 'A Challenge week finished';

  @override
  String activityShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get activityShowLess => 'Show less';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get remindersWeekly => 'Weekly check-in';

  @override
  String get remindersWeeklySubtitle => 'Once a week: how is the family doing?';

  @override
  String get remindersDaily => 'Daily Challenge check-in';

  @override
  String get remindersDailySubtitle =>
      'Every day of a Challenge you take part in, until you check in.';

  @override
  String get remindersEvening => 'Evening mood & talk';

  @override
  String get remindersEveningSubtitle =>
      'A gentle evening nudge to share your mood weather or draw tonight\'s Talk Card.';

  @override
  String get remindersDay => 'Day';

  @override
  String get remindersTime => 'Time';

  @override
  String get remindersPermissionDenied =>
      'Notifications are blocked for this app. Allow them in the system settings to get Reminders.';

  @override
  String get reminderWeeklyBody =>
      'Take a minute to check in with your family.';

  @override
  String get reminderDailyBody => 'Don\'t forget today\'s Challenge check-in.';

  @override
  String get reminderEveningBody =>
      'How\'s your sky tonight? Share your mood weather or draw a Talk Card.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get errAssistantBusy =>
      'The Assistant is busy right now. Please try again in a minute.';

  @override
  String get errAssistantBlocked =>
      'The Assistant can\'t answer that. Try saying it another way. If you or someone in your family feels unsafe, contact your local emergency services, a school counsellor or a professional now.';

  @override
  String get errAssistantRegion =>
      'The Assistant isn\'t available in your country or region.';

  @override
  String get assistantTitle => 'Assistant';

  @override
  String get assistantNotice =>
      'Your messages pass through FamilyFlow\'s relay on Cloudflare, which keeps nothing, to Google\'s Gemini service, which may use them to improve its products, and human reviewers may read them. Don\'t enter real names, addresses or other personal details. The Assistant is an AI, not a person or a professional.';

  @override
  String get assistantHint => 'What\'s on your mind?';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantClear => 'Clear conversation';

  @override
  String get assistantClearConfirm =>
      'Delete this conversation from this phone?';

  @override
  String get assistantUnderAge => 'The Assistant is for users 18 and over.';

  @override
  String get assistantEmulator =>
      'The Assistant is not available in this version of the app.';

  @override
  String get assistantEntryTitle => 'Talk it through';

  @override
  String get assistantEntryBody =>
      'A private chat that helps you see the other side and find the words.';

  @override
  String get assistantAskAbout => 'Ask the Assistant';

  @override
  String get assistantThinking => 'Thinking…';

  @override
  String get assistantQuickSayItBetter => 'Say It Better';

  @override
  String get assistantQuickChallenge => '7-day challenge';

  @override
  String get assistantQuickPerspective => 'See their side';

  @override
  String get assistantQuickChallengePrompt =>
      'Suggest one small 7-day Family Challenge we can try together this week.';

  @override
  String get assistantQuickPerspectivePrompt =>
      'Help me understand how the other person may be feeling right now.';

  @override
  String get assistantSayItBetterBanner =>
      'Say It Better · Draft what you want to say';

  @override
  String get assistantSayItBetterHint =>
      'e.g. Why are you still on your phone?!';

  @override
  String get assistantSayItBetterExit => 'Exit Say It Better mode';

  @override
  String get assistantCardSayItBetterTitle => 'Say It Better';

  @override
  String get assistantCardBefore => 'Before';

  @override
  String get assistantCardAfter => 'Try saying';

  @override
  String get assistantCardPerspective => 'How they may hear it';

  @override
  String get assistantCardCopy => 'Copy';

  @override
  String get assistantCardCopied => 'Copied';

  @override
  String get assistantCardChallengePill => '7-Day Challenge';

  @override
  String get assistantCardChallengeSoloHint =>
      'Try this for 7 days on your own, or join a Family to check in together.';

  @override
  String get assistantCraftingCard => 'Shaping a suggestion card…';

  @override
  String get retry => 'Retry';

  @override
  String get delete => 'Delete';

  @override
  String get talkDeckTitle => 'Tonight\'s Talk Card';

  @override
  String get talkDeckEntryBody =>
      'Draw a gentle question, seal your thought, and reveal together.';

  @override
  String talkDeckEntryWaiting(int count) {
    return '$count sealed · Add yours to reveal';
  }

  @override
  String get talkDeckEntryRevealed => 'Revealed together · Tap to read';

  @override
  String get talkDeckTryCard => 'Try a Talk Card';

  @override
  String get talkThemeAll => 'All';

  @override
  String get talkThemeWarmth => 'Warmth';

  @override
  String get talkThemeBoundaries => 'Boundaries';

  @override
  String get talkThemeAppreciation => 'Appreciation';

  @override
  String get talkThemeDreams => 'Curiosity';

  @override
  String get talkFlipToTips => 'Flip for tips';

  @override
  String get talkFlipToPrompt => 'Back to question';

  @override
  String get talkParentTipLabel => 'Listening tip for parents';

  @override
  String get talkChildStarterLabel => 'Sentence starter (tap to use)';

  @override
  String get talkAnswerHint => 'Write a short, honest thought…';

  @override
  String get talkSealAnswer => 'Seal my thought';

  @override
  String get talkSealedTitle => 'Your thought is sealed';

  @override
  String get talkSealedWaiting =>
      'Waiting for one more family member to answer so you can reveal together.';

  @override
  String talkOthersWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count family members have already sealed answers—add yours to reveal!',
      one: '1 family member has already sealed an answer—add yours to reveal!',
    );
    return '$_temp0';
  }

  @override
  String get talkRevealedTitle => 'Revealed together';

  @override
  String get talkDrawAnother => 'Draw another card';

  @override
  String get talkNoFamily =>
      'Join or create a family to share Talk Cards together.';

  @override
  String get kudosTitle => 'Kudos Jar';

  @override
  String get kudosEmpty => 'No Kudos yet. Write the first thank-you';

  @override
  String get kudosGive => 'Give Kudos';

  @override
  String get kudosRecipient => 'Who is it for?';

  @override
  String get kudosHint => 'What did they do well?';

  @override
  String get kudosNotice => 'Everyone in your family can see this';

  @override
  String get kudosFinish => 'Finish the sentence, then send it';

  @override
  String get kudosNoFamily => 'Join or create a family to give Kudos.';

  @override
  String get kudosTooLong => 'Too long. Please shorten it';

  @override
  String kudosFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String kudosFromToLabel(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get kudosDeleteTitle => 'Delete this Kudos?';

  @override
  String get kudosStarterHelp => 'Thank you for helping with …';

  @override
  String get kudosStarterListen => 'Thank you for listening when …';

  @override
  String get kudosStarterRemember => 'Thank you for remembering …';

  @override
  String get kudosStarterEffort => 'You worked hard on …';

  @override
  String get kudosStarterLaugh => 'You made me laugh when …';

  @override
  String get kudosStarterPatient => 'Thank you for being patient with …';

  @override
  String get moodWeatherTitle => 'Today\'s mood weather';

  @override
  String get moodWeatherHomePrompt =>
      'How does your sky feel today? Tap to share.';

  @override
  String moodWeatherCheckedCount(int checked, int total) {
    return '$checked of $total checked in today';
  }

  @override
  String get moodWeatherOpenAction => 'Open forecast & notes';

  @override
  String get moodWeatherAddNoteOrHistory => 'Add note & 7-day history';

  @override
  String get moodCheckInHeading => 'Check in for today';

  @override
  String get moodUpdateHeading => 'Update today\'s weather';

  @override
  String get moodWeatherComposerHint =>
      'A quick signal so your family knows how to meet you where you are.';

  @override
  String get moodNeedHeading => 'What would help today? (optional)';

  @override
  String get moodNoteLabel => 'Short note (optional)';

  @override
  String get moodNoteHint => 'e.g. Big test tomorrow, or excited for dinner';

  @override
  String get moodSaveAction => 'Share weather';

  @override
  String get moodUpdateAction => 'Update weather';

  @override
  String get moodClearToday => 'Clear today';

  @override
  String get moodWeatherSaved => 'Today\'s mood weather saved.';

  @override
  String get moodSunny => 'Sunny';

  @override
  String get moodPartlyCloudy => 'Partly cloudy';

  @override
  String get moodRainy => 'Rainy';

  @override
  String get moodStormy => 'Stormy';

  @override
  String get moodTired => 'Foggy & tired';

  @override
  String get moodNeedSpace => 'Quiet space';

  @override
  String get moodNeedListen => 'Listening ear';

  @override
  String get moodNeedHug => 'Warm hug';

  @override
  String get moodNeedCelebrate => 'Good news';

  @override
  String get moodEmpathySectionTitle => 'Gentle care note';

  @override
  String moodEmpathyStormy(String name) {
    return '$name is having a stormy day. Keeping your voice calm and offering a little patience can help ease the pressure.';
  }

  @override
  String moodEmpathyRainy(String name) {
    return '$name is having a rainy day. A kind check-in or small thoughtful gesture can go a long way.';
  }

  @override
  String moodEmpathyTired(String name) {
    return '$name is running low on energy today. Keeping expectations light and giving room to rest can really help.';
  }

  @override
  String moodEmpathySpace(String name, String mood) {
    return '$name feels $mood today and could use some quiet space. Let them know you\'re nearby whenever they\'re ready.';
  }

  @override
  String moodEmpathyListen(String name, String mood) {
    return '$name feels $mood today and would welcome a listening ear. Try hearing them out before offering fixes.';
  }

  @override
  String moodEmpathyHug(String name, String mood) {
    return '$name feels $mood today and could use a warm hug or small comforting gesture.';
  }

  @override
  String moodEmpathyDefault(String name, String mood) {
    return '$name checked in as $mood today. A gentle moment of connection can make their day brighter.';
  }

  @override
  String get moodTodayFamilyTitle => 'Family sky today';

  @override
  String get moodNotCheckedInYet => 'Not checked in yet';

  @override
  String get moodHistoryTitle => 'Past 7 days';

  @override
  String moodHistoryRowSummary(String name, int count, String todayMood) {
    return '$name: $count of 7 days checked in, today $todayMood';
  }

  @override
  String get wrappedCardTitle => 'Weekly Family Wrapped';

  @override
  String wrappedCardSubtitleActive(int checkIns, int moods, int talks) {
    String _temp0 = intl.Intl.pluralLogic(
      checkIns,
      locale: localeName,
      other: '$checkIns check-ins',
      one: '1 check-in',
    );
    String _temp1 = intl.Intl.pluralLogic(
      moods,
      locale: localeName,
      other: '$moods moods',
      one: '1 mood',
    );
    String _temp2 = intl.Intl.pluralLogic(
      talks,
      locale: localeName,
      other: '$talks talks',
      one: '1 talk',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get wrappedCardSubtitleFresh => 'See your family\'s week in review';

  @override
  String get wrappedCardAction => 'View';

  @override
  String get wrappedScreenTitle => 'Weekly Wrapped';

  @override
  String wrappedSlideCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get wrappedPrevious => 'Back';

  @override
  String get wrappedNext => 'Next';

  @override
  String get wrappedDone => 'Done';

  @override
  String get wrappedShare => 'Share summary';

  @override
  String get wrappedToneThriving => 'What a connected week!';

  @override
  String get wrappedToneSteady => 'Steady steps together';

  @override
  String get wrappedToneFresh => 'A fresh week ahead';

  @override
  String get wrappedCoverSubThriving =>
      'Your family showed up for each other again and again.';

  @override
  String get wrappedCoverSubSteady =>
      'Small check-ins and honest reflections keep your family close.';

  @override
  String get wrappedCoverSubFresh =>
      'Every family has quiet weeks. Pick one small moment to share next.';

  @override
  String get wrappedMetricCheckIns => 'Check-ins';

  @override
  String get wrappedMetricMoods => 'Mood skies';

  @override
  String get wrappedMetricTalks => 'Talks revealed';

  @override
  String get wrappedMetricAssessments => 'Assessments';

  @override
  String get wrappedMetricMoments => 'Moments';

  @override
  String get wrappedConnectionMoodTitle => 'Family mood weather';

  @override
  String wrappedMoodDominant(String mood) {
    return 'Mostly $mood this week';
  }

  @override
  String wrappedMoodSummary(int count, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    String _temp1 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: '$members family members',
      one: '1 family member',
    );
    return '$_temp0 from $_temp1';
  }

  @override
  String get wrappedMoodRoughCareNote =>
      'Showing up honestly on rainy or low-energy days builds quiet trust.';

  @override
  String get wrappedMoodEmptyTitle => 'Check in with your family sky';

  @override
  String get wrappedMoodEmptyBody =>
      'Tap a weather icon on Home each day so everyone knows how to meet you where you are.';

  @override
  String get wrappedConnectionTalkTitle => 'Talk Deck moments';

  @override
  String wrappedTalkSummaryRevealed(int revealed) {
    String _temp0 = intl.Intl.pluralLogic(
      revealed,
      locale: localeName,
      other: '$revealed Talk Cards revealed together',
      one: '1 Talk Card revealed together',
    );
    return '$_temp0';
  }

  @override
  String wrappedTalkReflectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count honest thoughts sealed this week.',
      one: '1 honest thought sealed this week.',
    );
    return '$_temp0';
  }

  @override
  String wrappedTalkSealedOnlyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thoughts sealed so far',
      one: '1 thought sealed so far',
    );
    return '$_temp0';
  }

  @override
  String get wrappedTalkSealedOnlyBody =>
      'One more family member answering unlocks a mutual reveal together.';

  @override
  String get wrappedTalkPendingCallout =>
      'Someone in your family sealed a card waiting for your answer.';

  @override
  String get wrappedTalkEmptyTitle => 'Ready for a gentle conversation?';

  @override
  String get wrappedTalkEmptyBody =>
      'Draw a Talk Card on Home, seal your thought, and reveal answers together.';

  @override
  String get wrappedChallengeSlideTitle => 'Challenge spotlight';

  @override
  String wrappedChallengeCompletion(int percent) {
    return '$percent% team completion';
  }

  @override
  String get wrappedChallengeCompletedBadge => 'Week completed';

  @override
  String get wrappedChallengeInProgressBadge => 'In progress';

  @override
  String get wrappedChallengeTopBadge => 'Most steady';

  @override
  String get wrappedChallengeEmptyTitle => 'Ready for a 7-day habit?';

  @override
  String get wrappedChallengeEmptyBody =>
      'Pick one practical idea from Advice and check in together for a week.';

  @override
  String get wrappedUnderstandingTitle => 'Understanding each other';

  @override
  String get wrappedGapAlignedBadge => 'In sync';

  @override
  String get wrappedGapTalkBadge => 'Worth a chat';

  @override
  String wrappedTrendUp(String name, String dimension, int delta) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': 'warmth',
      'other': 'demandingness',
    });
    return '$name\'s $_temp0 perception rose by $delta pts since last time.';
  }

  @override
  String wrappedTrendDown(String name, String dimension, int delta) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': 'warmth',
      'other': 'demandingness',
    });
    return '$name\'s $_temp0 perception shifted by $delta pts since last time.';
  }

  @override
  String wrappedAssessmentsThisWeek(int count) {
    return '$count assessments logged in the last 7 days';
  }

  @override
  String get wrappedUnderstandingEmptyTitle => 'See both sides clearly';

  @override
  String get wrappedUnderstandingEmptyBody =>
      'When parents and kids both complete an assessment, your alignment highlights appear here.';

  @override
  String get wrappedNextWeekTitle => 'Into next week';

  @override
  String get wrappedNextWeekBody =>
      'Small, warm conversations add up faster than big lectures.';

  @override
  String get wrappedCtaCheckIn => 'Go check in today';

  @override
  String get wrappedCtaRevealTalk => 'Answer tonight\'s Talk Card';

  @override
  String get wrappedCtaCheckInMood => 'Share today\'s mood weather';

  @override
  String get wrappedCtaStartChallenge => 'Browse Advice for a challenge';

  @override
  String get wrappedCtaTakeAssessment => 'Take an assessment';

  @override
  String get wrappedCtaCompare => 'Explore Compare';

  @override
  String wrappedShareText(
    String family,
    String range,
    int checkIns,
    int moods,
    int talks,
    int assessments,
  ) {
    return '$family · Weekly Family Wrapped ($range)\n• $checkIns challenge check-ins\n• $moods mood weather check-ins\n• $talks Talk Cards revealed\n• $assessments assessments this week\n\nGrowing closer with FamilyFlow.';
  }

  @override
  String get sandboxEntryWelcome => 'Explore Sample Family';

  @override
  String get sandboxEntrySubtitle =>
      'Try Home, Compare, Advice & Weekly Wrapped with demo data — no account needed.';

  @override
  String get sandboxEntryCardTitle => 'Want to see it in action first?';

  @override
  String get sandboxEntryCardBody =>
      'Explore a sample family with charts, a 7-day challenge, and Weekly Wrapped before creating your own.';

  @override
  String get sandboxEntryButton => 'Preview sample family';

  @override
  String get sandboxBannerBadge => 'Sample Family · Demo';

  @override
  String get sandboxBannerHint =>
      'Interactive preview — nothing here is saved.';

  @override
  String get sandboxSwitchRole => 'Viewing as';

  @override
  String sandboxRoleParent(String name) {
    return '$name (Parent)';
  }

  @override
  String sandboxRoleChild(String name) {
    return '$name (Teen)';
  }

  @override
  String get sandboxCreateAccount => 'Create account';

  @override
  String get sandboxExitDemo => 'Exit preview';

  @override
  String get sandboxDemoOnlySnack =>
      'Demo mode: create or join a family to save your own progress.';

  @override
  String get sandboxCheckedInSnack =>
      'Checked in for demo! Your Weekly Wrapped updated live.';
}
