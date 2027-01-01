// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'FamilyFlow';

  @override
  String get tabHome => '首页';

  @override
  String get tabCompare => '对比';

  @override
  String get tabAdvice => '建议';

  @override
  String get tabSettings => '设置';

  @override
  String get welcomeTagline => '换个视角，看见彼此眼中的家。';

  @override
  String get signIn => '登录';

  @override
  String get continueWithGoogle => '使用 Google 继续';

  @override
  String get signUp => '注册账号';

  @override
  String get signOut => '退出登录';

  @override
  String get email => '邮箱';

  @override
  String get password => '密码';

  @override
  String get passwordHint => '至少 8 个字符';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get resetPasswordTitle => '重设密码';

  @override
  String get resetPasswordBody => '我们会发一封邮件，帮你设置新密码。';

  @override
  String get sendLink => '发送链接';

  @override
  String get resetEmailSent => '如果该邮箱已注册，重设链接已经发出。';

  @override
  String get noAccountYet => '第一次使用？注册账号';

  @override
  String get haveAccount => '已有账号？去登录';

  @override
  String get cancel => '取消';

  @override
  String get ok => '好';

  @override
  String get continueAction => '继续';

  @override
  String get profileSetupTitle => '关于你';

  @override
  String get profileSetupIntro => '这会决定你看到的问卷和建议。身份和出生年份之后不能修改。';

  @override
  String get roleLabel => '我是';

  @override
  String get roleParent => '家长';

  @override
  String get roleChild => '孩子';

  @override
  String get displayName => '家人看到的名字';

  @override
  String get birthYear => '出生年份';

  @override
  String get childPrivacyNote => '家长只能看到你的总体得分，看不到你每道题的答案。';

  @override
  String get useAnotherAccount => '换一个账号';

  @override
  String get underAgeTitle => 'FamilyFlow 适合 13 岁及以上';

  @override
  String get underAgeBody =>
      '谢谢你的关注！FamilyFlow 暂时不开放给 13 岁以下的孩子使用。这个账号会被删除，不会保留任何信息。';

  @override
  String get parentTooYoung => '家长需年满 18 岁。如果你未满 18 岁，请选择“孩子”。';

  @override
  String get fieldRequired => '必填';

  @override
  String get invalidEmailField => '请输入有效的邮箱';

  @override
  String get passwordTooShort => '至少 8 个字符';

  @override
  String get textTooLong => '太长了，请删短一点';

  @override
  String nameTooLong(int max) {
    return '最多 $max 个字符';
  }

  @override
  String get settingsProfile => '个人资料';

  @override
  String get settingsLanguage => '语言';

  @override
  String get languageZh => '中文';

  @override
  String get languageEn => 'English';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteAccountBody => '这会永久删除你的资料和登录方式，无法恢复。请输入密码确认。';

  @override
  String get deleteAccountConfirm => '永久删除';

  @override
  String get errNetwork => '没有网络连接，请检查网络后重试。';

  @override
  String get errInvalidCredentials => '邮箱或密码不正确。';

  @override
  String get errEmailInUse => '这个邮箱已经注册过了，试试直接登录。';

  @override
  String get errWeakPassword => '密码太简单了，请至少使用 8 个字符。';

  @override
  String get errInvalidEmail => '邮箱地址格式不对。';

  @override
  String get errTooManyRequests => '尝试次数太多，请稍后再试。';

  @override
  String get errRequiresRecentLogin => '为了安全，请重新登录后再试。';

  @override
  String get errPermissionDenied => '你没有权限进行这个操作。';

  @override
  String get errUnknown => '出了点问题，请重试。';

  @override
  String get familySetupTitle => '建立你的家庭';

  @override
  String get familySetupParentBody => '创建一个家庭并邀请孩子加入，或者用伴侣给你的邀请码加入他们的家庭。';

  @override
  String get familySetupChildBody => '向家长要家庭的邀请码，然后发送加入申请。';

  @override
  String get createFamily => '创建家庭';

  @override
  String get familyName => '家庭名称';

  @override
  String get familyNameHint => '例如：林家';

  @override
  String get joinFamily => '用邀请码加入';

  @override
  String get inviteCode => '邀请码';

  @override
  String get sendRequest => '发送申请';

  @override
  String get requestPendingTitle => '等待批准';

  @override
  String get requestPendingBody => '需要家里的一位家长批准你的申请，批准后会自动进入家庭。';

  @override
  String get cancelRequest => '取消申请';

  @override
  String get requestRejectedTitle => '申请未通过';

  @override
  String get requestRejectedBody => '家长没有通过你的申请。请和他们确认邀请码后再试。';

  @override
  String get inviteTitle => '邀请家人';

  @override
  String get inviteBody => '把这个邀请码发给家人。每个人加入前都需要你批准。';

  @override
  String inviteExpires(String date) {
    return '$date 到期';
  }

  @override
  String get generateCode => '获取邀请码';

  @override
  String get newCode => '换一个';

  @override
  String get share => '分享';

  @override
  String inviteShareText(String code) {
    return '用邀请码 $code 加入我们在 FamilyFlow 上的家庭';
  }

  @override
  String get pendingRequestsTitle => '等待加入';

  @override
  String get approve => '批准';

  @override
  String get reject => '拒绝';

  @override
  String get membersTitle => '成员';

  @override
  String get youSuffix => '（你）';

  @override
  String get removeMember => '移除';

  @override
  String removeMemberTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get removeMemberBody => '对方将无法再查看这个家庭的结果和挑战。对方发出和收到的夸夸也会被删除。';

  @override
  String get leaveFamily => '退出家庭';

  @override
  String get leaveFamilyBody => '你将不再看到这个家庭的结果和挑战。你在这里的结果，以及你发出和收到的夸夸，都会被删除。';

  @override
  String get leaveFamilyLastParentBody => '如果你是最后一位家长，这个家庭会对所有人删除。';

  @override
  String get deleteAccountGoogleNote => '接下来请用你的 Google 账号确认。';

  @override
  String get deleteAccountFamilyNote => '你也会退出家庭。如果你是最后一位家长，这个家庭会对所有人删除。';

  @override
  String get errInvalidInviteCode => '这个邀请码无效，可能已经过期，请向家长要一个新的。';

  @override
  String get assessmentTitleSelf => '家长自评';

  @override
  String assessmentTitleChild(String name) {
    return '你眼中的$name';
  }

  @override
  String get assessmentIntro => '共 24 题，约 5 分钟。按平时的真实情况作答，没有对错之分。';

  @override
  String get assessmentDisclaimer =>
      '本测评是帮助家庭成员自我反思的工具，不是心理诊断。如果你或家人感到持续的痛苦或不安全，请联系学校辅导老师或专业人士。';

  @override
  String assessmentChildPrivacy(String name) {
    return '$name会看到你的总体得分和类型，看不到你每道题的答案。';
  }

  @override
  String get startAssessment => '开始';

  @override
  String get resumeAssessment => '继续上次的进度';

  @override
  String questionProgress(int current, int total) {
    return '第 $current / $total 题';
  }

  @override
  String get previousQuestion => '上一题';

  @override
  String get seeResult => '查看结果';

  @override
  String get resultTitle => '结果';

  @override
  String get resultLeadSelf => '你的方式更接近';

  @override
  String resultLeadChild(String name) {
    return '在你眼中，$name的方式更接近';
  }

  @override
  String get dimWarmth => '温暖回应';

  @override
  String get dimDemandingness => '规则要求';

  @override
  String sinceLastTitle(String date) {
    return '和上次相比（$date）';
  }

  @override
  String sinceLastSame(String dimension) {
    return '$dimension：和上次差不多';
  }

  @override
  String sinceLastDiff(String dimension, String direction, int from, int to) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'higher': '高',
      'other': '低',
    });
    return '$dimension：比上次$_temp0（$from → $to）';
  }

  @override
  String get styleAuthoritative => '民主权威型';

  @override
  String get styleAuthoritarian => '独断专权型';

  @override
  String get stylePermissive => '宽松溺爱型';

  @override
  String get styleNeglectful => '忽视冷漠型';

  @override
  String get styleDescAuthoritative => '温暖回应和规则要求都比较高：既关心孩子的感受，也有清楚、讲道理的规则。';

  @override
  String get styleDescAuthoritarian => '规则要求高，温暖回应较低：重视纪律和服从，较少解释和倾听。';

  @override
  String get styleDescPermissive => '温暖回应高，规则要求较低：关系亲近，但规则和跟进较少。';

  @override
  String get styleDescNeglectful => '温暖回应和规则要求都较低：日常的关心和规则都比较少，常见于忙碌或压力大的家庭。';

  @override
  String get tryThis => '可以试试';

  @override
  String get seeAllAdvice => '查看全部建议';

  @override
  String get done => '完成';

  @override
  String get selfCheckTitle => '家长自评';

  @override
  String get notDoneYet => '还没有做';

  @override
  String lastResult(String style, String date) {
    return '上次：$style · $date';
  }

  @override
  String pulseDue(int days) {
    return '上次测评是 $days 天前，看看有没有变化';
  }

  @override
  String get takeIt => '开始';

  @override
  String get retake => '重新测评';

  @override
  String get rateParentsTitle => '评一评家长';

  @override
  String get notRatedYet => '还没有评';

  @override
  String get rateAction => '去评';

  @override
  String get allStyles => '全部类型';

  @override
  String get allTopics => '全部话题';

  @override
  String get tagBedtime => '作息';

  @override
  String get tagScreens => '屏幕时间';

  @override
  String get tagStudy => '学习';

  @override
  String get tagFriends => '朋友';

  @override
  String get tagChores => '家务';

  @override
  String get tagEmotions => '情绪';

  @override
  String get tagMoney => '零用钱';

  @override
  String get tagRespect => '沟通与尊重';

  @override
  String get weeklyChallenge => '本周挑战';

  @override
  String get adviceEmpty => '没有符合条件的建议。';

  @override
  String get compareNoFamily => '先在首页创建或加入家庭，再来对比看法。';

  @override
  String compareSelfName(String name) {
    return '$name（自评）';
  }

  @override
  String get compareInviteSelf => '完成你的自评，把你自己的看法放到图上。';

  @override
  String get compareInviteChildren => '请孩子为你评分，他们的看法会显示在这里。';

  @override
  String get compareNoChildren => '家庭里还没有孩子。可以在首页邀请。';

  @override
  String compareParentNoSelf(String parent) {
    return '$parent还没有做自评。请提醒他们完成。';
  }

  @override
  String get compareChildNone => '为父母评分后，就能看到你们的看法有何不同。';

  @override
  String compareRateParent(String parent) {
    return '为$parent评分';
  }

  @override
  String gapSame(String child, String parent, String dimension) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': '温暖回应',
      'other': '规则要求',
    });
    return '$child和$parent对$_temp0的看法基本一致。';
  }

  @override
  String gapDiff(
    String child,
    String parent,
    String dimension,
    String size,
    String direction,
  ) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': '温暖回应',
      'other': '规则要求',
    });
    String _temp1 = intl.Intl.selectLogic(size, {'large': '明显', 'other': '略'});
    String _temp2 = intl.Intl.selectLogic(direction, {
      'more': '高',
      'other': '低',
    });
    return '$child感受到的$_temp0比$parent自评的$_temp1$_temp2。';
  }

  @override
  String get chartQuadrantLabel => '四象限图。横轴是温暖回应，纵轴是规则要求，中点为 50。';

  @override
  String chartPoint(String name, int warmth, int demandingness, String style) {
    return '$name：温暖回应 $warmth，规则要求 $demandingness，$style。';
  }

  @override
  String get chartEmpty => '还没有结果。';

  @override
  String get historyTitle => '历史';

  @override
  String historySummary(String dimension, String series) {
    return '$dimension随时间的变化。$series';
  }

  @override
  String get historyNotComparable => '虚线表示题目版本更新。虚线两侧的分数不能直接比较。';

  @override
  String historyVersion(String major) {
    return 'v$major';
  }

  @override
  String get startChallenge => '设为亲子挑战';

  @override
  String get newChallengeTitle => '新的亲子挑战';

  @override
  String get challengeWeekInfo => '从今天起 7 天，每位参与者每天打卡一次。';

  @override
  String get challengeParticipants => '谁参加？';

  @override
  String get challengeNeedParticipant => '至少选一位参与者。';

  @override
  String get startAction => '开始';

  @override
  String get errChallengeActive => '家里本周已经有一个亲子挑战，请先完成它。';

  @override
  String get challengeTitle => '本周亲子挑战';

  @override
  String challengeDay(int day) {
    return '第 $day 天（共 7 天）';
  }

  @override
  String get checkInToday => '今天打卡';

  @override
  String get checkedInToday => '你今天已经打卡了。';

  @override
  String get challengeNone => '还没有亲子挑战。从建议卡片里选一个吧。';

  @override
  String get browseAdvice => '看看建议';

  @override
  String get challengeFinishedTitle => '本周挑战已结束';

  @override
  String challengeRowSummary(String name, int count) {
    return '$name：$count/7 天';
  }

  @override
  String get startNextChallenge => '开始下一个';

  @override
  String get formerMember => '已离开的成员';

  @override
  String get activityTitle => '最近动态';

  @override
  String get activityEmpty => '暂时没有动态。';

  @override
  String activityMemberJoined(String name) {
    return '$name加入了家庭';
  }

  @override
  String activityMemberLeft(String name) {
    return '$name离开了家庭';
  }

  @override
  String activityAssessmentDone(String name) {
    return '$name完成了一次测评';
  }

  @override
  String activityChallengeStarted(String name) {
    return '$name发起了亲子挑战';
  }

  @override
  String get activityChallengeFinished => '一周的亲子挑战结束了';

  @override
  String activityShowAll(int count) {
    return '展开全部（$count）';
  }

  @override
  String get activityShowLess => '收起';

  @override
  String get settingsReminders => '提醒';

  @override
  String get remindersWeekly => '每周回顾';

  @override
  String get remindersWeeklySubtitle => '每周一次，看看家人最近怎么样。';

  @override
  String get remindersDaily => '每日挑战打卡';

  @override
  String get remindersDailySubtitle => '参与亲子挑战的每一天提醒你，打卡后当天不再提醒。';

  @override
  String get remindersEvening => '晚间情绪与对话';

  @override
  String get remindersEveningSubtitle => '每晚温柔提醒你记录情绪天气，或和家人抽一张今晚话题卡。';

  @override
  String get remindersDay => '星期';

  @override
  String get remindersTime => '时间';

  @override
  String get remindersPermissionDenied => '本应用的通知被关闭了。请在系统设置里允许通知，才能收到提醒。';

  @override
  String get reminderWeeklyBody => '花一分钟,和家人聊聊近况吧。';

  @override
  String get reminderDailyBody => '别忘了今天的挑战打卡。';

  @override
  String get reminderEveningBody => '今晚心情天气怎么样？记录一下，或和家人抽一张话题卡吧。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get errAssistantBusy => '助手现在有点忙，请过一会儿再试。';

  @override
  String get errAssistantBlocked =>
      '助手无法回答这个问题，换个说法试试。如果你或家人感到不安全，请立即联系当地紧急服务、学校辅导老师或专业人士。';

  @override
  String get errAssistantRegion => '你所在的国家或地区无法使用助手。';

  @override
  String get assistantTitle => '助手';

  @override
  String get assistantNotice =>
      '你的消息会经由 FamilyFlow 在 Cloudflare 上的中转服务（不保存任何内容）发送给 Google 的 Gemini 服务，可能被用于改进其产品，也可能由人工审阅。请不要输入真实姓名、地址等个人信息。助手是 AI，不是真人，也不是专业人士。';

  @override
  String get assistantHint => '想聊点什么？';

  @override
  String get assistantSend => '发送';

  @override
  String get assistantClear => '清空对话';

  @override
  String get assistantClearConfirm => '要从这部手机上删除这段对话吗？';

  @override
  String get assistantUnderAge => '助手只对 18 岁以上的用户开放。';

  @override
  String get assistantEmulator => '此版本的应用无法使用助手。';

  @override
  String get assistantEntryTitle => '聊一聊';

  @override
  String get assistantEntryBody => '私密的对话，帮你理解对方的想法，找到合适的话。';

  @override
  String get assistantAskAbout => '问问助手';

  @override
  String get assistantThinking => '思考中…';

  @override
  String get assistantQuickSayItBetter => '开口前预演';

  @override
  String get assistantQuickChallenge => '推荐本周挑战';

  @override
  String get assistantQuickPerspective => '换位理解对方';

  @override
  String get assistantQuickChallengePrompt =>
      '结合我们家的情况，帮我推荐一个这周可以一起试的 7 天亲子挑战。';

  @override
  String get assistantQuickPerspectivePrompt => '帮我换位想想，对方现在可能是什么感受、在担心什么？';

  @override
  String get assistantSayItBetterBanner => '开口前预演 · 写下你本来想说的话';

  @override
  String get assistantSayItBetterHint => '例如：你怎么又一直在玩手机！';

  @override
  String get assistantSayItBetterExit => '退出开口前预演';

  @override
  String get assistantCardSayItBetterTitle => '开口前预演';

  @override
  String get assistantCardBefore => '原来的说法';

  @override
  String get assistantCardAfter => '可以这样说';

  @override
  String get assistantCardPerspective => '对方可能会这样感受';

  @override
  String get assistantCardCopy => '复制';

  @override
  String get assistantCardCopied => '已复制';

  @override
  String get assistantCardChallengePill => '7 天亲子挑战';

  @override
  String get assistantCardChallengeSoloHint => '可以先自己试着坚持 7 天，加入家庭后还能一起打卡。';

  @override
  String get assistantCraftingCard => '正在整理建议卡片…';

  @override
  String get retry => '重试';

  @override
  String get delete => '删除';

  @override
  String get talkDeckTitle => '今晚聊一句';

  @override
  String get talkDeckEntryBody => '抽一张温和的破冰卡，各自写下想法，双向同时揭晓。';

  @override
  String talkDeckEntryWaiting(int count) {
    return '已有 $count 人写好 · 写下你的想法一起揭晓';
  }

  @override
  String get talkDeckEntryRevealed => '已双向揭晓 · 点击看看大家的想法';

  @override
  String get talkDeckTryCard => '抽一张破冰卡';

  @override
  String get talkThemeAll => '全部';

  @override
  String get talkThemeWarmth => '温暖倾听';

  @override
  String get talkThemeBoundaries => '边界商量';

  @override
  String get talkThemeAppreciation => '看见欣赏';

  @override
  String get talkThemeDreams => '轻松好奇';

  @override
  String get talkFlipToTips => '翻转看沟通小贴士';

  @override
  String get talkFlipToPrompt => '翻回问题正面';

  @override
  String get talkParentTipLabel => '给家长的倾听小贴士';

  @override
  String get talkChildStarterLabel => '温和开头句式（点击填入）';

  @override
  String get talkAnswerHint => '写一句简短真实的想法……';

  @override
  String get talkSealAnswer => '封存我的想法';

  @override
  String get talkSealedTitle => '你的想法已封存';

  @override
  String get talkSealedWaiting => '再等一位家人写完，就能同时揭晓彼此的回答。';

  @override
  String talkOthersWaiting(int count) {
    return '已有 $count 位家人封存了回答，写下你的想法即可一起揭晓！';
  }

  @override
  String get talkRevealedTitle => '双向揭晓时刻';

  @override
  String get talkDrawAnother => '换一张话题卡';

  @override
  String get talkNoFamily => '加入或创建家庭后，就能和家人一起玩破冰卡。';

  @override
  String get kudosTitle => '夸夸罐';

  @override
  String get kudosEmpty => '还没有夸夸，写下第一句感谢吧';

  @override
  String get kudosGive => '夸一夸';

  @override
  String get kudosRecipient => '想夸谁？';

  @override
  String get kudosHint => '对方哪里做得好？';

  @override
  String get kudosNotice => '家里每个人都能看到';

  @override
  String get kudosFinish => '把这句话写完再发送';

  @override
  String get kudosNoFamily => '加入或创建家庭后，就能互相夸一夸。';

  @override
  String get kudosTooLong => '太长了，请删短一点';

  @override
  String kudosFromTo(String from, String to) {
    return '$from → $to';
  }

  @override
  String kudosFromToLabel(String from, String to) {
    return '$from 夸 $to';
  }

  @override
  String get kudosDeleteTitle => '删除这句夸夸？';

  @override
  String get kudosStarterHelp => '谢谢你帮忙……';

  @override
  String get kudosStarterListen => '谢谢你听我说……';

  @override
  String get kudosStarterRemember => '谢谢你记得……';

  @override
  String get kudosStarterEffort => '你很努力地……';

  @override
  String get kudosStarterLaugh => '你逗我笑了，因为……';

  @override
  String get kudosStarterPatient => '谢谢你耐心地……';

  @override
  String get moodWeatherTitle => '今日情绪天气';

  @override
  String get moodWeatherHomePrompt => '今天心里的天气怎么样？点一下告诉家人。';

  @override
  String moodWeatherCheckedCount(int checked, int total) {
    return '今天 $checked/$total 位家人已打卡';
  }

  @override
  String get moodWeatherOpenAction => '查看详情与 7 天记录';

  @override
  String get moodWeatherAddNoteOrHistory => '写一句补充 · 7 天记录';

  @override
  String get moodCheckInHeading => '记录今天的天气';

  @override
  String get moodUpdateHeading => '更新今天的天气';

  @override
  String get moodWeatherComposerHint => '不用长篇大论，轻轻发个信号，让家人知道怎么陪你最舒服。';

  @override
  String get moodNeedHeading => '今天什么会让你更舒服？（可选）';

  @override
  String get moodNoteLabel => '补充一句（可选）';

  @override
  String get moodNoteHint => '比如：明天有考试有点紧张，或者今天发生了一件开心事';

  @override
  String get moodSaveAction => '打卡分享';

  @override
  String get moodUpdateAction => '更新打卡';

  @override
  String get moodClearToday => '撤销今天打卡';

  @override
  String get moodWeatherSaved => '今天的情绪天气已保存。';

  @override
  String get moodSunny => '晴朗';

  @override
  String get moodPartlyCloudy => '多云';

  @override
  String get moodRainy => '小雨';

  @override
  String get moodStormy => '雷雨';

  @override
  String get moodTired => '疲惫起雾';

  @override
  String get moodNeedSpace => '安静空间';

  @override
  String get moodNeedListen => '倾听陪伴';

  @override
  String get moodNeedHug => '温暖拥抱';

  @override
  String get moodNeedCelebrate => '分享喜悦';

  @override
  String get moodEmpathySectionTitle => '温柔提醒';

  @override
  String moodEmpathyStormy(String name) {
    return '$name今天心里像在下雷雨。放轻语气、多留一点耐心，能帮对方卸下不少压力。';
  }

  @override
  String moodEmpathyRainy(String name) {
    return '$name今天心里有点小雨。一句轻声的关心或小小的体贴，可能会很暖心。';
  }

  @override
  String moodEmpathyTired(String name) {
    return '$name今天电量偏低。减少一点要求，给彼此留出喘口气和休息的空间会很有帮助。';
  }

  @override
  String moodEmpathySpace(String name, String mood) {
    return '$name今天状态是「$mood」，希望有一点安静空间。可以轻轻告诉对方：你随时在，等准备好再聊。';
  }

  @override
  String moodEmpathyListen(String name, String mood) {
    return '$name今天状态是「$mood」，希望有人倾听。先听对方说完，暂缓给建议，会更容易聊下去。';
  }

  @override
  String moodEmpathyHug(String name, String mood) {
    return '$name今天状态是「$mood」，一个温暖的拥抱或小小的安抚，可能正是对方此刻最需要的。';
  }

  @override
  String moodEmpathyDefault(String name, String mood) {
    return '$name今天打卡了「$mood」。找个轻松的片刻连接一下，会让今天更温暖。';
  }

  @override
  String get moodTodayFamilyTitle => '今日家人晴雨表';

  @override
  String get moodNotCheckedInYet => '今天还没打卡';

  @override
  String get moodHistoryTitle => '近 7 天晴雨记录';

  @override
  String moodHistoryRowSummary(String name, int count, String todayMood) {
    return '$name：近 7 天打卡 $count 天，今天$todayMood';
  }

  @override
  String get wrappedCardTitle => '每周家庭回顾';

  @override
  String wrappedCardSubtitleActive(int checkIns, int moods, int talks) {
    return '挑战 $checkIns 次 · 情绪 $moods 次 · 对话 $talks 轮';
  }

  @override
  String get wrappedCardSubtitleFresh => '回顾你们家庭这一周的点滴';

  @override
  String get wrappedCardAction => '查看';

  @override
  String get wrappedScreenTitle => '每周回顾';

  @override
  String wrappedSlideCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get wrappedPrevious => '上一页';

  @override
  String get wrappedNext => '下一页';

  @override
  String get wrappedDone => '完成';

  @override
  String get wrappedShare => '分享回顾';

  @override
  String get wrappedToneThriving => '默契满满的一周！';

  @override
  String get wrappedToneSteady => '稳步前行的这一周';

  @override
  String get wrappedToneFresh => '全新的一周正在开启';

  @override
  String get wrappedCoverSubThriving => '这一周，家人们一次次为彼此用心投入。';

  @override
  String get wrappedCoverSubSteady => '每一次小小的打卡与真诚回应，都在拉近彼此的距离。';

  @override
  String get wrappedCoverSubFresh => '每个家庭都有安静的一周，接下来选一件小事一起开始吧。';

  @override
  String get wrappedMetricCheckIns => '挑战打卡';

  @override
  String get wrappedMetricMoods => '情绪打卡';

  @override
  String get wrappedMetricTalks => '揭晓对话';

  @override
  String get wrappedMetricAssessments => '完成测评';

  @override
  String get wrappedMetricMoments => '家庭动态';

  @override
  String get wrappedConnectionMoodTitle => '本周情绪天气';

  @override
  String wrappedMoodDominant(String mood) {
    return '本周以「$mood」为主';
  }

  @override
  String wrappedMoodSummary(int count, int members) {
    return '共 $count 次情绪打卡 · $members 位家人参与';
  }

  @override
  String get wrappedMoodRoughCareNote => '在疲惫或下雨的日子里依然愿意表达，本身就是彼此信任的证明。';

  @override
  String get wrappedMoodEmptyTitle => '记录每天的心情天气';

  @override
  String get wrappedMoodEmptyBody => '每天在首页轻点一下天气图标，让家人轻松了解你今天的状态。';

  @override
  String get wrappedConnectionTalkTitle => '破冰对话时刻';

  @override
  String wrappedTalkSummaryRevealed(int revealed) {
    return '本周双向揭晓 $revealed 张话题卡';
  }

  @override
  String wrappedTalkReflectionsCount(int count) {
    return '家人们一共封存了 $count 条真诚想法。';
  }

  @override
  String wrappedTalkSealedOnlyTitle(int count) {
    return '已封存 $count 条想法';
  }

  @override
  String get wrappedTalkSealedOnlyBody => '再有一位家人写下想法，就能一起双向揭晓。';

  @override
  String get wrappedTalkPendingCallout => '有家人封存了话题卡，正等你写下想法一起揭晓。';

  @override
  String get wrappedTalkEmptyTitle => '今晚来抽一张破冰卡吧';

  @override
  String get wrappedTalkEmptyBody => '在首页抽一张温和的话题卡，各自封存想法后再双向揭晓。';

  @override
  String get wrappedChallengeSlideTitle => '挑战高光';

  @override
  String wrappedChallengeCompletion(int percent) {
    return '全家完成度 $percent%';
  }

  @override
  String get wrappedChallengeCompletedBadge => '本周已完成';

  @override
  String get wrappedChallengeInProgressBadge => '进行中';

  @override
  String get wrappedChallengeTopBadge => '最坚持';

  @override
  String get wrappedChallengeEmptyTitle => '准备好开启 7 天小挑战了吗？';

  @override
  String get wrappedChallengeEmptyBody => '从建议库挑一个贴合生活的小行动，全家一起坚持 7 天。';

  @override
  String get wrappedUnderstandingTitle => '彼此理解';

  @override
  String get wrappedGapAlignedBadge => '默契一致';

  @override
  String get wrappedGapTalkBadge => '聊聊会更懂彼此';

  @override
  String wrappedTrendUp(String name, String dimension, int delta) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': '温暖回应',
      'other': '规则要求',
    });
    return '相比上次，$name感受到的$_temp0提升了 $delta 分。';
  }

  @override
  String wrappedTrendDown(String name, String dimension, int delta) {
    String _temp0 = intl.Intl.selectLogic(dimension, {
      'warmth': '温暖回应',
      'other': '规则要求',
    });
    return '相比上次，$name感受到的$_temp0变化了 $delta 分。';
  }

  @override
  String wrappedAssessmentsThisWeek(int count) {
    return '最近 7 天共完成 $count 次测评';
  }

  @override
  String get wrappedUnderstandingEmptyTitle => '看见彼此眼中的样子';

  @override
  String get wrappedUnderstandingEmptyBody => '当家长和孩子都完成测评后，你们的默契与差异亮点就会出现在这里。';

  @override
  String get wrappedNextWeekTitle => '开启下一周';

  @override
  String get wrappedNextWeekBody => '温暖而简短的日常对话，比长篇说教更能走近彼此。';

  @override
  String get wrappedCtaCheckIn => '去完成今日打卡';

  @override
  String get wrappedCtaRevealTalk => '去回应今晚的话题卡';

  @override
  String get wrappedCtaCheckInMood => '去记录今日情绪天气';

  @override
  String get wrappedCtaStartChallenge => '去建议库挑一个挑战';

  @override
  String get wrappedCtaTakeAssessment => '去做一次测评';

  @override
  String get wrappedCtaCompare => '去对比页看看';

  @override
  String wrappedShareText(
    String family,
    String range,
    int checkIns,
    int moods,
    int talks,
    int assessments,
  ) {
    return '$family · 每周家庭回顾（$range）\n• 挑战打卡 $checkIns 次\n• 情绪天气 $moods 次\n• 破冰对话揭晓 $talks 轮\n• 本周测评 $assessments 次\n\n用 FamilyFlow，让彼此更靠近。';
  }

  @override
  String get sandboxEntryWelcome => '体验示例家庭';

  @override
  String get sandboxEntrySubtitle => '无需注册，用示例数据抢先体验首页、对比图、建议与每周回顾。';

  @override
  String get sandboxEntryCardTitle => '想先看看真实家庭的样子？';

  @override
  String get sandboxEntryCardBody => '在创建或加入家庭前，先体验示例家庭的对比图、7 天挑战和每周回顾。';

  @override
  String get sandboxEntryButton => '预览示例家庭';

  @override
  String get sandboxBannerBadge => '示例家庭 · 体验模式';

  @override
  String get sandboxBannerHint => '可交互预览，所有操作仅在本地演示，不会保存。';

  @override
  String get sandboxSwitchRole => '当前视角';

  @override
  String sandboxRoleParent(String name) {
    return '$name（家长）';
  }

  @override
  String sandboxRoleChild(String name) {
    return '$name（孩子）';
  }

  @override
  String get sandboxCreateAccount => '创建账号';

  @override
  String get sandboxExitDemo => '退出预览';

  @override
  String get sandboxDemoOnlySnack => '当前为体验模式：创建或加入家庭后即可保存真实进度。';

  @override
  String get sandboxCheckedInSnack => '已在体验模式中打卡！每周回顾数据已实时更新。';
}
