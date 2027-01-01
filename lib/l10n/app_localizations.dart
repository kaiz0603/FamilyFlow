import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FamilyFlow'**
  String get appTitle;

  /// Bottom navigation tab: family activity and entry cards
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom navigation tab: parent vs child perception chart
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get tabCompare;

  /// Bottom navigation tab: advice library
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get tabAdvice;

  /// Bottom navigation tab: settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Welcome screen subtitle
  ///
  /// In en, this message translates to:
  /// **'See your family through each other\'s eyes.'**
  String get welcomeTagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a link to set a new password.'**
  String get resetPasswordBody;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendLink;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a reset link is on its way.'**
  String get resetEmailSent;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'New to FamilyFlow? Create an account'**
  String get noAccountYet;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'This sets which questionnaire and advice you get. Your role and birth year can\'t be changed later.'**
  String get profileSetupIntro;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get roleLabel;

  /// No description provided for @roleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get roleParent;

  /// No description provided for @roleChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get roleChild;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Name shown to your family'**
  String get displayName;

  /// No description provided for @birthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get birthYear;

  /// No description provided for @childPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your parents will only see your overall scores, never your individual answers.'**
  String get childPrivacyNote;

  /// No description provided for @useAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use a different account'**
  String get useAnotherAccount;

  /// No description provided for @underAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'FamilyFlow is for ages 13 and up'**
  String get underAgeTitle;

  /// No description provided for @underAgeBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your interest! FamilyFlow is not available for children under 13 yet. This account will be removed and no information is kept.'**
  String get underAgeBody;

  /// No description provided for @parentTooYoung.
  ///
  /// In en, this message translates to:
  /// **'Parents must be 18 or older. If you\'re under 18, choose Child.'**
  String get parentTooYoung;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @invalidEmailField.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmailField;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @textTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long. Please shorten it'**
  String get textTooLong;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'{max} characters at most'**
  String nameTooLong(int max);

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageZh.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get languageZh;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile and sign-in. It cannot be undone. Enter your password to confirm.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirm;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errNetwork;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in.'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too weak. Use at least 8 characters.'**
  String get errWeakPassword;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address doesn\'t look right.'**
  String get errInvalidEmail;

  /// No description provided for @errTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errTooManyRequests;

  /// No description provided for @errRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For your security, sign in again and retry.'**
  String get errRequiresRecentLogin;

  /// No description provided for @errPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errPermissionDenied;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errUnknown;

  /// No description provided for @familySetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your family'**
  String get familySetupTitle;

  /// No description provided for @familySetupParentBody.
  ///
  /// In en, this message translates to:
  /// **'Create a family and invite your children, or join your partner\'s family with their invite code.'**
  String get familySetupParentBody;

  /// No description provided for @familySetupChildBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a parent for your family\'s invite code, then send a request to join.'**
  String get familySetupChildBody;

  /// No description provided for @createFamily.
  ///
  /// In en, this message translates to:
  /// **'Create family'**
  String get createFamily;

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Family name'**
  String get familyName;

  /// No description provided for @familyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The Lins'**
  String get familyNameHint;

  /// No description provided for @joinFamily.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get joinFamily;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @requestPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get requestPendingTitle;

  /// No description provided for @requestPendingBody.
  ///
  /// In en, this message translates to:
  /// **'A parent in the family needs to approve your request. You\'ll move in automatically.'**
  String get requestPendingBody;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @requestRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get requestRejectedTitle;

  /// No description provided for @requestRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'A parent declined your request. Check the code with them and try again.'**
  String get requestRejectedBody;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite family members'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Share this code. You\'ll approve each person before they join.'**
  String get inviteBody;

  /// No description provided for @inviteExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String inviteExpires(String date);

  /// No description provided for @generateCode.
  ///
  /// In en, this message translates to:
  /// **'Get an invite code'**
  String get generateCode;

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Join our family on FamilyFlow with invite code {code}'**
  String inviteShareText(String code);

  /// No description provided for @pendingRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting to join'**
  String get pendingRequestsTitle;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get reject;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersTitle;

  /// No description provided for @youSuffix.
  ///
  /// In en, this message translates to:
  /// **'(you)'**
  String get youSuffix;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeMember;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeMemberTitle(String name);

  /// No description provided for @removeMemberBody.
  ///
  /// In en, this message translates to:
  /// **'They lose access to this family\'s results and challenges. Kudos they sent or received are deleted.'**
  String get removeMemberBody;

  /// No description provided for @leaveFamily.
  ///
  /// In en, this message translates to:
  /// **'Leave family'**
  String get leaveFamily;

  /// No description provided for @leaveFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll stop seeing this family\'s results and challenges. Your own results here are removed, and so are the Kudos you sent or received.'**
  String get leaveFamilyBody;

  /// No description provided for @leaveFamilyLastParentBody.
  ///
  /// In en, this message translates to:
  /// **'If you are the last parent, the family is removed for everyone.'**
  String get leaveFamilyLastParentBody;

  /// No description provided for @deleteAccountGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'Next, confirm with your Google account.'**
  String get deleteAccountGoogleNote;

  /// No description provided for @deleteAccountFamilyNote.
  ///
  /// In en, this message translates to:
  /// **'You will also leave your family. If you are its last parent, the family is removed for everyone.'**
  String get deleteAccountFamilyNote;

  /// No description provided for @errInvalidInviteCode.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t work. It may have expired — ask for a new one.'**
  String get errInvalidInviteCode;

  /// No description provided for @assessmentTitleSelf.
  ///
  /// In en, this message translates to:
  /// **'Parenting self-check'**
  String get assessmentTitleSelf;

  /// No description provided for @assessmentTitleChild.
  ///
  /// In en, this message translates to:
  /// **'How you see {name}'**
  String assessmentTitleChild(String name);

  /// No description provided for @assessmentIntro.
  ///
  /// In en, this message translates to:
  /// **'24 statements, about 5 minutes. Answer how things usually are. There are no right or wrong answers.'**
  String get assessmentIntro;

  /// No description provided for @assessmentDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a self-reflection tool for families, not a psychological assessment. If you or someone in your family feels persistently distressed or unsafe, please reach out to a school counsellor or a professional.'**
  String get assessmentDisclaimer;

  /// No description provided for @assessmentChildPrivacy.
  ///
  /// In en, this message translates to:
  /// **'{name} will see your overall scores and style, never your individual answers.'**
  String assessmentChildPrivacy(String name);

  /// No description provided for @startAssessment.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startAssessment;

  /// No description provided for @resumeAssessment.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get resumeAssessment;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @previousQuestion.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get previousQuestion;

  /// No description provided for @seeResult.
  ///
  /// In en, this message translates to:
  /// **'See my result'**
  String get seeResult;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get resultTitle;

  /// No description provided for @resultLeadSelf.
  ///
  /// In en, this message translates to:
  /// **'Your style is closest to'**
  String get resultLeadSelf;

  /// No description provided for @resultLeadChild.
  ///
  /// In en, this message translates to:
  /// **'In your eyes, {name}\'s style is closest to'**
  String resultLeadChild(String name);

  /// No description provided for @dimWarmth.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get dimWarmth;

  /// No description provided for @dimDemandingness.
  ///
  /// In en, this message translates to:
  /// **'Demandingness'**
  String get dimDemandingness;

  /// No description provided for @sinceLastTitle.
  ///
  /// In en, this message translates to:
  /// **'Since last time ({date})'**
  String sinceLastTitle(String date);

  /// No description provided for @sinceLastSame.
  ///
  /// In en, this message translates to:
  /// **'{dimension}: about the same'**
  String sinceLastSame(String dimension);

  /// No description provided for @sinceLastDiff.
  ///
  /// In en, this message translates to:
  /// **'{dimension}: {direction, select, higher{higher} other{lower}} than last time ({from} → {to})'**
  String sinceLastDiff(String dimension, String direction, int from, int to);

  /// No description provided for @styleAuthoritative.
  ///
  /// In en, this message translates to:
  /// **'Authoritative'**
  String get styleAuthoritative;

  /// No description provided for @styleAuthoritarian.
  ///
  /// In en, this message translates to:
  /// **'Authoritarian'**
  String get styleAuthoritarian;

  /// No description provided for @stylePermissive.
  ///
  /// In en, this message translates to:
  /// **'Permissive'**
  String get stylePermissive;

  /// No description provided for @styleNeglectful.
  ///
  /// In en, this message translates to:
  /// **'Neglectful'**
  String get styleNeglectful;

  /// No description provided for @styleDescAuthoritative.
  ///
  /// In en, this message translates to:
  /// **'High warmth and high demandingness: caring about feelings while keeping clear rules that are explained.'**
  String get styleDescAuthoritative;

  /// No description provided for @styleDescAuthoritarian.
  ///
  /// In en, this message translates to:
  /// **'High demandingness, lower warmth: discipline and obedience come first, with less explaining and listening.'**
  String get styleDescAuthoritarian;

  /// No description provided for @styleDescPermissive.
  ///
  /// In en, this message translates to:
  /// **'High warmth, lower demandingness: a close relationship, with few rules or little follow-through.'**
  String get styleDescPermissive;

  /// No description provided for @styleDescNeglectful.
  ///
  /// In en, this message translates to:
  /// **'Lower warmth and lower demandingness: little day-to-day attention or structure, which is common when a family is busy or under stress.'**
  String get styleDescNeglectful;

  /// No description provided for @tryThis.
  ///
  /// In en, this message translates to:
  /// **'Try this'**
  String get tryThis;

  /// No description provided for @seeAllAdvice.
  ///
  /// In en, this message translates to:
  /// **'See all advice'**
  String get seeAllAdvice;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @selfCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Your self-check'**
  String get selfCheckTitle;

  /// No description provided for @notDoneYet.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get notDoneYet;

  /// No description provided for @lastResult.
  ///
  /// In en, this message translates to:
  /// **'Last: {style} · {date}'**
  String lastResult(String style, String date);

  /// No description provided for @pulseDue.
  ///
  /// In en, this message translates to:
  /// **'Last time was {days} days ago. See what changed'**
  String pulseDue(int days);

  /// No description provided for @takeIt.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get takeIt;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @rateParentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your parents'**
  String get rateParentsTitle;

  /// No description provided for @notRatedYet.
  ///
  /// In en, this message translates to:
  /// **'Not rated yet'**
  String get notRatedYet;

  /// No description provided for @rateAction.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rateAction;

  /// No description provided for @allStyles.
  ///
  /// In en, this message translates to:
  /// **'All styles'**
  String get allStyles;

  /// No description provided for @allTopics.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get allTopics;

  /// No description provided for @tagBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get tagBedtime;

  /// No description provided for @tagScreens.
  ///
  /// In en, this message translates to:
  /// **'Screens'**
  String get tagScreens;

  /// No description provided for @tagStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get tagStudy;

  /// No description provided for @tagFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get tagFriends;

  /// No description provided for @tagChores.
  ///
  /// In en, this message translates to:
  /// **'Chores'**
  String get tagChores;

  /// No description provided for @tagEmotions.
  ///
  /// In en, this message translates to:
  /// **'Emotions'**
  String get tagEmotions;

  /// No description provided for @tagMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tagMoney;

  /// No description provided for @tagRespect.
  ///
  /// In en, this message translates to:
  /// **'Respect'**
  String get tagRespect;

  /// No description provided for @weeklyChallenge.
  ///
  /// In en, this message translates to:
  /// **'This week\'s challenge'**
  String get weeklyChallenge;

  /// No description provided for @adviceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No advice matches these filters.'**
  String get adviceEmpty;

  /// No description provided for @compareNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Create or join a Family on Home to compare views.'**
  String get compareNoFamily;

  /// No description provided for @compareSelfName.
  ///
  /// In en, this message translates to:
  /// **'{name} (self)'**
  String compareSelfName(String name);

  /// No description provided for @compareInviteSelf.
  ///
  /// In en, this message translates to:
  /// **'Take your self-check to put your own view on the chart.'**
  String get compareInviteSelf;

  /// No description provided for @compareInviteChildren.
  ///
  /// In en, this message translates to:
  /// **'Ask your Children to rate you. Their views show up here.'**
  String get compareInviteChildren;

  /// No description provided for @compareNoChildren.
  ///
  /// In en, this message translates to:
  /// **'No Children in the Family yet. Invite one from Home.'**
  String get compareNoChildren;

  /// No description provided for @compareParentNoSelf.
  ///
  /// In en, this message translates to:
  /// **'{parent} has not done a self-check yet. Ask them to take it.'**
  String compareParentNoSelf(String parent);

  /// No description provided for @compareChildNone.
  ///
  /// In en, this message translates to:
  /// **'Rate a Parent to see how your views compare.'**
  String get compareChildNone;

  /// No description provided for @compareRateParent.
  ///
  /// In en, this message translates to:
  /// **'Rate {parent}'**
  String compareRateParent(String parent);

  /// No description provided for @gapSame.
  ///
  /// In en, this message translates to:
  /// **'{child} and {parent} see {dimension, select, warmth{warmth} other{demandingness}} about the same way.'**
  String gapSame(String child, String parent, String dimension);

  /// No description provided for @gapDiff.
  ///
  /// In en, this message translates to:
  /// **'{child} experiences {size, select, large{much} other{a bit}} {direction, select, more{more} other{less}} {dimension, select, warmth{warmth} other{demandingness}} than {parent} sees in their self-check.'**
  String gapDiff(
    String child,
    String parent,
    String dimension,
    String size,
    String direction,
  );

  /// No description provided for @chartQuadrantLabel.
  ///
  /// In en, this message translates to:
  /// **'Quadrant chart. Warmth runs across, demandingness up, the midpoint is 50.'**
  String get chartQuadrantLabel;

  /// No description provided for @chartPoint.
  ///
  /// In en, this message translates to:
  /// **'{name}: warmth {warmth}, demandingness {demandingness}, {style}.'**
  String chartPoint(String name, int warmth, int demandingness, String style);

  /// No description provided for @chartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results yet.'**
  String get chartEmpty;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historySummary.
  ///
  /// In en, this message translates to:
  /// **'{dimension} over time. {series}'**
  String historySummary(String dimension, String series);

  /// No description provided for @historyNotComparable.
  ///
  /// In en, this message translates to:
  /// **'A dashed line marks a new question version. Scores on either side of it are not directly comparable.'**
  String get historyNotComparable;

  /// No description provided for @historyVersion.
  ///
  /// In en, this message translates to:
  /// **'v{major}'**
  String historyVersion(String major);

  /// No description provided for @startChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start as a Family Challenge'**
  String get startChallenge;

  /// No description provided for @newChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'New Challenge'**
  String get newChallengeTitle;

  /// No description provided for @challengeWeekInfo.
  ///
  /// In en, this message translates to:
  /// **'7 days from today. Each Participant checks in once a day.'**
  String get challengeWeekInfo;

  /// No description provided for @challengeParticipants.
  ///
  /// In en, this message translates to:
  /// **'Who takes part?'**
  String get challengeParticipants;

  /// No description provided for @challengeNeedParticipant.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one person.'**
  String get challengeNeedParticipant;

  /// No description provided for @startAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startAction;

  /// No description provided for @errChallengeActive.
  ///
  /// In en, this message translates to:
  /// **'Your family already has a Challenge this week. Finish that one first.'**
  String get errChallengeActive;

  /// No description provided for @challengeTitle.
  ///
  /// In en, this message translates to:
  /// **'This week\'s Challenge'**
  String get challengeTitle;

  /// No description provided for @challengeDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of 7'**
  String challengeDay(int day);

  /// No description provided for @checkInToday.
  ///
  /// In en, this message translates to:
  /// **'Check in today'**
  String get checkInToday;

  /// No description provided for @checkedInToday.
  ///
  /// In en, this message translates to:
  /// **'You checked in today.'**
  String get checkedInToday;

  /// No description provided for @challengeNone.
  ///
  /// In en, this message translates to:
  /// **'No Challenge yet. Pick one from an Advice card.'**
  String get challengeNone;

  /// No description provided for @browseAdvice.
  ///
  /// In en, this message translates to:
  /// **'Browse Advice'**
  String get browseAdvice;

  /// No description provided for @challengeFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Week finished'**
  String get challengeFinishedTitle;

  /// No description provided for @challengeRowSummary.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count} of 7 days'**
  String challengeRowSummary(String name, int count);

  /// No description provided for @startNextChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start the next one'**
  String get startNextChallenge;

  /// No description provided for @formerMember.
  ///
  /// In en, this message translates to:
  /// **'Former member'**
  String get formerMember;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get activityTitle;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get activityEmpty;

  /// No description provided for @activityMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined the family'**
  String activityMemberJoined(String name);

  /// No description provided for @activityMemberLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} left the family'**
  String activityMemberLeft(String name);

  /// No description provided for @activityAssessmentDone.
  ///
  /// In en, this message translates to:
  /// **'{name} finished an Assessment'**
  String activityAssessmentDone(String name);

  /// No description provided for @activityChallengeStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} started a Challenge'**
  String activityChallengeStarted(String name);

  /// No description provided for @activityChallengeFinished.
  ///
  /// In en, this message translates to:
  /// **'A Challenge week finished'**
  String get activityChallengeFinished;

  /// No description provided for @activityShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String activityShowAll(int count);

  /// No description provided for @activityShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get activityShowLess;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @remindersWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get remindersWeekly;

  /// No description provided for @remindersWeeklySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Once a week: how is the family doing?'**
  String get remindersWeeklySubtitle;

  /// No description provided for @remindersDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge check-in'**
  String get remindersDaily;

  /// No description provided for @remindersDailySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every day of a Challenge you take part in, until you check in.'**
  String get remindersDailySubtitle;

  /// No description provided for @remindersEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening mood & talk'**
  String get remindersEvening;

  /// No description provided for @remindersEveningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A gentle evening nudge to share your mood weather or draw tonight\'s Talk Card.'**
  String get remindersEveningSubtitle;

  /// No description provided for @remindersDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get remindersDay;

  /// No description provided for @remindersTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get remindersTime;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this app. Allow them in the system settings to get Reminders.'**
  String get remindersPermissionDenied;

  /// No description provided for @reminderWeeklyBody.
  ///
  /// In en, this message translates to:
  /// **'Take a minute to check in with your family.'**
  String get reminderWeeklyBody;

  /// No description provided for @reminderDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget today\'s Challenge check-in.'**
  String get reminderDailyBody;

  /// No description provided for @reminderEveningBody.
  ///
  /// In en, this message translates to:
  /// **'How\'s your sky tonight? Share your mood weather or draw a Talk Card.'**
  String get reminderEveningBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @errAssistantBusy.
  ///
  /// In en, this message translates to:
  /// **'The Assistant is busy right now. Please try again in a minute.'**
  String get errAssistantBusy;

  /// No description provided for @errAssistantBlocked.
  ///
  /// In en, this message translates to:
  /// **'The Assistant can\'t answer that. Try saying it another way. If you or someone in your family feels unsafe, contact your local emergency services, a school counsellor or a professional now.'**
  String get errAssistantBlocked;

  /// No description provided for @errAssistantRegion.
  ///
  /// In en, this message translates to:
  /// **'The Assistant isn\'t available in your country or region.'**
  String get errAssistantRegion;

  /// No description provided for @assistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistantTitle;

  /// No description provided for @assistantNotice.
  ///
  /// In en, this message translates to:
  /// **'Your messages pass through FamilyFlow\'s relay on Cloudflare, which keeps nothing, to Google\'s Gemini service, which may use them to improve its products, and human reviewers may read them. Don\'t enter real names, addresses or other personal details. The Assistant is an AI, not a person or a professional.'**
  String get assistantNotice;

  /// No description provided for @assistantHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get assistantHint;

  /// No description provided for @assistantSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// No description provided for @assistantClear.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get assistantClear;

  /// No description provided for @assistantClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this conversation from this phone?'**
  String get assistantClearConfirm;

  /// No description provided for @assistantUnderAge.
  ///
  /// In en, this message translates to:
  /// **'The Assistant is for users 18 and over.'**
  String get assistantUnderAge;

  /// No description provided for @assistantEmulator.
  ///
  /// In en, this message translates to:
  /// **'The Assistant is not available in this version of the app.'**
  String get assistantEmulator;

  /// No description provided for @assistantEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk it through'**
  String get assistantEntryTitle;

  /// No description provided for @assistantEntryBody.
  ///
  /// In en, this message translates to:
  /// **'A private chat that helps you see the other side and find the words.'**
  String get assistantEntryBody;

  /// No description provided for @assistantAskAbout.
  ///
  /// In en, this message translates to:
  /// **'Ask the Assistant'**
  String get assistantAskAbout;

  /// No description provided for @assistantThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get assistantThinking;

  /// No description provided for @assistantQuickSayItBetter.
  ///
  /// In en, this message translates to:
  /// **'Say It Better'**
  String get assistantQuickSayItBetter;

  /// No description provided for @assistantQuickChallenge.
  ///
  /// In en, this message translates to:
  /// **'7-day challenge'**
  String get assistantQuickChallenge;

  /// No description provided for @assistantQuickPerspective.
  ///
  /// In en, this message translates to:
  /// **'See their side'**
  String get assistantQuickPerspective;

  /// No description provided for @assistantQuickChallengePrompt.
  ///
  /// In en, this message translates to:
  /// **'Suggest one small 7-day Family Challenge we can try together this week.'**
  String get assistantQuickChallengePrompt;

  /// No description provided for @assistantQuickPerspectivePrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me understand how the other person may be feeling right now.'**
  String get assistantQuickPerspectivePrompt;

  /// No description provided for @assistantSayItBetterBanner.
  ///
  /// In en, this message translates to:
  /// **'Say It Better · Draft what you want to say'**
  String get assistantSayItBetterBanner;

  /// No description provided for @assistantSayItBetterHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Why are you still on your phone?!'**
  String get assistantSayItBetterHint;

  /// No description provided for @assistantSayItBetterExit.
  ///
  /// In en, this message translates to:
  /// **'Exit Say It Better mode'**
  String get assistantSayItBetterExit;

  /// No description provided for @assistantCardSayItBetterTitle.
  ///
  /// In en, this message translates to:
  /// **'Say It Better'**
  String get assistantCardSayItBetterTitle;

  /// No description provided for @assistantCardBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get assistantCardBefore;

  /// No description provided for @assistantCardAfter.
  ///
  /// In en, this message translates to:
  /// **'Try saying'**
  String get assistantCardAfter;

  /// No description provided for @assistantCardPerspective.
  ///
  /// In en, this message translates to:
  /// **'How they may hear it'**
  String get assistantCardPerspective;

  /// No description provided for @assistantCardCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get assistantCardCopy;

  /// No description provided for @assistantCardCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get assistantCardCopied;

  /// No description provided for @assistantCardChallengePill.
  ///
  /// In en, this message translates to:
  /// **'7-Day Challenge'**
  String get assistantCardChallengePill;

  /// No description provided for @assistantCardChallengeSoloHint.
  ///
  /// In en, this message translates to:
  /// **'Try this for 7 days on your own, or join a Family to check in together.'**
  String get assistantCardChallengeSoloHint;

  /// No description provided for @assistantCraftingCard.
  ///
  /// In en, this message translates to:
  /// **'Shaping a suggestion card…'**
  String get assistantCraftingCard;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @talkDeckTitle.
  ///
  /// In en, this message translates to:
  /// **'Tonight\'s Talk Card'**
  String get talkDeckTitle;

  /// No description provided for @talkDeckEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Draw a gentle question, seal your thought, and reveal together.'**
  String get talkDeckEntryBody;

  /// No description provided for @talkDeckEntryWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} sealed · Add yours to reveal'**
  String talkDeckEntryWaiting(int count);

  /// No description provided for @talkDeckEntryRevealed.
  ///
  /// In en, this message translates to:
  /// **'Revealed together · Tap to read'**
  String get talkDeckEntryRevealed;

  /// No description provided for @talkDeckTryCard.
  ///
  /// In en, this message translates to:
  /// **'Try a Talk Card'**
  String get talkDeckTryCard;

  /// No description provided for @talkThemeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get talkThemeAll;

  /// No description provided for @talkThemeWarmth.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get talkThemeWarmth;

  /// No description provided for @talkThemeBoundaries.
  ///
  /// In en, this message translates to:
  /// **'Boundaries'**
  String get talkThemeBoundaries;

  /// No description provided for @talkThemeAppreciation.
  ///
  /// In en, this message translates to:
  /// **'Appreciation'**
  String get talkThemeAppreciation;

  /// No description provided for @talkThemeDreams.
  ///
  /// In en, this message translates to:
  /// **'Curiosity'**
  String get talkThemeDreams;

  /// No description provided for @talkFlipToTips.
  ///
  /// In en, this message translates to:
  /// **'Flip for tips'**
  String get talkFlipToTips;

  /// No description provided for @talkFlipToPrompt.
  ///
  /// In en, this message translates to:
  /// **'Back to question'**
  String get talkFlipToPrompt;

  /// No description provided for @talkParentTipLabel.
  ///
  /// In en, this message translates to:
  /// **'Listening tip for parents'**
  String get talkParentTipLabel;

  /// No description provided for @talkChildStarterLabel.
  ///
  /// In en, this message translates to:
  /// **'Sentence starter (tap to use)'**
  String get talkChildStarterLabel;

  /// No description provided for @talkAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a short, honest thought…'**
  String get talkAnswerHint;

  /// No description provided for @talkSealAnswer.
  ///
  /// In en, this message translates to:
  /// **'Seal my thought'**
  String get talkSealAnswer;

  /// No description provided for @talkSealedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your thought is sealed'**
  String get talkSealedTitle;

  /// No description provided for @talkSealedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for one more family member to answer so you can reveal together.'**
  String get talkSealedWaiting;

  /// No description provided for @talkOthersWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 family member has already sealed an answer—add yours to reveal!} other{{count} family members have already sealed answers—add yours to reveal!}}'**
  String talkOthersWaiting(int count);

  /// No description provided for @talkRevealedTitle.
  ///
  /// In en, this message translates to:
  /// **'Revealed together'**
  String get talkRevealedTitle;

  /// No description provided for @talkDrawAnother.
  ///
  /// In en, this message translates to:
  /// **'Draw another card'**
  String get talkDrawAnother;

  /// No description provided for @talkNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Join or create a family to share Talk Cards together.'**
  String get talkNoFamily;

  /// No description provided for @kudosTitle.
  ///
  /// In en, this message translates to:
  /// **'Kudos Jar'**
  String get kudosTitle;

  /// No description provided for @kudosEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Kudos yet. Write the first thank-you'**
  String get kudosEmpty;

  /// No description provided for @kudosGive.
  ///
  /// In en, this message translates to:
  /// **'Give Kudos'**
  String get kudosGive;

  /// No description provided for @kudosRecipient.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get kudosRecipient;

  /// No description provided for @kudosHint.
  ///
  /// In en, this message translates to:
  /// **'What did they do well?'**
  String get kudosHint;

  /// No description provided for @kudosNotice.
  ///
  /// In en, this message translates to:
  /// **'Everyone in your family can see this'**
  String get kudosNotice;

  /// No description provided for @kudosFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish the sentence, then send it'**
  String get kudosFinish;

  /// No description provided for @kudosNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Join or create a family to give Kudos.'**
  String get kudosNoFamily;

  /// No description provided for @kudosTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long. Please shorten it'**
  String get kudosTooLong;

  /// No description provided for @kudosFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String kudosFromTo(String from, String to);

  /// No description provided for @kudosFromToLabel.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String kudosFromToLabel(String from, String to);

  /// No description provided for @kudosDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this Kudos?'**
  String get kudosDeleteTitle;

  /// No description provided for @kudosStarterHelp.
  ///
  /// In en, this message translates to:
  /// **'Thank you for helping with …'**
  String get kudosStarterHelp;

  /// No description provided for @kudosStarterListen.
  ///
  /// In en, this message translates to:
  /// **'Thank you for listening when …'**
  String get kudosStarterListen;

  /// No description provided for @kudosStarterRemember.
  ///
  /// In en, this message translates to:
  /// **'Thank you for remembering …'**
  String get kudosStarterRemember;

  /// No description provided for @kudosStarterEffort.
  ///
  /// In en, this message translates to:
  /// **'You worked hard on …'**
  String get kudosStarterEffort;

  /// No description provided for @kudosStarterLaugh.
  ///
  /// In en, this message translates to:
  /// **'You made me laugh when …'**
  String get kudosStarterLaugh;

  /// No description provided for @kudosStarterPatient.
  ///
  /// In en, this message translates to:
  /// **'Thank you for being patient with …'**
  String get kudosStarterPatient;

  /// No description provided for @moodWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mood weather'**
  String get moodWeatherTitle;

  /// No description provided for @moodWeatherHomePrompt.
  ///
  /// In en, this message translates to:
  /// **'How does your sky feel today? Tap to share.'**
  String get moodWeatherHomePrompt;

  /// No description provided for @moodWeatherCheckedCount.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} checked in today'**
  String moodWeatherCheckedCount(int checked, int total);

  /// No description provided for @moodWeatherOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open forecast & notes'**
  String get moodWeatherOpenAction;

  /// No description provided for @moodWeatherAddNoteOrHistory.
  ///
  /// In en, this message translates to:
  /// **'Add note & 7-day history'**
  String get moodWeatherAddNoteOrHistory;

  /// No description provided for @moodCheckInHeading.
  ///
  /// In en, this message translates to:
  /// **'Check in for today'**
  String get moodCheckInHeading;

  /// No description provided for @moodUpdateHeading.
  ///
  /// In en, this message translates to:
  /// **'Update today\'s weather'**
  String get moodUpdateHeading;

  /// No description provided for @moodWeatherComposerHint.
  ///
  /// In en, this message translates to:
  /// **'A quick signal so your family knows how to meet you where you are.'**
  String get moodWeatherComposerHint;

  /// No description provided for @moodNeedHeading.
  ///
  /// In en, this message translates to:
  /// **'What would help today? (optional)'**
  String get moodNeedHeading;

  /// No description provided for @moodNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Short note (optional)'**
  String get moodNoteLabel;

  /// No description provided for @moodNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Big test tomorrow, or excited for dinner'**
  String get moodNoteHint;

  /// No description provided for @moodSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Share weather'**
  String get moodSaveAction;

  /// No description provided for @moodUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update weather'**
  String get moodUpdateAction;

  /// No description provided for @moodClearToday.
  ///
  /// In en, this message translates to:
  /// **'Clear today'**
  String get moodClearToday;

  /// No description provided for @moodWeatherSaved.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mood weather saved.'**
  String get moodWeatherSaved;

  /// No description provided for @moodSunny.
  ///
  /// In en, this message translates to:
  /// **'Sunny'**
  String get moodSunny;

  /// No description provided for @moodPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get moodPartlyCloudy;

  /// No description provided for @moodRainy.
  ///
  /// In en, this message translates to:
  /// **'Rainy'**
  String get moodRainy;

  /// No description provided for @moodStormy.
  ///
  /// In en, this message translates to:
  /// **'Stormy'**
  String get moodStormy;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Foggy & tired'**
  String get moodTired;

  /// No description provided for @moodNeedSpace.
  ///
  /// In en, this message translates to:
  /// **'Quiet space'**
  String get moodNeedSpace;

  /// No description provided for @moodNeedListen.
  ///
  /// In en, this message translates to:
  /// **'Listening ear'**
  String get moodNeedListen;

  /// No description provided for @moodNeedHug.
  ///
  /// In en, this message translates to:
  /// **'Warm hug'**
  String get moodNeedHug;

  /// No description provided for @moodNeedCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Good news'**
  String get moodNeedCelebrate;

  /// No description provided for @moodEmpathySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle care note'**
  String get moodEmpathySectionTitle;

  /// No description provided for @moodEmpathyStormy.
  ///
  /// In en, this message translates to:
  /// **'{name} is having a stormy day. Keeping your voice calm and offering a little patience can help ease the pressure.'**
  String moodEmpathyStormy(String name);

  /// No description provided for @moodEmpathyRainy.
  ///
  /// In en, this message translates to:
  /// **'{name} is having a rainy day. A kind check-in or small thoughtful gesture can go a long way.'**
  String moodEmpathyRainy(String name);

  /// No description provided for @moodEmpathyTired.
  ///
  /// In en, this message translates to:
  /// **'{name} is running low on energy today. Keeping expectations light and giving room to rest can really help.'**
  String moodEmpathyTired(String name);

  /// No description provided for @moodEmpathySpace.
  ///
  /// In en, this message translates to:
  /// **'{name} feels {mood} today and could use some quiet space. Let them know you\'re nearby whenever they\'re ready.'**
  String moodEmpathySpace(String name, String mood);

  /// No description provided for @moodEmpathyListen.
  ///
  /// In en, this message translates to:
  /// **'{name} feels {mood} today and would welcome a listening ear. Try hearing them out before offering fixes.'**
  String moodEmpathyListen(String name, String mood);

  /// No description provided for @moodEmpathyHug.
  ///
  /// In en, this message translates to:
  /// **'{name} feels {mood} today and could use a warm hug or small comforting gesture.'**
  String moodEmpathyHug(String name, String mood);

  /// No description provided for @moodEmpathyDefault.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in as {mood} today. A gentle moment of connection can make their day brighter.'**
  String moodEmpathyDefault(String name, String mood);

  /// No description provided for @moodTodayFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family sky today'**
  String get moodTodayFamilyTitle;

  /// No description provided for @moodNotCheckedInYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked in yet'**
  String get moodNotCheckedInYet;

  /// No description provided for @moodHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Past 7 days'**
  String get moodHistoryTitle;

  /// No description provided for @moodHistoryRowSummary.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count} of 7 days checked in, today {todayMood}'**
  String moodHistoryRowSummary(String name, int count, String todayMood);

  /// No description provided for @wrappedCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Family Wrapped'**
  String get wrappedCardTitle;

  /// No description provided for @wrappedCardSubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'{checkIns, plural, =1{1 check-in} other{{checkIns} check-ins}} · {moods, plural, =1{1 mood} other{{moods} moods}} · {talks, plural, =1{1 talk} other{{talks} talks}}'**
  String wrappedCardSubtitleActive(int checkIns, int moods, int talks);

  /// No description provided for @wrappedCardSubtitleFresh.
  ///
  /// In en, this message translates to:
  /// **'See your family\'s week in review'**
  String get wrappedCardSubtitleFresh;

  /// No description provided for @wrappedCardAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get wrappedCardAction;

  /// No description provided for @wrappedScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Wrapped'**
  String get wrappedScreenTitle;

  /// No description provided for @wrappedSlideCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String wrappedSlideCounter(int current, int total);

  /// No description provided for @wrappedPrevious.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get wrappedPrevious;

  /// No description provided for @wrappedNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get wrappedNext;

  /// No description provided for @wrappedDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wrappedDone;

  /// No description provided for @wrappedShare.
  ///
  /// In en, this message translates to:
  /// **'Share summary'**
  String get wrappedShare;

  /// No description provided for @wrappedToneThriving.
  ///
  /// In en, this message translates to:
  /// **'What a connected week!'**
  String get wrappedToneThriving;

  /// No description provided for @wrappedToneSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady steps together'**
  String get wrappedToneSteady;

  /// No description provided for @wrappedToneFresh.
  ///
  /// In en, this message translates to:
  /// **'A fresh week ahead'**
  String get wrappedToneFresh;

  /// No description provided for @wrappedCoverSubThriving.
  ///
  /// In en, this message translates to:
  /// **'Your family showed up for each other again and again.'**
  String get wrappedCoverSubThriving;

  /// No description provided for @wrappedCoverSubSteady.
  ///
  /// In en, this message translates to:
  /// **'Small check-ins and honest reflections keep your family close.'**
  String get wrappedCoverSubSteady;

  /// No description provided for @wrappedCoverSubFresh.
  ///
  /// In en, this message translates to:
  /// **'Every family has quiet weeks. Pick one small moment to share next.'**
  String get wrappedCoverSubFresh;

  /// No description provided for @wrappedMetricCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get wrappedMetricCheckIns;

  /// No description provided for @wrappedMetricMoods.
  ///
  /// In en, this message translates to:
  /// **'Mood skies'**
  String get wrappedMetricMoods;

  /// No description provided for @wrappedMetricTalks.
  ///
  /// In en, this message translates to:
  /// **'Talks revealed'**
  String get wrappedMetricTalks;

  /// No description provided for @wrappedMetricAssessments.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get wrappedMetricAssessments;

  /// No description provided for @wrappedMetricMoments.
  ///
  /// In en, this message translates to:
  /// **'Moments'**
  String get wrappedMetricMoments;

  /// No description provided for @wrappedConnectionMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Family mood weather'**
  String get wrappedConnectionMoodTitle;

  /// No description provided for @wrappedMoodDominant.
  ///
  /// In en, this message translates to:
  /// **'Mostly {mood} this week'**
  String wrappedMoodDominant(String mood);

  /// No description provided for @wrappedMoodSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check-in} other{{count} check-ins}} from {members, plural, =1{1 family member} other{{members} family members}}'**
  String wrappedMoodSummary(int count, int members);

  /// No description provided for @wrappedMoodRoughCareNote.
  ///
  /// In en, this message translates to:
  /// **'Showing up honestly on rainy or low-energy days builds quiet trust.'**
  String get wrappedMoodRoughCareNote;

  /// No description provided for @wrappedMoodEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in with your family sky'**
  String get wrappedMoodEmptyTitle;

  /// No description provided for @wrappedMoodEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a weather icon on Home each day so everyone knows how to meet you where you are.'**
  String get wrappedMoodEmptyBody;

  /// No description provided for @wrappedConnectionTalkTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk Deck moments'**
  String get wrappedConnectionTalkTitle;

  /// No description provided for @wrappedTalkSummaryRevealed.
  ///
  /// In en, this message translates to:
  /// **'{revealed, plural, =1{1 Talk Card revealed together} other{{revealed} Talk Cards revealed together}}'**
  String wrappedTalkSummaryRevealed(int revealed);

  /// No description provided for @wrappedTalkReflectionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 honest thought sealed this week.} other{{count} honest thoughts sealed this week.}}'**
  String wrappedTalkReflectionsCount(int count);

  /// No description provided for @wrappedTalkSealedOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thought sealed so far} other{{count} thoughts sealed so far}}'**
  String wrappedTalkSealedOnlyTitle(int count);

  /// No description provided for @wrappedTalkSealedOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'One more family member answering unlocks a mutual reveal together.'**
  String get wrappedTalkSealedOnlyBody;

  /// No description provided for @wrappedTalkPendingCallout.
  ///
  /// In en, this message translates to:
  /// **'Someone in your family sealed a card waiting for your answer.'**
  String get wrappedTalkPendingCallout;

  /// No description provided for @wrappedTalkEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for a gentle conversation?'**
  String get wrappedTalkEmptyTitle;

  /// No description provided for @wrappedTalkEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Draw a Talk Card on Home, seal your thought, and reveal answers together.'**
  String get wrappedTalkEmptyBody;

  /// No description provided for @wrappedChallengeSlideTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenge spotlight'**
  String get wrappedChallengeSlideTitle;

  /// No description provided for @wrappedChallengeCompletion.
  ///
  /// In en, this message translates to:
  /// **'{percent}% team completion'**
  String wrappedChallengeCompletion(int percent);

  /// No description provided for @wrappedChallengeCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Week completed'**
  String get wrappedChallengeCompletedBadge;

  /// No description provided for @wrappedChallengeInProgressBadge.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get wrappedChallengeInProgressBadge;

  /// No description provided for @wrappedChallengeTopBadge.
  ///
  /// In en, this message translates to:
  /// **'Most steady'**
  String get wrappedChallengeTopBadge;

  /// No description provided for @wrappedChallengeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for a 7-day habit?'**
  String get wrappedChallengeEmptyTitle;

  /// No description provided for @wrappedChallengeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one practical idea from Advice and check in together for a week.'**
  String get wrappedChallengeEmptyBody;

  /// No description provided for @wrappedUnderstandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding each other'**
  String get wrappedUnderstandingTitle;

  /// No description provided for @wrappedGapAlignedBadge.
  ///
  /// In en, this message translates to:
  /// **'In sync'**
  String get wrappedGapAlignedBadge;

  /// No description provided for @wrappedGapTalkBadge.
  ///
  /// In en, this message translates to:
  /// **'Worth a chat'**
  String get wrappedGapTalkBadge;

  /// No description provided for @wrappedTrendUp.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {dimension, select, warmth{warmth} other{demandingness}} perception rose by {delta} pts since last time.'**
  String wrappedTrendUp(String name, String dimension, int delta);

  /// No description provided for @wrappedTrendDown.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {dimension, select, warmth{warmth} other{demandingness}} perception shifted by {delta} pts since last time.'**
  String wrappedTrendDown(String name, String dimension, int delta);

  /// No description provided for @wrappedAssessmentsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} assessments logged in the last 7 days'**
  String wrappedAssessmentsThisWeek(int count);

  /// No description provided for @wrappedUnderstandingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'See both sides clearly'**
  String get wrappedUnderstandingEmptyTitle;

  /// No description provided for @wrappedUnderstandingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When parents and kids both complete an assessment, your alignment highlights appear here.'**
  String get wrappedUnderstandingEmptyBody;

  /// No description provided for @wrappedNextWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Into next week'**
  String get wrappedNextWeekTitle;

  /// No description provided for @wrappedNextWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Small, warm conversations add up faster than big lectures.'**
  String get wrappedNextWeekBody;

  /// No description provided for @wrappedCtaCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Go check in today'**
  String get wrappedCtaCheckIn;

  /// No description provided for @wrappedCtaRevealTalk.
  ///
  /// In en, this message translates to:
  /// **'Answer tonight\'s Talk Card'**
  String get wrappedCtaRevealTalk;

  /// No description provided for @wrappedCtaCheckInMood.
  ///
  /// In en, this message translates to:
  /// **'Share today\'s mood weather'**
  String get wrappedCtaCheckInMood;

  /// No description provided for @wrappedCtaStartChallenge.
  ///
  /// In en, this message translates to:
  /// **'Browse Advice for a challenge'**
  String get wrappedCtaStartChallenge;

  /// No description provided for @wrappedCtaTakeAssessment.
  ///
  /// In en, this message translates to:
  /// **'Take an assessment'**
  String get wrappedCtaTakeAssessment;

  /// No description provided for @wrappedCtaCompare.
  ///
  /// In en, this message translates to:
  /// **'Explore Compare'**
  String get wrappedCtaCompare;

  /// No description provided for @wrappedShareText.
  ///
  /// In en, this message translates to:
  /// **'{family} · Weekly Family Wrapped ({range})\n• {checkIns} challenge check-ins\n• {moods} mood weather check-ins\n• {talks} Talk Cards revealed\n• {assessments} assessments this week\n\nGrowing closer with FamilyFlow.'**
  String wrappedShareText(
    String family,
    String range,
    int checkIns,
    int moods,
    int talks,
    int assessments,
  );

  /// No description provided for @sandboxEntryWelcome.
  ///
  /// In en, this message translates to:
  /// **'Explore Sample Family'**
  String get sandboxEntryWelcome;

  /// No description provided for @sandboxEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try Home, Compare, Advice & Weekly Wrapped with demo data — no account needed.'**
  String get sandboxEntrySubtitle;

  /// No description provided for @sandboxEntryCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to see it in action first?'**
  String get sandboxEntryCardTitle;

  /// No description provided for @sandboxEntryCardBody.
  ///
  /// In en, this message translates to:
  /// **'Explore a sample family with charts, a 7-day challenge, and Weekly Wrapped before creating your own.'**
  String get sandboxEntryCardBody;

  /// No description provided for @sandboxEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Preview sample family'**
  String get sandboxEntryButton;

  /// No description provided for @sandboxBannerBadge.
  ///
  /// In en, this message translates to:
  /// **'Sample Family · Demo'**
  String get sandboxBannerBadge;

  /// No description provided for @sandboxBannerHint.
  ///
  /// In en, this message translates to:
  /// **'Interactive preview — nothing here is saved.'**
  String get sandboxBannerHint;

  /// No description provided for @sandboxSwitchRole.
  ///
  /// In en, this message translates to:
  /// **'Viewing as'**
  String get sandboxSwitchRole;

  /// No description provided for @sandboxRoleParent.
  ///
  /// In en, this message translates to:
  /// **'{name} (Parent)'**
  String sandboxRoleParent(String name);

  /// No description provided for @sandboxRoleChild.
  ///
  /// In en, this message translates to:
  /// **'{name} (Teen)'**
  String sandboxRoleChild(String name);

  /// No description provided for @sandboxCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get sandboxCreateAccount;

  /// No description provided for @sandboxExitDemo.
  ///
  /// In en, this message translates to:
  /// **'Exit preview'**
  String get sandboxExitDemo;

  /// No description provided for @sandboxDemoOnlySnack.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: create or join a family to save your own progress.'**
  String get sandboxDemoOnlySnack;

  /// No description provided for @sandboxCheckedInSnack.
  ///
  /// In en, this message translates to:
  /// **'Checked in for demo! Your Weekly Wrapped updated live.'**
  String get sandboxCheckedInSnack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
