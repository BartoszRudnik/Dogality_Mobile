// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dogiHello => 'Hi, I\'m Dogi.';

  @override
  String get dogiWelcome =>
      'Tell me about your life. I\'ll help you understand which dogs could fit it.';

  @override
  String get dogiGettingToKnowYou => 'Getting to know you';

  @override
  String dogiProfileProgress(int answered, int total) {
    return '$answered of $total questions answered';
  }

  @override
  String get dogiSearching => 'Finding dogs that fit your lifestyle…';

  @override
  String get dogiSearchingDetail =>
      'Comparing your answers with breed characteristics.';

  @override
  String get dogiMatchFound => 'I found a match worth exploring.';

  @override
  String get dogiMatchPositive => 'You have several things in common.';

  @override
  String get dogiMatchCautious =>
      'Some lifestyle differences are worth considering.';

  @override
  String get dogiSeeWhy => 'See why you match';

  @override
  String get dogiExplanation =>
      'Let\'s look at what fits — and what may need a compromise. These are breed tendencies, not a guarantee about an individual dog.';

  @override
  String get dogiCompare =>
      'Choose two breeds. I\'ll help you understand their differences — neither one is a better dog.';

  @override
  String get dogiCompareChooseSecond =>
      'One breed selected. Choose another to explore their differences.';

  @override
  String get dogiCompareReady =>
      'Your pair is ready. Tap Compare to explore their differences.';

  @override
  String get dogiPremium =>
      'Your first training success is free. Premium helps you continue with more goals and seven-day routines.';

  @override
  String get dogiRecovery => 'Let\'s try again. Your answers are still here.';

  @override
  String get dogiQuestionHint =>
      'Each answer helps build a clearer picture. You can change it later.';

  @override
  String get appName => 'Dogality';

  @override
  String get settings => 'Settings';

  @override
  String get account => 'Account';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get dataAndStorage => 'Data & Storage';

  @override
  String get support => 'Support';

  @override
  String get about => 'About';

  @override
  String get clearSearchHistory => 'Clear Search History';

  @override
  String get clearSearchHistorySubtitle =>
      'Remove all saved breeds and quiz results';

  @override
  String get resetQuiz => 'Reset Quiz';

  @override
  String get resetQuizSubtitle => 'Clear current quiz progress';

  @override
  String get quizResetSuccessful => 'Quiz reset successful';

  @override
  String get contactUs => 'Contact us';

  @override
  String get contactUsSubtitle => 'Send feedback or report bugs';

  @override
  String get changelog => 'Changelog';

  @override
  String get changelogSubtitle => 'See what\'s new in Dogality';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get version => 'Version';

  @override
  String get clearAllDataTitle => 'Clear all data?';

  @override
  String get clearAllDataMessage =>
      'This will permanently delete all your saved breeds and quiz results. This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get dataCleared => 'Data cleared';

  @override
  String get noInternetConnection =>
      'No internet connection. You are operating in offline mode.';

  @override
  String get hide => 'Hide';

  @override
  String get connectionRestored => 'Connection restored';

  @override
  String get couldNotLaunchUrl => 'Could not open this link.';

  @override
  String get selectLanguage => 'App language';

  @override
  String get languageSelectionHint =>
      'Choose the language used across Dogality. AI reports are translated only when you open an unlocked report in a new language.';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get french => 'French';

  @override
  String get german => 'German';

  @override
  String get polish => 'Polish';

  @override
  String get onboardingTitle => 'Find the dog that fits your life';

  @override
  String get onboardingDescription =>
      'Answer 13 quick questions about your home, lifestyle, and experience. See your best matches in about 2 minutes.';

  @override
  String get onboardingNoAccountNeeded => 'No account needed';

  @override
  String get onboardingStartQuiz => 'Find my match – 2 min';

  @override
  String get onboardingExploreBreeds => 'Explore breeds';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get quizTitle => 'Your dog match';

  @override
  String get quizProgressHint =>
      'Quick answers now – change or resume anytime.';

  @override
  String get quizLeaveTitle => 'Leave quiz?';

  @override
  String get quizLeaveDescription =>
      'Your answers are saved, so you can continue from this question later.';

  @override
  String get quizKeepGoing => 'Keep going';

  @override
  String get quizLeave => 'Leave';

  @override
  String get quizPreviousQuestion => 'Previous question';

  @override
  String get quizBuildingRecommendation => 'Building your recommendation';

  @override
  String get quizMatchingHome => 'Matching your home and living space…';

  @override
  String get quizCheckingActivity => 'Checking activity and time needs…';

  @override
  String get quizFactoringExperience => 'Factoring in your dog experience…';

  @override
  String get quizHighlightingTradeoffs =>
      'Highlighting the trade-offs to consider…';

  @override
  String get paywallUnlockComparison => 'Unlock your expert comparison';

  @override
  String get paywallUnlockPlan => 'Unlock your full decision plan';

  @override
  String get paywallComparisonOneCredit =>
      'One credit unlocks this pair. No subscription.';

  @override
  String get paywallOneTimeCredits => 'One-time credits. No subscription.';

  @override
  String get paywallComparisonBenefitVerdict =>
      'Clear verdict for each owner lifestyle';

  @override
  String get paywallComparisonBenefitNeeds =>
      'Side-by-side energy, training and home needs';

  @override
  String get paywallComparisonBenefitTradeoffs =>
      'Practical trade-offs before you decide';

  @override
  String get paywallPlanBenefitFit => 'Personalized fit and deal breakers';

  @override
  String get paywallPlanBenefitGuidance => 'Training, health and cost guidance';

  @override
  String get paywallPlanBenefitChecklist => 'Practical first-30-days checklist';

  @override
  String get paywallStarterPack => '🐾 Starter Pack';

  @override
  String get paywallStarterSubtitle => '1 AI Report · the easiest way to start';

  @override
  String get paywallDecisionPack => '🏆 Decision Pack';

  @override
  String get paywallDecisionSubtitle => '5 AI Reports';

  @override
  String get paywallBestValue => 'BEST VALUE';

  @override
  String paywallPerReport(Object price) {
    return '$price per report';
  }

  @override
  String paywallBuyFor(Object price) {
    return 'Buy for $price';
  }

  @override
  String get paywallSelectPack => 'Select a pack';

  @override
  String get paywallCreditsNeverExpire =>
      'Credits never expire. No recurring charges.';

  @override
  String get paywallPurchaseConfirming => 'Your purchase is being confirmed';

  @override
  String get paywallPurchaseSaved =>
      'Your pending purchase was saved. You can safely leave and come back – we will check again when you return.';

  @override
  String get paywallCheckCredit => 'Check credit confirmation';

  @override
  String get paywallOfferingsUnavailable =>
      'We could not load purchase options.';

  @override
  String get paywallConnectionRetry => 'Check your connection and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get paywallReportPreview => 'YOUR FREE REPORT PREVIEW';

  @override
  String get paywallComparisonPreview => 'YOUR FREE COMPARISON PREVIEW';

  @override
  String paywallOwnershipPlan(Object breedName) {
    return '$breedName ownership plan';
  }

  @override
  String paywallMatchWithBreed(int percentage, Object breedName) {
    return '$percentage% match · $breedName';
  }

  @override
  String get paywallWhyItWorks => 'Why this could work for you';

  @override
  String paywallConsider(Object warning) {
    return 'Consider: $warning';
  }

  @override
  String get paywallFullPlanPreview =>
      'Unlock the full plan: your match reasons, key trade-off, adoption questions and first-30-days checklist, plus health and cost planning prompts.';

  @override
  String get paywallComparisonPreviewDescription =>
      'You already have the factual snapshot. Unlock the expert verdict, the lifestyle trade-offs and the better fit for your home.';

  @override
  String get paywallPreparingComparison => 'Preparing your comparison';

  @override
  String get paywallPreparingReport => 'Preparing your report';

  @override
  String get paywallPaymentConfirmed => 'Payment confirmed';

  @override
  String get paywallCompletingPurchase => 'Completing your purchase';

  @override
  String get resultsTitle => 'Your SoulMutts';

  @override
  String get resultsNoMatches => 'No matches available yet.';

  @override
  String get resultsScoreExplanation =>
      'Scores compare your answers with breed traits. They are not probabilities or guarantees.';

  @override
  String get resultsTiedScoreExplanation =>
      'Several breeds share this score; their order uses additional fit signals.';

  @override
  String resultsMatch(int percentage) {
    return '$percentage% Match';
  }

  @override
  String get resultsNextForTopMatch => 'NEXT FOR YOUR #1 MATCH';

  @override
  String get resultsFamilyTitle => 'Deciding with someone else?';

  @override
  String get resultsFamilyDescription =>
      'Invite your household to answer separately. We will find one shared match and show where your preferences differ.';

  @override
  String get resultsStartFamilyQuiz => 'Start a Family Quiz';

  @override
  String get resultsCompareTitle => 'Deciding between your top two?';

  @override
  String resultsCompareDescription(
    Object breedA,
    int percentageA,
    Object breedB,
    int percentageB,
  ) {
    return '$breedA ($percentageA%) vs $breedB ($percentageB%) – see the lifestyle trade-offs side by side.';
  }

  @override
  String get resultsCompareTopMatches => 'Compare your top matches';

  @override
  String get resultsTopResult => 'TOP RESULT FROM YOUR QUIZ';

  @override
  String resultsMatchWithBreed(Object breedName, int percentage) {
    return '$breedName · $percentage% match';
  }

  @override
  String get resultsOwnershipPlan => 'Your ownership plan';

  @override
  String resultsPlanDescription(Object breedName) {
    return 'Built around your #1 match, $breedName. Preview why it may fit, then unlock adoption questions, a first-30-days checklist and practical health and cost planning.';
  }

  @override
  String resultsSeePlan(Object breedName) {
    return 'See $breedName\'s plan';
  }

  @override
  String get familyAddendumTitle => 'Family decision addendum';

  @override
  String get familyAddendumChecking => 'Checking your family plan…';

  @override
  String get familyAddendumCreating => 'Creating your family plan…';

  @override
  String get familyAddendumCheckingCredit => 'Checking your available credit…';

  @override
  String get familyAddendumPaymentConfirmed =>
      'Payment confirmed. Preparing your plan…';

  @override
  String get familyAddendumLoadFailed =>
      'Could not load this family plan. Please try again.';

  @override
  String familyAddendumHeader(Object breedName, int participantCount) {
    return 'A shared companion to your $breedName ownership report, built for $participantCount family members.';
  }

  @override
  String get familyAddendumUnlockTitle => 'Unlock your family addendum';

  @override
  String familyAddendumUnlockDescription(Object breedName) {
    return 'Keep your individual $breedName ownership report. One credit adds the shared verdict, deal-breakers and division of care for this family session.';
  }

  @override
  String get familyAddendumPreparing => 'Preparing your plan…';

  @override
  String get familyAddendumUnlock => 'Unlock family plan';

  @override
  String get pdfTagline => 'Find Your Perfect Match';

  @override
  String get pdfFileSuffix => 'Report';

  @override
  String pdfPage(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String pdfShareSubject(Object title) {
    return '$title – Dogality report';
  }

  @override
  String pdfShareText(Object title) {
    return 'Check out this $title report from Dogality!';
  }

  @override
  String trainingStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get trainingFinishPreview => 'Finish preview';

  @override
  String get trainingCompleteSession => 'Complete session';

  @override
  String get trainingNextStep => 'Got it, next step';

  @override
  String get trainingSessionComplete => 'Session complete!';

  @override
  String trainingGreatWorkWithDog(Object dogName) {
    return 'Great work with $dogName';
  }

  @override
  String trainingDayStreak(int count) {
    return '$count-day streak';
  }

  @override
  String get trainingLevelUp => 'Level up!';

  @override
  String trainingReachedLevel(Object level) {
    return 'You reached $level';
  }

  @override
  String get commonContinue => 'Continue';

  @override
  String get trainingScoreLeash => 'Leash score';

  @override
  String get trainingScoreRecall => 'Recall score';

  @override
  String get trainingScoreFocus => 'Focus score';

  @override
  String get trainingScoreCalm => 'Calm score';

  @override
  String get trainingScoreImpulse => 'Impulse control';

  @override
  String get trainingScoreBehavior => 'Behavior score';

  @override
  String trainingScoreValue(Object label, int score) {
    return '$label  $score / 100';
  }

  @override
  String get familyQuizTitle => 'Family Quiz';

  @override
  String get familyQuizReopeningJoining => 'Reopening joining…';

  @override
  String get familyQuizClosingJoining => 'Closing joining…';

  @override
  String get familyQuizReopenJoining => 'Reopen joining';

  @override
  String get familyQuizCloseJoining => 'Close joining';

  @override
  String get familyQuizRemindFamily => 'Remind family';

  @override
  String get familyQuizInviteCodeCopied => 'Invite code copied.';

  @override
  String get familyQuizCopyInviteCode => 'Copy invite code';

  @override
  String get familyQuizPendingParticipant => '1 participant';

  @override
  String familyQuizPendingParticipants(int count) {
    return '$count participants';
  }

  @override
  String familyQuizGenerateWithoutTitle(Object pendingPeople) {
    return 'Generate without $pendingPeople?';
  }

  @override
  String familyQuizGenerateWithoutDescription(Object pendingPeople) {
    return '$pendingPeople have not finished. They will not be included in this result, and joining will close. You can start a new session to include them later.';
  }

  @override
  String get familyQuizKeepWaiting => 'Keep waiting';

  @override
  String get familyQuizGenerateWithoutThem => 'Generate without them';

  @override
  String familyQuizGenerateNowWithout(Object pendingPeople) {
    return 'Generate now without $pendingPeople';
  }

  @override
  String get familyQuizLeaveSaved => 'Leave — we’ll save your session';

  @override
  String get familyQuizFinding => 'Finding your family\nSoulMutt…';

  @override
  String get familyQuizWaiting => 'Great job!\nWaiting for others…';

  @override
  String get familyQuizEveryoneDone =>
      'Everyone is done. We are combining your answers into one family result now.';

  @override
  String familyQuizProgress(int completed, int total, int remaining) {
    return '$completed of $total people finished · $remaining left';
  }

  @override
  String get familyQuizHostWaitingClosed =>
      'The result will be calculated automatically when the remaining people finish. Joining is closed, but current participants can still answer.';

  @override
  String get familyQuizHostWaitingOpen =>
      'The result will be calculated automatically when the remaining people finish. Closing joining only stops new people from joining.';

  @override
  String get familyQuizParticipantWaiting =>
      'Your answers are saved. The family result will appear automatically after everyone in this session finishes.';

  @override
  String get familyQuizSessionExpired => 'Session is about to expire.';

  @override
  String familyQuizSessionExpiresHours(int hours, int minutes) {
    return 'Session expires in ${hours}h ${minutes}m';
  }

  @override
  String familyQuizSessionExpiresMinutes(int minutes) {
    return 'Session expires in $minutes min';
  }

  @override
  String get familyQuizParticipants => 'Participants';

  @override
  String get familyQuizLeaveTitle => 'Leave quiz?';

  @override
  String get familyQuizLeaveDescription =>
      'Your Family Quiz is still in progress. You can come back later with Resume session, but your current screen will close now.';

  @override
  String get familyQuizStay => 'Stay';

  @override
  String get familyQuizLeave => 'Leave';

  @override
  String get familyQuizPreviousQuestion => 'Previous question';

  @override
  String get familyQuizSavingAnswer => 'Saving your answer…';

  @override
  String get familyQuizSharedHomeDetails => 'SHARED HOME DETAILS';

  @override
  String get familyQuizSharedHomeDetailsDescription =>
      'Answer these once for everyone in your home.';

  @override
  String get familyQuizPersonalPreferences => 'YOUR PERSONAL PREFERENCES';

  @override
  String get familyQuizPersonalPreferencesDescription =>
      'These answers are just yours.';

  @override
  String get familyQuizFindTitle => 'Find Your Family\nSoulMutt';

  @override
  String get familyQuizFindDescription =>
      'Everyone answers the quiz on their own device.\nWe find the breed that fits your whole family.';

  @override
  String get familyQuizSignInRequired => 'Sign in required';

  @override
  String get familyQuizSignInRequiredDescription =>
      'Family Quiz requires an account so your session is saved and you can resume it later.';

  @override
  String get familyQuizSignInCreateAccount => 'Sign in / Create account';

  @override
  String get familyQuizCreateSession => 'Create Family Session';

  @override
  String get familyQuizCreateSessionDescription =>
      'Start the shared session, invite your household, then answer on your own devices.';

  @override
  String get familyQuizYourName => 'Your name';

  @override
  String get familyQuizExampleAnna => 'e.g. Anna';

  @override
  String get familyQuizCreate => 'Create session';

  @override
  String get familyQuizEnterName => 'Enter your name to continue.';

  @override
  String get familyQuizJoinSession => 'Join Family Session';

  @override
  String get familyQuizJoinSessionDescription =>
      'Enter the session code and your name to join.';

  @override
  String get familyQuizJoinPrefilledDescription =>
      'You were invited to this session. Add your name to join it.';

  @override
  String get familyQuizSessionCode => 'Session code';

  @override
  String get familyQuizExampleSessionCode => 'e.g. AB12CD';

  @override
  String get familyQuizExampleChris => 'e.g. Chris';

  @override
  String get familyQuizJoin => 'Join session';

  @override
  String get familyQuizEnterFullSessionCode => 'Enter the full session code.';

  @override
  String get familyQuizJoinWithCode => 'Join with code';

  @override
  String get familyQuizCouldNotSave =>
      'Could not save your session. Check your connection and try again.';

  @override
  String get pdfGenerating => 'Generating PDF…';

  @override
  String get pdfExportReport => 'Export report';

  @override
  String get pdfDownload => 'Download PDF';

  @override
  String get pdfDownloadSubtitle => 'Save to your device';

  @override
  String get pdfShare => 'Share PDF';

  @override
  String get pdfShareSubtitle => 'Via email, messages, etc.';

  @override
  String get pdfDownloadSuccess => 'Report saved to Downloads';

  @override
  String get pdfShareSuccess => 'Report shared!';

  @override
  String get pdfExportFailed => 'Could not export the PDF. Please try again.';

  @override
  String reportPreviewYourMatch(int percentage) {
    return 'YOUR $percentage% MATCH';
  }

  @override
  String reportPreviewCouldFit(Object breedName) {
    return '$breedName could be a great fit';
  }

  @override
  String get reportPreviewSignals =>
      'Your quiz highlighted the following signals. Use them as a starting point before making a commitment.';

  @override
  String get reportPreviewWhyWorks => 'Why this match works';

  @override
  String get reportPreviewWorthConsidering => 'Worth considering';

  @override
  String get reportSampleLabel => 'FREE DECISION SAMPLE';

  @override
  String reportSampleCatalogRating(Object breedName, Object trait, int score) {
    return 'Dogality catalogue — $breedName · $trait: $score/5';
  }

  @override
  String get reportSampleTraitActivity => 'energy';

  @override
  String get reportSampleTraitGrooming => 'grooming needs';

  @override
  String get reportSampleTraitNoise => 'barking level';

  @override
  String get reportSampleTraitGeneral => 'size';

  @override
  String get reportSampleQuestionTitle => 'One question before adoption';

  @override
  String get reportSampleQuestionActivity =>
      'On an ordinary workday, when will you make time for exercise, enrichment and rest?';

  @override
  String get reportSampleQuestionGrooming =>
      'Can you keep up with regular coat care, and have you checked local grooming availability?';

  @override
  String get reportSampleQuestionNoise =>
      'Will your home and neighbours be comfortable if your dog is more vocal than expected?';

  @override
  String get reportSampleQuestionGeneral =>
      'Which daily care tasks will be yours, and who can help when your routine changes?';

  @override
  String get reportSampleFirstWeekTitle => 'A first-week action you can use';

  @override
  String get reportSampleFirstWeekActivity =>
      'Before bringing your dog home, plan realistic activity and quiet-rest windows for a normal weekday.';

  @override
  String get reportSampleFirstWeekGrooming =>
      'Ask a local groomer about availability and start a gentle, reward-based handling routine at home.';

  @override
  String get reportSampleFirstWeekNoise =>
      'Choose a quiet resting spot and reward calm check-ins before introducing busier situations.';

  @override
  String get reportSampleFirstWeekGeneral =>
      'Book an introductory vet visit and prepare a predictable food, sleep and toilet routine.';

  @override
  String get reportSampleCaveat =>
      'This is a starting point from your quiz and our breed catalogue, not a guarantee about an individual dog.';

  @override
  String get reportPreviewUnlockFullPlan => 'Unlock your full plan';

  @override
  String get reportPreviewHealth => 'Health records and questions for a vet';

  @override
  String get reportPreviewTraining => 'Practical training priorities';

  @override
  String get reportPreviewCosts =>
      'Cost-planning questions and a first-30-days checklist';

  @override
  String get reportPreviewCreditExplanation =>
      'Your matches are free. Choose a one-time credit pack only if you unlock this plan — no subscription. You can create an account later to keep it on every device.';

  @override
  String reportPreviewFullPlanTitle(Object breedName) {
    return 'Your full plan for $breedName';
  }

  @override
  String reportPreviewFullPlanDescription(int percentage) {
    return 'Unlock adoption questions, a first-30-days checklist, training priorities and cautious health and cost guidance for your $percentage% match.';
  }

  @override
  String get reportPreviewUnlockOptions => 'See unlock options';

  @override
  String matchExplanation(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'perfectEnergy': 'Perfect energy match',
        'activityMismatch': 'Activity level mismatch',
        'needsDailyExercise': 'Needs a lot of daily exercise',
        'idealSize': 'Ideal size',
        'differentSize': 'Different size than preferred',
        'largeApartment': 'Large breed for apartment living',
        'needsRoom': 'Needs more room than average',
        'firstTimeChallenge': 'Very challenging for first-time owners',
        'beginnerChallenge': 'May be harder for a beginner',
        'beginnerFriendly': 'Beginner friendly',
        'highlyTrainable': 'Highly trainable',
        'harderToTrain': 'Harder to train',
        'trainingStyle': 'Matches your training style',
        'separationRisk': 'Separation anxiety risk',
        'independentNature': 'Independent nature',
        'closeCompanionship': 'Enjoys close companionship',
        'goodWithChildren': 'Good with children',
        'heatSensitive': 'Sensitive to heat',
        'warmWeather': 'Handles warm weather well',
        'coldSensitive': 'Sensitive to cold',
        'coldWeather': 'Handles cold weather well',
        'vocal': 'Can be vocal',
        'quietBreed': 'Quiet breed',
        'highGrooming': 'High grooming needs',
        'lowGrooming': 'Low grooming needs',
        'goodGuardian': 'Good guardian',
        'lessProtective': 'Less protective than expected',
        'guardingInstincts': 'Strong guarding instincts',
        'companionTemperament': 'Companion-oriented temperament',
        'higherFoodCosts': 'Higher food costs',
        'higherGroomingCosts': 'Higher grooming costs',
        'hypoallergenic': 'Hypoallergenic',
        'other': '',
      },
    );
    return '$_temp0';
  }

  @override
  String get navQuiz => 'Quiz';

  @override
  String get navExplore => 'Explore';

  @override
  String get navAdopt => 'Adopt';

  @override
  String get navMyDogs => 'My Dogs';

  @override
  String get navProfile => 'Profile';

  @override
  String get adoptionComingSoon => 'The adoption feature is coming soon!';

  @override
  String get myDogsTitle => 'My Dogs';

  @override
  String get myDogsGuestTitle => 'Your dog’s progress, in one place.';

  @override
  String get myDogsGuestDescription =>
      'Save personalised training, daily routines and milestones for every dog you care about.';

  @override
  String get myDogsSignIn => 'Sign in to add your dog';

  @override
  String get myDogsFirstDogFree => 'Your first dog and starter plan are free.';

  @override
  String get myDogsEmptyTitle => 'Start a routine your dog can enjoy.';

  @override
  String get myDogsEmptyDescription =>
      'Add your dog for a personalised daily plan, progress tracking and small wins worth celebrating.';

  @override
  String get myDogsAdd => 'Add my dog';

  @override
  String get myDogsAddAnother => 'Add another dog';

  @override
  String get addDogBreed => 'Breed';

  @override
  String get addDogSelectBreed => 'Select a breed';

  @override
  String addDogSelectedBreed(Object breedName) {
    return 'Selected breed: $breedName';
  }

  @override
  String get addDogProfilePurpose => 'This profile is for';

  @override
  String get addDogMyDog => 'My dog';

  @override
  String get addDogConsidering => 'Considering';

  @override
  String get addDogName => 'Dog’s name';

  @override
  String get addDogExampleName => 'e.g. Buddy';

  @override
  String get addDogEnterName => 'Enter a name';

  @override
  String get addDogNext => 'Next';

  @override
  String get breedStatsTitle => 'Vital stats';

  @override
  String get breedStatEnergy => 'Energy level';

  @override
  String get breedStatTrainability => 'Trainability';

  @override
  String get breedStatKids => 'Good with kids';

  @override
  String get breedStatSize => 'Size';

  @override
  String get breedStatProtectiveness => 'Protectiveness';

  @override
  String get breedPickerSearch => 'Search breeds…';

  @override
  String get breedPickerMixed => 'Mixed breed / unknown';

  @override
  String get breedPickerMixedDescription =>
      'You can still start a general training plan';

  @override
  String breedPickerNoResults(Object query) {
    return 'No breeds found for $query';
  }

  @override
  String get paywallCreditConfirmationPending =>
      'Purchase completed. Credit confirmation is still pending — you can safely come back later.';

  @override
  String get paywallCreditsAdded => 'Credits added to your account! 🎉';

  @override
  String get paywallRecoveryNotSaved =>
      'Purchase completed, but recovery could not be saved. Keep this screen open while we confirm your credits.';

  @override
  String get paywallCreditCheckUnavailable =>
      'Purchase completed. We could not check your credits yet — you can safely try again shortly.';

  @override
  String get paywallPurchaseFailed =>
      'Purchase could not be completed. Please try again.';

  @override
  String get paywallCouldNotOpenLink => 'Could not open this link.';

  @override
  String get paywallCheckingCreditsStep => 'Checking your credits';

  @override
  String get commonOk => 'OK';

  @override
  String historyQuizDate(Object date) {
    return 'Quiz date $date';
  }

  @override
  String get addDogPhotoSemantics => 'Add or change dog photo';

  @override
  String get addDogAddPhoto => 'Add photo';

  @override
  String get addDogOptional => '(optional)';

  @override
  String get addDogFirstFocus => 'Your first 7-day focus';

  @override
  String get addDogFocusRequired =>
      'Choose the goal you want to work on first.';

  @override
  String get addDogFocusLeash => 'Walking nicely on leash';

  @override
  String get addDogFocusRecall => 'Reliable recall';

  @override
  String get addDogFocusBarking => 'Less barking / calmer home';

  @override
  String get addDogFocusAnxiety => 'Confidence and calm';

  @override
  String get addDogFocusObedience => 'Focus and impulse control';

  @override
  String get addDogFocusDescription =>
      'We will put this plan first and adjust it as you progress.';

  @override
  String get addDogExperience => 'Experience';

  @override
  String get addDogExperienceNew => 'New';

  @override
  String get addDogExperienceSome => 'Some';

  @override
  String get addDogExperienceConfident => 'Confident';

  @override
  String get addDogTimePerDay => 'Time / day';

  @override
  String get addDogEnvironment => 'Your environment';

  @override
  String get addDogEnvironmentApartment => 'Apartment / city';

  @override
  String get addDogEnvironmentHouse => 'House / garden';

  @override
  String get addDogEnvironmentMixed => 'A bit of both';

  @override
  String get addDogAgeNotAdded => 'Age not added';

  @override
  String get addDogHowOld => 'How old is your dog?';

  @override
  String get addDogAddAge => 'Add age';

  @override
  String get addDogSkipForNow => 'Skip for now';

  @override
  String get addDogAgeLater => 'You can add this later from Edit profile.';

  @override
  String get addDogAgeHint => 'Optional — this helps tailor the routine.';

  @override
  String get addDogAgeEstimate => 'Estimate age';

  @override
  String get addDogAgeExact => 'Exact date';

  @override
  String get addDogSelectBirthDate => 'Select date of birth';

  @override
  String get addDogApproximateAge => 'Approximate age';

  @override
  String get addDogAgeRangeHint => 'Select an age range';

  @override
  String get addDogAgePuppy => 'Puppy · under 1 year';

  @override
  String get addDogAgeYoung => 'Young adult · 1–3 years';

  @override
  String get addDogAgeAdult => 'Adult · 4–7 years';

  @override
  String get addDogAgeSenior => 'Senior · 8+ years';

  @override
  String get addDogBack => 'Back';

  @override
  String get addDogSave => 'Save';

  @override
  String get myDogsAddAnotherProfileTitle => 'Add another profile';

  @override
  String get myDogsAdditionalProfileDescription =>
      'Your free dog profile is already in use. You can still explore routines for breeds you are considering.';

  @override
  String get myDogsExploreBreed => 'Explore another breed';

  @override
  String get myDogsFreePlanningProfile =>
      'Free planning profile · no progress tracking';

  @override
  String get myDogsAddPremium => 'Add another dog with Premium';

  @override
  String get myDogsEditProfile => 'Edit profile';

  @override
  String get myDogsRemove => 'Remove';

  @override
  String myDogsRemoveTitle(Object dogName) {
    return 'Remove $dogName?';
  }

  @override
  String get myDogsRemoveDescription =>
      'This will remove the profile. Saved breeds are not affected.';

  @override
  String myDogsRemovedInSeconds(Object dogName) {
    return '$dogName will be removed in 5 seconds.';
  }

  @override
  String get myDogsUndo => 'UNDO';

  @override
  String get authError => 'Authentication error';

  @override
  String get authWelcomeBack => 'Welcome back!';

  @override
  String get authSaveDecisionPlan => 'Save your decision plan';

  @override
  String get authRecoverPurchases => 'Sign in to recover your purchases.';

  @override
  String get authKeepPlanAvailable =>
      'Keep your plan, reports, and purchases available on every device.';

  @override
  String get authEmailAddress => 'Email address';

  @override
  String get authEmailInvalid => 'Enter a valid email address';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordInvalid =>
      'Password must be at least 6 characters long';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authOr => 'OR';

  @override
  String get authAppleSignIn => 'Sign in with Apple';

  @override
  String get authAppleSignUp => 'Sign up with Apple';

  @override
  String get authNoAccount => 'Don’t have an account? ';

  @override
  String get authHasAccount => 'Already have an account? ';

  @override
  String get authRegistrationPrefix => 'By registering, you accept the ';

  @override
  String get authAnd => ' and ';

  @override
  String get authPrivacyPolicySentenceEnd => 'Privacy Policy.';

  @override
  String get profileAccountSecured => 'Account secured';

  @override
  String get profileLogOut => 'Log out';

  @override
  String get profileLogOutTitle => 'Log out?';

  @override
  String get profileLogOutDescription => 'Are you sure you want to log out?';

  @override
  String get profileConfirm => 'Confirm';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteAccountTitle => 'Delete account?';

  @override
  String get profileDeleteAccountPermanent =>
      'This action is permanent and cannot be undone.';

  @override
  String get profileActiveSubscriptionWarning =>
      'An active subscription was found. Cancel it in Apple Subscription Settings before deleting your account to avoid future charges.';

  @override
  String get profileSubscriptionWarning =>
      'Deleting your Dogality account does not cancel Apple subscriptions. If you have one, cancel it in Apple Subscription Settings to avoid future charges.';

  @override
  String profileUnusedCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'credits',
      one: 'credit',
    );
    return 'You have $count unused $_temp0 that will be permanently lost.';
  }

  @override
  String get profileManageSubscription => 'Manage subscription';

  @override
  String get profilePurchases => 'PURCHASES';

  @override
  String get profileDecisionBundleActive => 'Decision Bundle (Active)';

  @override
  String get profileUnlimitedComparisons => 'Unlimited AI comparisons';

  @override
  String get profileAvailableCredits => 'Available report credits';

  @override
  String get profileManageSubscriptionError =>
      'Could not open Apple Subscription Settings.';

  @override
  String get profileDeletingAccount => 'Deleting your account…';

  @override
  String get profileAccountDeleted => 'Your account has been deleted.';

  @override
  String get profileDeleteAccountFailed =>
      'We could not delete your account. Check your connection and try again.';

  @override
  String get familyQuizWaitingRoom => 'Waiting room';

  @override
  String get familyQuizInviteFamily => 'Invite family';

  @override
  String familyQuizParticipantsCount(int count) {
    return 'Participants ($count)';
  }

  @override
  String familyQuizRemoveParticipantTitle(Object name) {
    return 'Remove $name?';
  }

  @override
  String get familyQuizRemoveParticipantDescription =>
      'Their saved answers will be removed from this family session.';

  @override
  String get familyQuizStartAlone => 'Start alone?';

  @override
  String get familyQuizStartAloneDescription =>
      'You are the only participant right now. You can still invite others later unless you close joining.';

  @override
  String get familyQuizInviteFamilyFirst => 'Invite family first';

  @override
  String get familyQuizStartAnyway => 'Start anyway';

  @override
  String get familyQuizSetSharedHomeDetails => 'Set shared home details';

  @override
  String get familyQuizAnswerPreferences => 'Answer my preferences';

  @override
  String get familyQuizHostStartHint =>
      'You will set the shared home details first. Everyone then answers only their own preferences.';

  @override
  String get familyQuizParticipantStartHint =>
      'You can answer your preferences now. The host adds shared home details separately, and your answers stay personal.';

  @override
  String get familyQuizCodeCopied => 'Code copied to clipboard';

  @override
  String get familyQuizCopyCode => 'Copy code';

  @override
  String get familyQuizResultsTitle => 'Family SoulMutts';

  @override
  String get familyQuizYourResultsTitle => 'Your Family SoulMutts';

  @override
  String get familyQuizAnalyzing => 'Analyzing your family answers…';

  @override
  String get familyQuizStartNew => 'Start a new Family Quiz';

  @override
  String get familyPlanNoMatch => 'No family match is available yet.';

  @override
  String get familyPlanBreedUnavailable =>
      'This breed is not available right now.';

  @override
  String get familyPlanTitle => 'Your family decision plan';

  @override
  String familyPlanMatch(int percentage) {
    return 'FAMILY $percentage% MATCH';
  }

  @override
  String familyPlanBreedCouldWork(Object breedName) {
    return '$breedName could work for your household';
  }

  @override
  String familyPlanBuiltFrom(int count) {
    return 'Built from $count family responses. It balances your shared needs and calls out the trade-offs to resolve together.';
  }

  @override
  String get familyPlanWhyWorks => 'Why this works for your family';

  @override
  String get familyPlanDiscuss => 'Discuss before you decide';

  @override
  String get familyPlanUnlockTitle => 'Unlock your family plan';

  @override
  String get familyPlanBenefitDealBreakers =>
      'Shared deal breakers and practical compromises';

  @override
  String get familyPlanBenefitRoutine =>
      'Training and home-routine guidance for your household';

  @override
  String get familyPlanBenefitChecklist =>
      'First-year cost and ownership checklist';

  @override
  String get familyPlanFreeMatches =>
      'Your family matches are free. One report credit unlocks this shared decision plan — no subscription.';

  @override
  String get familyPlanViewOptions => 'View family plan options';

  @override
  String get familyQuizPastTitle => 'Past Family Quiz';

  @override
  String get familyQuizLoadingResults => 'Loading family results…';

  @override
  String get familyQuizLoadResultsFailed =>
      'Could not load these family quiz results.';

  @override
  String get familyQuizTryAgainSoon => 'Please try again in a moment.';

  @override
  String get familyQuizGoBack => 'Go back';

  @override
  String trainingPlanMeta(int minutes, Object difficulty) {
    return '$minutes min · $difficulty';
  }

  @override
  String trainingDayOf(int day, int total, Object title) {
    return 'Day $day of $total · $title';
  }

  @override
  String get trainingPreviewRoutine => 'Preview today’s routine';

  @override
  String get trainingRepeatSession => 'Repeat session';

  @override
  String get trainingStartToday => 'Start today’s training';

  @override
  String get trainingNoPlans =>
      'No training plans are available for this dog yet.';

  @override
  String get trainingPremium => 'Premium';

  @override
  String trainingRoutinePreview(int days) {
    return '$days-day routine preview';
  }

  @override
  String trainingRoutineLength(int days) {
    return '$days-day routine';
  }

  @override
  String trainingSessionsCompleted(int completed, int total) {
    return '$completed/$total sessions completed';
  }

  @override
  String get trainingPlanFinished =>
      'Routine complete — you can repeat a session anytime';

  @override
  String trainingUnlockRoutineDays(int days) {
    return 'Unlock all $days days of this routine and the full training library';
  }

  @override
  String trainingNextGoal(Object title) {
    return 'Next goal: $title';
  }

  @override
  String trainingExploreRoutineDays(int days) {
    return 'Explore this breed’s $days-day routine';
  }

  @override
  String trainingYourPlanDays(int days) {
    return 'Your $days-day plan';
  }

  @override
  String trainingDogPlanDays(Object dogName, int days, Object focus) {
    return '$dogName’s $days-day plan: $focus';
  }

  @override
  String trainingFreePlanCompletedDays(Object dogName, int days) {
    return '$dogName completed a free $days-day routine! 🎉';
  }

  @override
  String trainingUnlockForDog(Object dogName) {
    return 'Next for $dogName';
  }

  @override
  String get familyQuizParticipantWaitingStatus => 'Waiting';

  @override
  String get familyQuizParticipantInProgress => 'In progress';

  @override
  String get familyQuizParticipantDone => 'Done';

  @override
  String familyQuizParticipantYou(Object name) {
    return '$name (you)';
  }

  @override
  String get familyQuizRemoveParticipant => 'Remove participant';

  @override
  String familyQuizTradeOff(Object warning) {
    return 'Trade-off: $warning';
  }

  @override
  String get familyQuizAlternativeDescription =>
      'A strong alternative if this balance feels right for your family.';

  @override
  String get familyQuizViewBreedDetails => 'View breed details';

  @override
  String familyQuizUnavailableBreedDescription(
    Object breedName,
    int percentage,
  ) {
    return '$breedName is a $percentage% family match. Its breed details are unavailable right now, but your family result is saved.';
  }

  @override
  String familyQuizResultsSummary(int participants, int matches) {
    return '$participants family members · $matches strongest matches';
  }

  @override
  String get familyQuizOtherCompromises => 'Other good compromises';

  @override
  String get familyQuizOtherCompromisesDescription =>
      'Each option balances a different part of your family’s preferences.';

  @override
  String get familyQuizConflictsTitle => 'Family preferences that differ';

  @override
  String familyConflictChoices(Object values) {
    return 'Your family chose: $values.';
  }

  @override
  String get familyConflictChoicesUnavailable =>
      'Your family chose different options.';

  @override
  String get familyConflictDiscuss => 'Which option can everyone support?';

  @override
  String get familyConflictDiscussBudget =>
      'What monthly amount can everyone commit to?';

  @override
  String get familyConflictDiscussAllergies =>
      'Is an allergy-safe coat essential for anyone?';

  @override
  String get familyConflictDiscussKids =>
      'How will the dog spend time with the children?';

  @override
  String get familyConflictDiscussTime =>
      'Who can care for the dog on your busiest days?';

  @override
  String get familyReasonTrainingStyle => 'Training style aligns well';

  @override
  String get familyWarningBarkingTolerance => 'Barking tolerance mismatch';

  @override
  String get familyWarningGrooming => 'Grooming needs may feel high';

  @override
  String get familyReasonDogRole => 'Strong fit for preferred dog role';

  @override
  String get familyWarningGroomingBudget =>
      'Grooming upkeep may stretch budget';

  @override
  String get familyQuizNoSharedMatch => 'No shared match yet';

  @override
  String get familyQuizNoSharedMatchDescription =>
      'Your household answers did not produce a reliable shared recommendation. Start a new session when you are ready to review the biggest trade-offs together.';

  @override
  String get familyQuizWhyForEveryone => 'Why this works for everyone';

  @override
  String familyQuizStrongestNoReasons(Object breedName) {
    return '$breedName is the strongest balance of your shared home needs and personal preferences.';
  }

  @override
  String familyQuizStrongestWithReasons(Object reasons, Object breedName) {
    return '$reasons. Together, these make $breedName your strongest shared fit.';
  }

  @override
  String get familyQuizSharedPlan => 'Your shared decision plan';

  @override
  String familyQuizSharedPlanDescription(
    Object breedName,
    int percentage,
    int participants,
  ) {
    return '$breedName is your $percentage% family match. See the trade-offs and first-year plan built for $participants people.';
  }

  @override
  String get familyQuizPreviewPlan => 'Preview family plan';

  @override
  String familyQuizConflictSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preferences',
      one: '1 preference',
    );
    return 'Your family differs on $_temp0';
  }

  @override
  String familyQuizConflictSummaryDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'these differences',
      one: 'this difference',
    );
    return 'Keep $_temp0 in mind while reviewing the match list below. The full list is at the bottom of the page.';
  }

  @override
  String get breedDetailsRemovedSaved => 'Removed from your profile';

  @override
  String get breedDetailsSaved => 'Saved to your profile';

  @override
  String get breedDetailsAddMyDog => 'Add as My Dog';

  @override
  String get breedDetailsRemoveSaved => 'Remove from saved';

  @override
  String get breedDetailsSaveBreed => 'Save breed';

  @override
  String get breedDetailsClose => 'Close';

  @override
  String get breedDetailsActions => 'Actions';

  @override
  String get breedDetailsShareResult => 'Share result';

  @override
  String get breedReportFailed => 'Failed to generate report';

  @override
  String get breedReportAiTitle => 'AI-powered report';

  @override
  String get breedReportAiDescription =>
      'Create a decision plan with adoption questions, training priorities, a first-30-days checklist and health and cost planning prompts. No unverified price or disease estimates.';

  @override
  String get breedReportGenerate => 'Generate report';

  @override
  String get breedReportPremiumFeature => 'Premium feature';

  @override
  String get breedReportReady => 'Report ready';

  @override
  String breedReportReadyDescription(Object breedName) {
    return 'Your plan for $breedName is ready. Review your first-30-days checklist, training priorities and planning questions.';
  }

  @override
  String get breedReportViewFull => 'View full report';

  @override
  String get breedReportUnlocked => 'UNLOCKED';

  @override
  String get breedReportChecking => 'Checking…';

  @override
  String get affiliateOpenFailed => 'Could not open the store link.';

  @override
  String get historyQuizDeleted => 'Quiz result deleted';

  @override
  String get historyUndo => 'Undo';

  @override
  String get exploreTitle => 'Dogopedia';

  @override
  String get exploreCompare => 'Compare';

  @override
  String exploreCancelComparison(int count) {
    return 'Cancel ($count/2)';
  }

  @override
  String get exploreSearchHint => 'Search breeds…';

  @override
  String get exploreClearSearch => 'Clear search';

  @override
  String get exploreFilterBreeds => 'Filter breeds';

  @override
  String get exploreQuickPicks => 'Quick picks';

  @override
  String get exploreEnergyLevel => 'Energy level';

  @override
  String get exploreAny => 'Any';

  @override
  String exploreEnergyUpTo(int value) {
    return 'Up to $value/5';
  }

  @override
  String get exploreSortBy => 'Sort by';

  @override
  String get exploreClearFilters => 'Clear filters';

  @override
  String get exploreShowResults => 'Show results';

  @override
  String get exploreSize => 'Size';

  @override
  String get exploreSizeSmall => 'Small';

  @override
  String get exploreSizeMedium => 'Medium';

  @override
  String get exploreSizeLarge => 'Large';

  @override
  String get exploreQuickApartment => 'Apartment-friendly';

  @override
  String get exploreQuickKids => 'Good with kids';

  @override
  String get exploreQuickQuiet => 'Quieter';

  @override
  String get exploreQuickLowGrooming => 'Low grooming';

  @override
  String get exploreQuickEasyTraining => 'Easy to train';

  @override
  String get exploreQuickWarmWeather => 'Warm weather';

  @override
  String get exploreQuickColdWeather => 'Cold weather';

  @override
  String get exploreSortAlphabetical => 'A–Z';

  @override
  String get exploreSortBeginnerFriendly => 'Beginner-friendly';

  @override
  String exploreFilterSize(Object size) {
    return '$size size';
  }

  @override
  String exploreFilterEnergy(int value) {
    return 'Energy up to $value/5';
  }

  @override
  String exploreFilterSort(Object sort) {
    return 'Sort: $sort';
  }

  @override
  String exploreSearchCriterion(Object query) {
    return 'Search: “$query”';
  }

  @override
  String get exploreSelectTwo => 'Select two breeds to compare.';

  @override
  String exploreSelectedCount(int count) {
    return '$count of 2 breeds selected.';
  }

  @override
  String exploreShowing(Object summary) {
    return 'Showing: $summary';
  }

  @override
  String get exploreSavedBreed => 'Saved breed';

  @override
  String get exploreTraitLowEnergy => 'Low energy';

  @override
  String get exploreTraitModerateEnergy => 'Moderate energy';

  @override
  String get exploreTraitHighEnergy => 'High energy';

  @override
  String get exploreTraitFamilyFriendly => 'Family-friendly';

  @override
  String get exploreTraitIndependent => 'Independent';

  @override
  String get exploreReportUnlocked => 'Report unlocked';

  @override
  String get exploreQuizMatches => 'Your quiz matches';

  @override
  String get exploreFromLatestQuiz => 'From your latest quiz';

  @override
  String get exploreRecentlyViewed => 'Recently viewed';

  @override
  String get exploreViewDetails => 'View details';

  @override
  String get exploreSavedBreeds => 'Saved breeds';

  @override
  String get exploreSaved => 'Saved';

  @override
  String get exploreNoResults => 'No breeds match these filters';

  @override
  String get exploreNoResultsDescription =>
      'Try a different search or broaden your filters.';

  @override
  String get exploreClearSearchAndFilters => 'Clear search and filters';

  @override
  String get exploreLoadFailed => 'We couldn’t load breeds';

  @override
  String get exploreLoadFailedDescription =>
      'Check your connection and try again.';

  @override
  String get exploreCompareNow => 'Compare now';

  @override
  String get comparisonAiReportTitle => 'Your AI decision report';

  @override
  String comparisonAiReportDescription(Object breedA, Object breedB) {
    return 'See the practical trade-offs between $breedA and $breedB, plus which lifestyle each breed suits best.';
  }

  @override
  String get comparisonOneCredit =>
      'One credit unlocks this comparison. No subscription.';

  @override
  String get comparisonUnlock => 'Unlock AI comparison';

  @override
  String get comparisonUnlocked => 'Comparison unlocked';

  @override
  String get comparisonUnlockedDescription =>
      'Your expert side-by-side verdict is ready whenever you need it.';

  @override
  String get comparisonViewFull => 'View full comparison';

  @override
  String get comparisonTitle => 'Comparison';

  @override
  String get comparisonChangeBreeds => 'Change breeds';

  @override
  String get comparisonEnergy => 'Energy level';

  @override
  String get comparisonSize => 'Size';

  @override
  String get comparisonTrainability => 'Trainability';

  @override
  String get comparisonKids => 'Good with kids';

  @override
  String get comparisonBarking => 'Barking';

  @override
  String get comparisonGrooming => 'Grooming';

  @override
  String get comparisonWhatDiffersMost => 'What differs most';

  @override
  String get comparisonAlignedDescription =>
      'Their key lifestyle scores are closely aligned. Use the AI verdict to explore the practical differences.';

  @override
  String get adoptionNoDogs => 'No dogs found';

  @override
  String get adoptionNoDogsDescription =>
      'We didn’t find any dogs matching your criteria.\nTry changing the filters.';

  @override
  String get adoptionClearFilters => 'Clear filters';

  @override
  String adoptionFilterBreed(Object value) {
    return 'Breed: $value';
  }

  @override
  String adoptionFilterCity(Object value) {
    return 'City: $value';
  }

  @override
  String adoptionFilterRegion(Object value) {
    return 'Region: $value';
  }

  @override
  String adoptionFilterSize(Object value) {
    return 'Size: $value';
  }

  @override
  String adoptionFilterMaxAge(int years) {
    return 'Max age: $years years';
  }

  @override
  String get comparisonSimilar => 'Similar';

  @override
  String get comparisonMoreEnergetic => 'More energetic';

  @override
  String get comparisonCalmer => 'Calmer';

  @override
  String get comparisonLarger => 'Larger';

  @override
  String get comparisonMoreCompact => 'More compact';

  @override
  String get comparisonEasierToTrain => 'Easier to train';

  @override
  String get comparisonMoreIndependent => 'More independent';

  @override
  String get comparisonMoreChildFriendly => 'More child-friendly';

  @override
  String get comparisonLessChildFocused => 'Less child-focused';

  @override
  String get comparisonMoreVocal => 'More vocal';

  @override
  String get comparisonQuieter => 'Quieter';

  @override
  String get comparisonMoreGrooming => 'More grooming';

  @override
  String get comparisonLowerMaintenance => 'Lower maintenance';

  @override
  String get adoptionTitle => 'Adopt a dog';

  @override
  String get adoptionFilterDogs => 'Filter dogs';

  @override
  String get adoptionLocation => 'Location';

  @override
  String get adoptionCity => 'City';

  @override
  String get adoptionRegion => 'Region';

  @override
  String get adoptionSize => 'Size';

  @override
  String get adoptionMaxAgeYears => 'Maximum age (years)';

  @override
  String get adoptionAny => 'Any';

  @override
  String get adoptionClearAgeLimit => 'Clear age limit';

  @override
  String get adoptionTemperament => 'Temperament';

  @override
  String get adoptionReset => 'Reset';

  @override
  String get adoptionApplyFilters => 'Apply filters';

  @override
  String get adoptionSizeSmall => 'Small';

  @override
  String get adoptionSizeMedium => 'Medium';

  @override
  String get adoptionSizeLarge => 'Large';

  @override
  String get adoptionSizeGiant => 'Giant';

  @override
  String get adoptionSexMale => 'Male';

  @override
  String get adoptionSexFemale => 'Female';

  @override
  String get adoptionSexUnknown => 'Unknown';

  @override
  String get adoptionStatusAvailable => 'Available';

  @override
  String get adoptionStatusReserved => 'Reserved';

  @override
  String get adoptionStatusAdopted => 'Adopted';

  @override
  String get adoptionStatusHidden => 'Hidden';

  @override
  String get adoptionTemperamentFriendly => 'Friendly';

  @override
  String get adoptionTemperamentCalm => 'Calm';

  @override
  String get adoptionTemperamentPlayful => 'Playful';

  @override
  String get adoptionTemperamentIndependent => 'Independent';

  @override
  String get adoptionTemperamentProtective => 'Protective';

  @override
  String get adoptionTemperamentEnergetic => 'Energetic';

  @override
  String get adoptionShelter => 'Shelter';

  @override
  String get adoptionAge => 'Age';

  @override
  String adoptionAgeValue(int years, int months) {
    return '$years years, $months months';
  }

  @override
  String get adoptionGender => 'Gender';

  @override
  String get adoptionBreed => 'Breed';

  @override
  String get adoptionDescription => 'Description';

  @override
  String get adoptionHealth => 'Health';

  @override
  String get adoptionContactShelter => 'Contact the shelter';

  @override
  String get premiumUnlocked => 'My Dogs Premium unlocked! 🎉';

  @override
  String get premiumPurchasePending =>
      'Purchase confirmed. Premium access is syncing. Try Restore purchases if it does not appear soon.';

  @override
  String get premiumTitle => 'Unlock My Dogs Premium';

  @override
  String premiumTitleWithDog(Object dogName) {
    return 'Unlock $dogName’s next step';
  }

  @override
  String get premiumDescription =>
      'Build your dog’s routine with full access to plans, profiles, and progress.';

  @override
  String premiumDescriptionWithDog(Object dogName, Object planTitle) {
    return 'Keep $dogName moving with “$planTitle” and every plan that follows.';
  }

  @override
  String get premiumBenefitProfiles => 'Unlimited dog profiles';

  @override
  String get premiumBenefitPlans => 'All training plans unlocked';

  @override
  String get premiumBenefitProgress => 'Full progress and insights';

  @override
  String get premiumOfferingsUnavailable =>
      'We could not load subscription options. Please check your connection and try again.';

  @override
  String get premiumMonthly => '📅 Monthly';

  @override
  String get premiumMonthlySubtitle => 'Flexible monthly access';

  @override
  String get premiumYearly => '🏆 Yearly';

  @override
  String get premiumYearlySubtitle => 'Best value for long-term progress';

  @override
  String get premiumSelectPlan => 'Select a plan';

  @override
  String get premiumRestorePurchases => 'Restore purchases';

  @override
  String get premiumLoadingPlans => 'Loading plans…';

  @override
  String get premiumRenewalDisclosure =>
      'Auto-renewable. Cancel anytime in App Store settings.';

  @override
  String get premiumAnd => ' and ';

  @override
  String get premiumMonthlySubscription => 'monthly subscription';

  @override
  String get premiumYearlySubscription => 'yearly subscription';

  @override
  String premiumContinueWithSubscription(Object cadence, Object price) {
    return 'Continue with $cadence · $price';
  }

  @override
  String get historyBreedReports => 'Breed reports';

  @override
  String get historyComparisonReports => 'Comparison reports';

  @override
  String get historyReportsLoadFailed => 'Failed to load reports';

  @override
  String get historyNoReports => 'No reports unlocked yet';

  @override
  String get historyRefresh => 'Refresh';

  @override
  String historySavedOn(Object date) {
    return 'Saved on $date';
  }

  @override
  String historyMatch(int percentage) {
    return '$percentage% match';
  }

  @override
  String get historyShareResult => 'Share result';

  @override
  String get historyViewAiReport => 'View AI report';

  @override
  String historyUnlocked(Object date) {
    return 'Unlocked: $date';
  }

  @override
  String get historyNoFavorites => 'No favorites yet';

  @override
  String get historyNoFavoritesDescription =>
      'Take the quiz to find your soulmutt!';

  @override
  String get historyExploreBreeds => 'Explore breeds';

  @override
  String historyBreedRemoved(Object breedName) {
    return '$breedName removed';
  }

  @override
  String familyQuizSessionCodeValue(Object code) {
    return 'Code $code';
  }

  @override
  String familyQuizActiveSessionSummary(int count, Object role) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0 · $role';
  }

  @override
  String familyQuizExpiresAt(Object date) {
    return 'Expires $date';
  }

  @override
  String get familyQuizContinue => 'Continue your Family Quiz';

  @override
  String familyQuizPastSessionSummary(int count, Object date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0 · Finished $date';
  }

  @override
  String get familyQuizViewResults => 'View results';

  @override
  String get quizHistoryEmptyTitle => 'You have no quiz history yet';

  @override
  String get quizHistoryEmptyDescription =>
      'Take some quizzes to see your history here!';

  @override
  String get quizHistoryStartQuiz => 'Start Quiz';

  @override
  String get quizHistoryResultsTitle => 'Quiz Results';

  @override
  String get addDogTakePhoto => 'Take a photo';

  @override
  String get addDogChoosePhoto => 'Choose from library';

  @override
  String addDogMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String trainingFreePlanCompleted(Object dogName) {
    return '$dogName completed the free 7-day plan! 🎉';
  }

  @override
  String trainingKeepMomentum(Object planTitle) {
    return 'Keep the momentum with $planTitle.';
  }

  @override
  String get trainingUnlockNextPlan => 'Unlock the next plan';

  @override
  String get trainingRoutinesToPreview => 'Routines to preview';

  @override
  String get trainingMorePlans => 'More plans';

  @override
  String get trainingMorePlansToExplore => 'More plans to explore';

  @override
  String get changelogTitle => 'What’s New';

  @override
  String get changelogLoadFailed => 'Could not load changelog.';

  @override
  String get trainingPlanningProfile => 'Planning profile';

  @override
  String get trainingPlanningProfileDescription =>
      'Explore the routine this breed may need before you bring them home.';

  @override
  String trainingBreedAge(Object breedName, int age) {
    return '$breedName · $age years old';
  }

  @override
  String get trainingStreak => 'Streak';

  @override
  String get trainingSessions => 'Sessions';

  @override
  String get trainingProgress => 'Progress';

  @override
  String get trainingAgeUnknown => 'Age unknown';

  @override
  String get breedDetailsDefaultDescription =>
      'A wonderful companion waiting for the right owner.';

  @override
  String historyCompatibility(Object percentage) {
    return '$percentage% COMPATIBILITY';
  }

  @override
  String get historyQuizHistory => 'Quiz history';

  @override
  String get historyBreeds => 'Breeds';

  @override
  String get historyReports => 'Reports';

  @override
  String get familyQuizActiveSessions => 'Your active sessions';

  @override
  String get familyQuizActiveSessionsLoadFailed =>
      'Could not load active sessions.';

  @override
  String get familyQuizActiveSessionsEmpty =>
      'Your active family sessions will appear here once you create or join one while signed in.';

  @override
  String get familyQuizPastSessions => 'Past family quizzes';

  @override
  String get familyQuizPastSessionsLoadFailed =>
      'Could not load past family quizzes.';

  @override
  String get familyQuizPastSessionsEmpty =>
      'Your completed family quizzes will appear here once your first session is finished.';

  @override
  String get familyQuizStatusLobby => 'Lobby';

  @override
  String get familyQuizStatusAnalyzing => 'Analyzing';

  @override
  String get familyQuizStatusExpired => 'Expired';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateDescription =>
      'To continue using Dogality, please update to the latest version. This update includes critical fixes and improvements.';

  @override
  String get forceUpdateNow => 'UPDATE NOW';

  @override
  String get myDogsExploreRoutine =>
      'Explore the training routine this breed needs';

  @override
  String get myDogsSetFirstFocus => 'Choose your first training focus';

  @override
  String myDogsTodayFocus(Object focus) {
    return 'Today: $focus · continue';
  }

  @override
  String myDogsConsideringBreed(Object breedName) {
    return 'Considering · $breedName';
  }

  @override
  String get myDogsTrainingPlan => 'Your training plan';

  @override
  String trainingExploreFocus(Object focus) {
    return 'Explore: $focus';
  }

  @override
  String trainingDogSevenDayPlan(Object dogName, Object focus) {
    return '$dogName’s 7-day plan: $focus';
  }

  @override
  String get trainingBadges => 'Badges';

  @override
  String get trainingBadgeFirstStep => 'First step';

  @override
  String get trainingBadgeFirstStepDescription => 'Completed first session';

  @override
  String get trainingBadgeOnFire => 'On fire';

  @override
  String get trainingBadgeOnFireDescription => '3-day streak';

  @override
  String get trainingBadgeGettingGood => 'Getting good';

  @override
  String get trainingBadgeGettingGoodDescription => '10 sessions done';

  @override
  String get trainingBadgePerfectWeek => 'Perfect week';

  @override
  String get trainingBadgePerfectWeekDescription => '7-day streak';

  @override
  String get trainingBadgeFocusedPup => 'Focused pup';

  @override
  String get trainingBadgeFocusedPupDescription => 'Score reached 50+';

  @override
  String get historyQuizResultUnavailable =>
      'This quiz result is no longer available.';

  @override
  String historyNextForTopMatch(Object breedName) {
    return 'NEXT FOR YOUR #1 MATCH · $breedName';
  }

  @override
  String get historyPlanReady => 'Your decision plan is ready';

  @override
  String historyPlanForBreed(Object breedName) {
    return 'Your decision plan for $breedName';
  }

  @override
  String get historyPlanRefresh => 'Refresh your decision plan';

  @override
  String historyPlanReadyDescription(Object breedName) {
    return 'Your saved plan for $breedName is ready whenever you need it.';
  }

  @override
  String historyPlanPreviewDescription(Object breedName) {
    return 'Review why $breedName may fit your quiz, then unlock adoption questions, a first-30-days checklist and health and cost planning prompts.';
  }

  @override
  String get historyPlanOlderDescription =>
      'This older result does not include the answers needed for a tailored plan. Take a fresh quiz to update your recommendation.';

  @override
  String get historyCheckingPlan => 'Checking your plan…';

  @override
  String get historyViewUnlockedPlan => 'View your unlocked plan';

  @override
  String historyPreviewBreedPlan(Object breedName) {
    return 'Preview $breedName’s plan';
  }

  @override
  String get historyRetakeQuiz => 'Retake your quiz';

  @override
  String get historyCompareTopTwoTitle => 'Deciding between your top two?';

  @override
  String historyCompareTopTwoDescription(
    Object firstBreed,
    int firstPercentage,
    Object secondBreed,
    int secondPercentage,
  ) {
    return '$firstBreed ($firstPercentage%) and $secondBreed ($secondPercentage%) are close matches. See the lifestyle trade-offs side by side.';
  }

  @override
  String get historyCompareTopTwoAction => 'Compare your top matches';

  @override
  String get historyFamilyQuizTitle => 'Deciding with someone else?';

  @override
  String get historyFamilyQuizDescription =>
      'Invite your household to answer separately and find one shared match together.';

  @override
  String get historyFamilyQuizAction => 'Start a Family Quiz';

  @override
  String get paywallTermsConnector => ' and ';

  @override
  String paywallDecisionSavings(Object amount, int percentage) {
    return 'Save $amount ($percentage%) vs 5 Starter Packs';
  }

  @override
  String get affiliateLargeFoodTitle => 'Best Food for Large Breeds';

  @override
  String get affiliateSmallFoodTitle => 'Nutrition for Small Dogs';

  @override
  String get affiliateLargeFoodDescription =>
      'Vet-recommended formula with joint support.';

  @override
  String get affiliateSmallFoodDescription =>
      'Vet-recommended formula for an active metabolism.';

  @override
  String get affiliateCheckPrice => 'Check price on Amazon';

  @override
  String get affiliateActiveToysTitle => 'Durable Toys for Active Dogs';

  @override
  String get affiliateCozyBedsTitle => 'Cozy Beds for Napping';

  @override
  String get affiliateActiveToysDescription => 'Use that extra energy well.';

  @override
  String get affiliateCozyBedsDescription => 'A comfortable spot to rest.';

  @override
  String get affiliateViewBestSellers => 'View best sellers';

  @override
  String get breedDetailsPersonalityNeeds => 'Personality & needs';

  @override
  String get breedDetailsEssentialStarterPack => 'Essential starter pack';

  @override
  String breedDetailsStarterPackDescription(Object breedName) {
    return 'Recommended items for $breedName’s specific needs.';
  }

  @override
  String get addDogTitle => 'Add your dog';

  @override
  String addDogEdit(Object dogName) {
    return 'Edit $dogName';
  }

  @override
  String addDogStepProgress(int current) {
    return 'Step $current of 2';
  }

  @override
  String get myDogsErrorTitle => 'Something went wrong';

  @override
  String get authGuestAccount => 'Guest account';

  @override
  String get authGuestAccountDescription =>
      'Link your account to save purchases and favourite breeds.';

  @override
  String get homeHero => 'Don’t just adopt.\nFind your\nSoulMutt.';

  @override
  String get homeDescription =>
      'The AI-powered personality test that matches a dog to your lifestyle, habits, and home.';

  @override
  String get homeFindMatch => 'Find my match — 2 min';

  @override
  String get homeFamilyQuiz => 'Taking the quiz together? Try Family Quiz';

  @override
  String get reportLoadingConnecting => 'Connecting to AI intelligence…';

  @override
  String get reportLoadingHealth => 'Reviewing breed health information…';

  @override
  String get reportLoadingTraining => 'Preparing training guidance…';

  @override
  String get reportLoadingCosts => 'Preparing cost-planning questions…';

  @override
  String get reportLoadingInsights => 'Creating personalised insights…';

  @override
  String get reportLoadingFinalizing => 'Finalising your decision plan…';

  @override
  String trainingConsideringBreed(Object breedName) {
    return 'Considering $breedName';
  }

  @override
  String trainingAboutDog(Object dogName) {
    return 'About $dogName';
  }

  @override
  String get trainingExploreSevenDayRoutine =>
      'Explore this breed’s 7-day routine';

  @override
  String get trainingYourSevenDayPlan => 'Your 7-day plan';

  @override
  String get familyQuizSoloHostTitle => 'You are the only participant so far.';

  @override
  String familyQuizSoloHostDescription(Object sessionCode) {
    return 'Invite your family before starting if you want them included in the shared result. Session code: $sessionCode';
  }

  @override
  String get addDogBirthDate => 'Dog’s birth date';

  @override
  String get addDogSaveFailed =>
      'We could not save this profile. Please try again.';

  @override
  String addDogSelectedBirthDate(Object date) {
    return 'Selected date of birth: $date';
  }

  @override
  String get shareItsAMatch => 'IT’S A MATCH!';

  @override
  String get shareFoundSoulMutt => 'I found my\nSoulMutt.';

  @override
  String shareCompatibility(int percentage) {
    return '$percentage% compatibility';
  }

  @override
  String get shareDogalityApp => 'Dogality app';

  @override
  String get mailCouldNotOpen => 'Could not open your email app.';

  @override
  String trainingLevel(int level) {
    return 'Level $level';
  }

  @override
  String get trainingLevelPup => 'Pup';

  @override
  String get trainingLevelLearner => 'Learner';

  @override
  String get trainingLevelGoodDog => 'Good dog';

  @override
  String get trainingLevelPro => 'Pro';

  @override
  String get trainingLevelExpert => 'Expert';

  @override
  String get trainingLevelChampion => 'Champion';

  @override
  String get familyAddendumUnlockFailed =>
      'Could not unlock the family plan. Please try again.';

  @override
  String get authUserNotFound => 'No account was found for these details.';

  @override
  String get authWrongPassword => 'Your password is incorrect.';

  @override
  String get authEmailInUse => 'An account already uses this email address.';

  @override
  String get authInvalidEmail => 'Enter a valid email address.';

  @override
  String get authSignInCancelled => 'Sign in was cancelled.';

  @override
  String get imageUnavailable => 'Image unavailable';

  @override
  String get shareBreedImageFailed =>
      'Could not prepare the breed poster to share. Please try again.';

  @override
  String get sharePosterBreedSpotlight => 'Breed spotlight';

  @override
  String get sharePosterFindYourMatch => 'Find your SoulMutt';

  @override
  String sharePosterBreedText(Object breedName, Object link) {
    return 'Meet the $breedName on Dogality. Which dog fits your life? $link 🐾 #Dogality';
  }

  @override
  String myDogsMixedBreedProfileDescription(Object dogName) {
    return 'A general training profile for $dogName.';
  }

  @override
  String get familyQuizParticipantRemoved =>
      'The host removed you from this family session.';

  @override
  String get familyQuizSessionNotFound =>
      'This family session was not found. Check the code and try again.';

  @override
  String get familyQuizJoiningClosed =>
      'This family session has already started and can no longer be joined.';

  @override
  String get familyQuizAlreadyJoined =>
      'You are already part of this family session.';

  @override
  String get familyQuizAccessDenied =>
      'You do not have access to this family session.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'We could not connect. Check your connection and try again.';

  @override
  String get errorContentPreparing =>
      'This content is being prepared. Please try again shortly.';

  @override
  String get errorSignInRequired => 'Please sign in to continue.';

  @override
  String get errorContentGeneration =>
      'We could not prepare this content. Please try again.';

  @override
  String shareFamilyQuizInvite(Object sessionCode, Object inviteLink) {
    return 'Join our Dogality Family Quiz to find our best family dog match. Use code $sessionCode or open: $inviteLink';
  }

  @override
  String shareBreedResultText(Object link) {
    return 'I found my perfect dog match on Dogality! Discover yours: $link 🐶 #SoulMutt #Dogality';
  }

  @override
  String adoptionContactSubject(Object dogName) {
    return 'Dogality: $dogName';
  }

  @override
  String get mailFeedbackSubject => 'Feedback — Dogality app';

  @override
  String get trainingSavingProgress => 'Saving your progress…';

  @override
  String get trainingSaveFailed =>
      'We couldn’t save your progress. Please try again.';

  @override
  String get myDogsDeleteFailed =>
      'We couldn’t delete this profile. Please try again.';
}
