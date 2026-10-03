import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pl'),
  ];

  /// No description provided for @dogiHello.
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m Dogi.'**
  String get dogiHello;

  /// No description provided for @dogiWelcome.
  ///
  /// In en, this message translates to:
  /// **'Tell me about your life. I\'ll help you understand which dogs could fit it.'**
  String get dogiWelcome;

  /// No description provided for @dogiGettingToKnowYou.
  ///
  /// In en, this message translates to:
  /// **'Getting to know you'**
  String get dogiGettingToKnowYou;

  /// No description provided for @dogiProfileProgress.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} questions answered'**
  String dogiProfileProgress(int answered, int total);

  /// No description provided for @dogiSearching.
  ///
  /// In en, this message translates to:
  /// **'Finding dogs that fit your lifestyle…'**
  String get dogiSearching;

  /// No description provided for @dogiSearchingDetail.
  ///
  /// In en, this message translates to:
  /// **'Comparing your answers with breed characteristics.'**
  String get dogiSearchingDetail;

  /// No description provided for @dogiMatchFound.
  ///
  /// In en, this message translates to:
  /// **'I found a match worth exploring.'**
  String get dogiMatchFound;

  /// No description provided for @dogiMatchPositive.
  ///
  /// In en, this message translates to:
  /// **'You have several things in common.'**
  String get dogiMatchPositive;

  /// No description provided for @dogiMatchCautious.
  ///
  /// In en, this message translates to:
  /// **'Some lifestyle differences are worth considering.'**
  String get dogiMatchCautious;

  /// No description provided for @dogiSeeWhy.
  ///
  /// In en, this message translates to:
  /// **'See why you match'**
  String get dogiSeeWhy;

  /// No description provided for @dogiExplanation.
  ///
  /// In en, this message translates to:
  /// **'Let\'s look at what fits — and what may need a compromise. These are breed tendencies, not a guarantee about an individual dog.'**
  String get dogiExplanation;

  /// No description provided for @dogiCompare.
  ///
  /// In en, this message translates to:
  /// **'Choose two breeds. I\'ll help you understand their differences — neither one is a better dog.'**
  String get dogiCompare;

  /// No description provided for @dogiCompareChooseSecond.
  ///
  /// In en, this message translates to:
  /// **'One breed selected. Choose another to explore their differences.'**
  String get dogiCompareChooseSecond;

  /// No description provided for @dogiCompareReady.
  ///
  /// In en, this message translates to:
  /// **'Your pair is ready. Tap Compare to explore their differences.'**
  String get dogiCompareReady;

  /// No description provided for @dogiPremium.
  ///
  /// In en, this message translates to:
  /// **'Your first training success is free. Premium helps you continue with more goals and seven-day routines.'**
  String get dogiPremium;

  /// No description provided for @dogiRecovery.
  ///
  /// In en, this message translates to:
  /// **'Let\'s try again. Your answers are still here.'**
  String get dogiRecovery;

  /// No description provided for @dogiQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Each answer helps build a clearer picture. You can change it later.'**
  String get dogiQuestionHint;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Dogality'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @dataAndStorage.
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get dataAndStorage;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @clearSearchHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear Search History'**
  String get clearSearchHistory;

  /// No description provided for @clearSearchHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Remove all saved breeds and quiz results'**
  String get clearSearchHistorySubtitle;

  /// No description provided for @resetQuiz.
  ///
  /// In en, this message translates to:
  /// **'Reset Quiz'**
  String get resetQuiz;

  /// No description provided for @resetQuizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear current quiz progress'**
  String get resetQuizSubtitle;

  /// No description provided for @quizResetSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Quiz reset successful'**
  String get quizResetSuccessful;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// No description provided for @contactUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback or report bugs'**
  String get contactUsSubtitle;

  /// No description provided for @changelog.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get changelog;

  /// No description provided for @changelogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See what\'s new in Dogality'**
  String get changelogSubtitle;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @clearAllDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all data?'**
  String get clearAllDataTitle;

  /// No description provided for @clearAllDataMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all your saved breeds and quiz results. This action cannot be undone.'**
  String get clearAllDataMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dataCleared.
  ///
  /// In en, this message translates to:
  /// **'Data cleared'**
  String get dataCleared;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. You are operating in offline mode.'**
  String get noInternetConnection;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @connectionRestored.
  ///
  /// In en, this message translates to:
  /// **'Connection restored'**
  String get connectionRestored;

  /// No description provided for @couldNotLaunchUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link.'**
  String get couldNotLaunchUrl;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get selectLanguage;

  /// No description provided for @languageSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the language used across Dogality. AI reports are translated only when you open an unlocked report in a new language.'**
  String get languageSelectionHint;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @polish.
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get polish;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Find the dog that fits your life'**
  String get onboardingTitle;

  /// No description provided for @onboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Answer 13 quick questions about your home, lifestyle, and experience. See your best matches in about 2 minutes.'**
  String get onboardingDescription;

  /// No description provided for @onboardingNoAccountNeeded.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get onboardingNoAccountNeeded;

  /// No description provided for @onboardingStartQuiz.
  ///
  /// In en, this message translates to:
  /// **'Find my match – 2 min'**
  String get onboardingStartQuiz;

  /// No description provided for @onboardingExploreBreeds.
  ///
  /// In en, this message translates to:
  /// **'Explore breeds'**
  String get onboardingExploreBreeds;

  /// No description provided for @quizQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String quizQuestionProgress(int current, int total);

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Your dog match'**
  String get quizTitle;

  /// No description provided for @quizProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Quick answers now – change or resume anytime.'**
  String get quizProgressHint;

  /// No description provided for @quizLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave quiz?'**
  String get quizLeaveTitle;

  /// No description provided for @quizLeaveDescription.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved, so you can continue from this question later.'**
  String get quizLeaveDescription;

  /// No description provided for @quizKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get quizKeepGoing;

  /// No description provided for @quizLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get quizLeave;

  /// No description provided for @quizPreviousQuestion.
  ///
  /// In en, this message translates to:
  /// **'Previous question'**
  String get quizPreviousQuestion;

  /// No description provided for @quizBuildingRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Building your recommendation'**
  String get quizBuildingRecommendation;

  /// No description provided for @quizMatchingHome.
  ///
  /// In en, this message translates to:
  /// **'Matching your home and living space…'**
  String get quizMatchingHome;

  /// No description provided for @quizCheckingActivity.
  ///
  /// In en, this message translates to:
  /// **'Checking activity and time needs…'**
  String get quizCheckingActivity;

  /// No description provided for @quizFactoringExperience.
  ///
  /// In en, this message translates to:
  /// **'Factoring in your dog experience…'**
  String get quizFactoringExperience;

  /// No description provided for @quizHighlightingTradeoffs.
  ///
  /// In en, this message translates to:
  /// **'Highlighting the trade-offs to consider…'**
  String get quizHighlightingTradeoffs;

  /// No description provided for @paywallUnlockComparison.
  ///
  /// In en, this message translates to:
  /// **'Unlock your expert comparison'**
  String get paywallUnlockComparison;

  /// No description provided for @paywallUnlockPlan.
  ///
  /// In en, this message translates to:
  /// **'Unlock your full decision plan'**
  String get paywallUnlockPlan;

  /// No description provided for @paywallComparisonOneCredit.
  ///
  /// In en, this message translates to:
  /// **'One credit unlocks this pair. No subscription.'**
  String get paywallComparisonOneCredit;

  /// No description provided for @paywallOneTimeCredits.
  ///
  /// In en, this message translates to:
  /// **'One-time credits. No subscription.'**
  String get paywallOneTimeCredits;

  /// No description provided for @paywallComparisonBenefitVerdict.
  ///
  /// In en, this message translates to:
  /// **'Clear verdict for each owner lifestyle'**
  String get paywallComparisonBenefitVerdict;

  /// No description provided for @paywallComparisonBenefitNeeds.
  ///
  /// In en, this message translates to:
  /// **'Side-by-side energy, training and home needs'**
  String get paywallComparisonBenefitNeeds;

  /// No description provided for @paywallComparisonBenefitTradeoffs.
  ///
  /// In en, this message translates to:
  /// **'Practical trade-offs before you decide'**
  String get paywallComparisonBenefitTradeoffs;

  /// No description provided for @paywallPlanBenefitFit.
  ///
  /// In en, this message translates to:
  /// **'Personalized fit and deal breakers'**
  String get paywallPlanBenefitFit;

  /// No description provided for @paywallPlanBenefitGuidance.
  ///
  /// In en, this message translates to:
  /// **'Training, health and cost guidance'**
  String get paywallPlanBenefitGuidance;

  /// No description provided for @paywallPlanBenefitChecklist.
  ///
  /// In en, this message translates to:
  /// **'Practical first-30-days checklist'**
  String get paywallPlanBenefitChecklist;

  /// No description provided for @paywallStarterPack.
  ///
  /// In en, this message translates to:
  /// **'🐾 Starter Pack'**
  String get paywallStarterPack;

  /// No description provided for @paywallStarterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'1 AI Report · the easiest way to start'**
  String get paywallStarterSubtitle;

  /// No description provided for @paywallDecisionPack.
  ///
  /// In en, this message translates to:
  /// **'🏆 Decision Pack'**
  String get paywallDecisionPack;

  /// No description provided for @paywallDecisionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'5 AI Reports'**
  String get paywallDecisionSubtitle;

  /// No description provided for @paywallBestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get paywallBestValue;

  /// No description provided for @paywallPerReport.
  ///
  /// In en, this message translates to:
  /// **'{price} per report'**
  String paywallPerReport(Object price);

  /// No description provided for @paywallBuyFor.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price}'**
  String paywallBuyFor(Object price);

  /// No description provided for @paywallSelectPack.
  ///
  /// In en, this message translates to:
  /// **'Select a pack'**
  String get paywallSelectPack;

  /// No description provided for @paywallCreditsNeverExpire.
  ///
  /// In en, this message translates to:
  /// **'Credits never expire. No recurring charges.'**
  String get paywallCreditsNeverExpire;

  /// No description provided for @paywallPurchaseConfirming.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is being confirmed'**
  String get paywallPurchaseConfirming;

  /// No description provided for @paywallPurchaseSaved.
  ///
  /// In en, this message translates to:
  /// **'Your pending purchase was saved. You can safely leave and come back – we will check again when you return.'**
  String get paywallPurchaseSaved;

  /// No description provided for @paywallCheckCredit.
  ///
  /// In en, this message translates to:
  /// **'Check credit confirmation'**
  String get paywallCheckCredit;

  /// No description provided for @paywallOfferingsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not load purchase options.'**
  String get paywallOfferingsUnavailable;

  /// No description provided for @paywallConnectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get paywallConnectionRetry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @paywallReportPreview.
  ///
  /// In en, this message translates to:
  /// **'YOUR FREE REPORT PREVIEW'**
  String get paywallReportPreview;

  /// No description provided for @paywallComparisonPreview.
  ///
  /// In en, this message translates to:
  /// **'YOUR FREE COMPARISON PREVIEW'**
  String get paywallComparisonPreview;

  /// No description provided for @paywallOwnershipPlan.
  ///
  /// In en, this message translates to:
  /// **'{breedName} ownership plan'**
  String paywallOwnershipPlan(Object breedName);

  /// No description provided for @paywallMatchWithBreed.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% match · {breedName}'**
  String paywallMatchWithBreed(int percentage, Object breedName);

  /// No description provided for @paywallWhyItWorks.
  ///
  /// In en, this message translates to:
  /// **'Why this could work for you'**
  String get paywallWhyItWorks;

  /// No description provided for @paywallConsider.
  ///
  /// In en, this message translates to:
  /// **'Consider: {warning}'**
  String paywallConsider(Object warning);

  /// No description provided for @paywallFullPlanPreview.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full plan: your match reasons, key trade-off, adoption questions and first-30-days checklist, plus health and cost planning prompts.'**
  String get paywallFullPlanPreview;

  /// No description provided for @paywallComparisonPreviewDescription.
  ///
  /// In en, this message translates to:
  /// **'You already have the factual snapshot. Unlock the expert verdict, the lifestyle trade-offs and the better fit for your home.'**
  String get paywallComparisonPreviewDescription;

  /// No description provided for @paywallPreparingComparison.
  ///
  /// In en, this message translates to:
  /// **'Preparing your comparison'**
  String get paywallPreparingComparison;

  /// No description provided for @paywallPreparingReport.
  ///
  /// In en, this message translates to:
  /// **'Preparing your report'**
  String get paywallPreparingReport;

  /// No description provided for @paywallPaymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get paywallPaymentConfirmed;

  /// No description provided for @paywallCompletingPurchase.
  ///
  /// In en, this message translates to:
  /// **'Completing your purchase'**
  String get paywallCompletingPurchase;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your SoulMutts'**
  String get resultsTitle;

  /// No description provided for @resultsNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches available yet.'**
  String get resultsNoMatches;

  /// No description provided for @resultsScoreExplanation.
  ///
  /// In en, this message translates to:
  /// **'Scores compare your answers with breed traits. They are not probabilities or guarantees.'**
  String get resultsScoreExplanation;

  /// No description provided for @resultsTiedScoreExplanation.
  ///
  /// In en, this message translates to:
  /// **'Several breeds share this score; their order uses additional fit signals.'**
  String get resultsTiedScoreExplanation;

  /// No description provided for @resultsMatch.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% Match'**
  String resultsMatch(int percentage);

  /// No description provided for @resultsNextForTopMatch.
  ///
  /// In en, this message translates to:
  /// **'NEXT FOR YOUR #1 MATCH'**
  String get resultsNextForTopMatch;

  /// No description provided for @resultsFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Deciding with someone else?'**
  String get resultsFamilyTitle;

  /// No description provided for @resultsFamilyDescription.
  ///
  /// In en, this message translates to:
  /// **'Invite your household to answer separately. We will find one shared match and show where your preferences differ.'**
  String get resultsFamilyDescription;

  /// No description provided for @resultsStartFamilyQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start a Family Quiz'**
  String get resultsStartFamilyQuiz;

  /// No description provided for @resultsCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Deciding between your top two?'**
  String get resultsCompareTitle;

  /// No description provided for @resultsCompareDescription.
  ///
  /// In en, this message translates to:
  /// **'{breedA} ({percentageA}%) vs {breedB} ({percentageB}%) – see the lifestyle trade-offs side by side.'**
  String resultsCompareDescription(
    Object breedA,
    int percentageA,
    Object breedB,
    int percentageB,
  );

  /// No description provided for @resultsCompareTopMatches.
  ///
  /// In en, this message translates to:
  /// **'Compare your top matches'**
  String get resultsCompareTopMatches;

  /// No description provided for @resultsTopResult.
  ///
  /// In en, this message translates to:
  /// **'TOP RESULT FROM YOUR QUIZ'**
  String get resultsTopResult;

  /// No description provided for @resultsMatchWithBreed.
  ///
  /// In en, this message translates to:
  /// **'{breedName} · {percentage}% match'**
  String resultsMatchWithBreed(Object breedName, int percentage);

  /// No description provided for @resultsOwnershipPlan.
  ///
  /// In en, this message translates to:
  /// **'Your ownership plan'**
  String get resultsOwnershipPlan;

  /// No description provided for @resultsPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'Built around your #1 match, {breedName}. Preview why it may fit, then unlock adoption questions, a first-30-days checklist and practical health and cost planning.'**
  String resultsPlanDescription(Object breedName);

  /// No description provided for @resultsSeePlan.
  ///
  /// In en, this message translates to:
  /// **'See {breedName}\'s plan'**
  String resultsSeePlan(Object breedName);

  /// No description provided for @familyAddendumTitle.
  ///
  /// In en, this message translates to:
  /// **'Family decision addendum'**
  String get familyAddendumTitle;

  /// No description provided for @familyAddendumChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your family plan…'**
  String get familyAddendumChecking;

  /// No description provided for @familyAddendumCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating your family plan…'**
  String get familyAddendumCreating;

  /// No description provided for @familyAddendumCheckingCredit.
  ///
  /// In en, this message translates to:
  /// **'Checking your available credit…'**
  String get familyAddendumCheckingCredit;

  /// No description provided for @familyAddendumPaymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Preparing your plan…'**
  String get familyAddendumPaymentConfirmed;

  /// No description provided for @familyAddendumLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this family plan. Please try again.'**
  String get familyAddendumLoadFailed;

  /// No description provided for @familyAddendumHeader.
  ///
  /// In en, this message translates to:
  /// **'A shared companion to your {breedName} ownership report, built for {participantCount} family members.'**
  String familyAddendumHeader(Object breedName, int participantCount);

  /// No description provided for @familyAddendumUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock your family addendum'**
  String get familyAddendumUnlockTitle;

  /// No description provided for @familyAddendumUnlockDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep your individual {breedName} ownership report. One credit adds the shared verdict, deal-breakers and division of care for this family session.'**
  String familyAddendumUnlockDescription(Object breedName);

  /// No description provided for @familyAddendumPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your plan…'**
  String get familyAddendumPreparing;

  /// No description provided for @familyAddendumUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock family plan'**
  String get familyAddendumUnlock;

  /// No description provided for @pdfTagline.
  ///
  /// In en, this message translates to:
  /// **'Find Your Perfect Match'**
  String get pdfTagline;

  /// No description provided for @pdfFileSuffix.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get pdfFileSuffix;

  /// No description provided for @pdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pdfPage(int current, int total);

  /// No description provided for @pdfShareSubject.
  ///
  /// In en, this message translates to:
  /// **'{title} – Dogality report'**
  String pdfShareSubject(Object title);

  /// No description provided for @pdfShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out this {title} report from Dogality!'**
  String pdfShareText(Object title);

  /// No description provided for @trainingStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String trainingStepProgress(int current, int total);

  /// No description provided for @trainingFinishPreview.
  ///
  /// In en, this message translates to:
  /// **'Finish preview'**
  String get trainingFinishPreview;

  /// No description provided for @trainingCompleteSession.
  ///
  /// In en, this message translates to:
  /// **'Complete session'**
  String get trainingCompleteSession;

  /// No description provided for @trainingNextStep.
  ///
  /// In en, this message translates to:
  /// **'Got it, next step'**
  String get trainingNextStep;

  /// No description provided for @trainingSessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete!'**
  String get trainingSessionComplete;

  /// No description provided for @trainingGreatWorkWithDog.
  ///
  /// In en, this message translates to:
  /// **'Great work with {dogName}'**
  String trainingGreatWorkWithDog(Object dogName);

  /// No description provided for @trainingDayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String trainingDayStreak(int count);

  /// No description provided for @trainingLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up!'**
  String get trainingLevelUp;

  /// No description provided for @trainingReachedLevel.
  ///
  /// In en, this message translates to:
  /// **'You reached {level}'**
  String trainingReachedLevel(Object level);

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @trainingScoreLeash.
  ///
  /// In en, this message translates to:
  /// **'Leash score'**
  String get trainingScoreLeash;

  /// No description provided for @trainingScoreRecall.
  ///
  /// In en, this message translates to:
  /// **'Recall score'**
  String get trainingScoreRecall;

  /// No description provided for @trainingScoreFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus score'**
  String get trainingScoreFocus;

  /// No description provided for @trainingScoreCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm score'**
  String get trainingScoreCalm;

  /// No description provided for @trainingScoreImpulse.
  ///
  /// In en, this message translates to:
  /// **'Impulse control'**
  String get trainingScoreImpulse;

  /// No description provided for @trainingScoreBehavior.
  ///
  /// In en, this message translates to:
  /// **'Behavior score'**
  String get trainingScoreBehavior;

  /// No description provided for @trainingScoreValue.
  ///
  /// In en, this message translates to:
  /// **'{label}  {score} / 100'**
  String trainingScoreValue(Object label, int score);

  /// No description provided for @familyQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Quiz'**
  String get familyQuizTitle;

  /// No description provided for @familyQuizReopeningJoining.
  ///
  /// In en, this message translates to:
  /// **'Reopening joining…'**
  String get familyQuizReopeningJoining;

  /// No description provided for @familyQuizClosingJoining.
  ///
  /// In en, this message translates to:
  /// **'Closing joining…'**
  String get familyQuizClosingJoining;

  /// No description provided for @familyQuizReopenJoining.
  ///
  /// In en, this message translates to:
  /// **'Reopen joining'**
  String get familyQuizReopenJoining;

  /// No description provided for @familyQuizCloseJoining.
  ///
  /// In en, this message translates to:
  /// **'Close joining'**
  String get familyQuizCloseJoining;

  /// No description provided for @familyQuizRemindFamily.
  ///
  /// In en, this message translates to:
  /// **'Remind family'**
  String get familyQuizRemindFamily;

  /// No description provided for @familyQuizInviteCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied.'**
  String get familyQuizInviteCodeCopied;

  /// No description provided for @familyQuizCopyInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Copy invite code'**
  String get familyQuizCopyInviteCode;

  /// No description provided for @familyQuizPendingParticipant.
  ///
  /// In en, this message translates to:
  /// **'1 participant'**
  String get familyQuizPendingParticipant;

  /// No description provided for @familyQuizPendingParticipants.
  ///
  /// In en, this message translates to:
  /// **'{count} participants'**
  String familyQuizPendingParticipants(int count);

  /// No description provided for @familyQuizGenerateWithoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate without {pendingPeople}?'**
  String familyQuizGenerateWithoutTitle(Object pendingPeople);

  /// No description provided for @familyQuizGenerateWithoutDescription.
  ///
  /// In en, this message translates to:
  /// **'{pendingPeople} have not finished. They will not be included in this result, and joining will close. You can start a new session to include them later.'**
  String familyQuizGenerateWithoutDescription(Object pendingPeople);

  /// No description provided for @familyQuizKeepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Keep waiting'**
  String get familyQuizKeepWaiting;

  /// No description provided for @familyQuizGenerateWithoutThem.
  ///
  /// In en, this message translates to:
  /// **'Generate without them'**
  String get familyQuizGenerateWithoutThem;

  /// No description provided for @familyQuizGenerateNowWithout.
  ///
  /// In en, this message translates to:
  /// **'Generate now without {pendingPeople}'**
  String familyQuizGenerateNowWithout(Object pendingPeople);

  /// No description provided for @familyQuizLeaveSaved.
  ///
  /// In en, this message translates to:
  /// **'Leave — we’ll save your session'**
  String get familyQuizLeaveSaved;

  /// No description provided for @familyQuizFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding your family\nSoulMutt…'**
  String get familyQuizFinding;

  /// No description provided for @familyQuizWaiting.
  ///
  /// In en, this message translates to:
  /// **'Great job!\nWaiting for others…'**
  String get familyQuizWaiting;

  /// No description provided for @familyQuizEveryoneDone.
  ///
  /// In en, this message translates to:
  /// **'Everyone is done. We are combining your answers into one family result now.'**
  String get familyQuizEveryoneDone;

  /// No description provided for @familyQuizProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} people finished · {remaining} left'**
  String familyQuizProgress(int completed, int total, int remaining);

  /// No description provided for @familyQuizHostWaitingClosed.
  ///
  /// In en, this message translates to:
  /// **'The result will be calculated automatically when the remaining people finish. Joining is closed, but current participants can still answer.'**
  String get familyQuizHostWaitingClosed;

  /// No description provided for @familyQuizHostWaitingOpen.
  ///
  /// In en, this message translates to:
  /// **'The result will be calculated automatically when the remaining people finish. Closing joining only stops new people from joining.'**
  String get familyQuizHostWaitingOpen;

  /// No description provided for @familyQuizParticipantWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved. The family result will appear automatically after everyone in this session finishes.'**
  String get familyQuizParticipantWaiting;

  /// No description provided for @familyQuizSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session is about to expire.'**
  String get familyQuizSessionExpired;

  /// No description provided for @familyQuizSessionExpiresHours.
  ///
  /// In en, this message translates to:
  /// **'Session expires in {hours}h {minutes}m'**
  String familyQuizSessionExpiresHours(int hours, int minutes);

  /// No description provided for @familyQuizSessionExpiresMinutes.
  ///
  /// In en, this message translates to:
  /// **'Session expires in {minutes} min'**
  String familyQuizSessionExpiresMinutes(int minutes);

  /// No description provided for @familyQuizParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get familyQuizParticipants;

  /// No description provided for @familyQuizLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave quiz?'**
  String get familyQuizLeaveTitle;

  /// No description provided for @familyQuizLeaveDescription.
  ///
  /// In en, this message translates to:
  /// **'Your Family Quiz is still in progress. You can come back later with Resume session, but your current screen will close now.'**
  String get familyQuizLeaveDescription;

  /// No description provided for @familyQuizStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get familyQuizStay;

  /// No description provided for @familyQuizLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get familyQuizLeave;

  /// No description provided for @familyQuizPreviousQuestion.
  ///
  /// In en, this message translates to:
  /// **'Previous question'**
  String get familyQuizPreviousQuestion;

  /// No description provided for @familyQuizSavingAnswer.
  ///
  /// In en, this message translates to:
  /// **'Saving your answer…'**
  String get familyQuizSavingAnswer;

  /// No description provided for @familyQuizSharedHomeDetails.
  ///
  /// In en, this message translates to:
  /// **'SHARED HOME DETAILS'**
  String get familyQuizSharedHomeDetails;

  /// No description provided for @familyQuizSharedHomeDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Answer these once for everyone in your home.'**
  String get familyQuizSharedHomeDetailsDescription;

  /// No description provided for @familyQuizPersonalPreferences.
  ///
  /// In en, this message translates to:
  /// **'YOUR PERSONAL PREFERENCES'**
  String get familyQuizPersonalPreferences;

  /// No description provided for @familyQuizPersonalPreferencesDescription.
  ///
  /// In en, this message translates to:
  /// **'These answers are just yours.'**
  String get familyQuizPersonalPreferencesDescription;

  /// No description provided for @familyQuizFindTitle.
  ///
  /// In en, this message translates to:
  /// **'Find Your Family\nSoulMutt'**
  String get familyQuizFindTitle;

  /// No description provided for @familyQuizFindDescription.
  ///
  /// In en, this message translates to:
  /// **'Everyone answers the quiz on their own device.\nWe find the breed that fits your whole family.'**
  String get familyQuizFindDescription;

  /// No description provided for @familyQuizSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in required'**
  String get familyQuizSignInRequired;

  /// No description provided for @familyQuizSignInRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Family Quiz requires an account so your session is saved and you can resume it later.'**
  String get familyQuizSignInRequiredDescription;

  /// No description provided for @familyQuizSignInCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in / Create account'**
  String get familyQuizSignInCreateAccount;

  /// No description provided for @familyQuizCreateSession.
  ///
  /// In en, this message translates to:
  /// **'Create Family Session'**
  String get familyQuizCreateSession;

  /// No description provided for @familyQuizCreateSessionDescription.
  ///
  /// In en, this message translates to:
  /// **'Start the shared session, invite your household, then answer on your own devices.'**
  String get familyQuizCreateSessionDescription;

  /// No description provided for @familyQuizYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get familyQuizYourName;

  /// No description provided for @familyQuizExampleAnna.
  ///
  /// In en, this message translates to:
  /// **'e.g. Anna'**
  String get familyQuizExampleAnna;

  /// No description provided for @familyQuizCreate.
  ///
  /// In en, this message translates to:
  /// **'Create session'**
  String get familyQuizCreate;

  /// No description provided for @familyQuizEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name to continue.'**
  String get familyQuizEnterName;

  /// No description provided for @familyQuizJoinSession.
  ///
  /// In en, this message translates to:
  /// **'Join Family Session'**
  String get familyQuizJoinSession;

  /// No description provided for @familyQuizJoinSessionDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the session code and your name to join.'**
  String get familyQuizJoinSessionDescription;

  /// No description provided for @familyQuizJoinPrefilledDescription.
  ///
  /// In en, this message translates to:
  /// **'You were invited to this session. Add your name to join it.'**
  String get familyQuizJoinPrefilledDescription;

  /// No description provided for @familyQuizSessionCode.
  ///
  /// In en, this message translates to:
  /// **'Session code'**
  String get familyQuizSessionCode;

  /// No description provided for @familyQuizExampleSessionCode.
  ///
  /// In en, this message translates to:
  /// **'e.g. AB12CD'**
  String get familyQuizExampleSessionCode;

  /// No description provided for @familyQuizExampleChris.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chris'**
  String get familyQuizExampleChris;

  /// No description provided for @familyQuizJoin.
  ///
  /// In en, this message translates to:
  /// **'Join session'**
  String get familyQuizJoin;

  /// No description provided for @familyQuizEnterFullSessionCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the full session code.'**
  String get familyQuizEnterFullSessionCode;

  /// No description provided for @familyQuizJoinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with code'**
  String get familyQuizJoinWithCode;

  /// No description provided for @familyQuizCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save your session. Check your connection and try again.'**
  String get familyQuizCouldNotSave;

  /// No description provided for @pdfGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF…'**
  String get pdfGenerating;

  /// No description provided for @pdfExportReport.
  ///
  /// In en, this message translates to:
  /// **'Export report'**
  String get pdfExportReport;

  /// No description provided for @pdfDownload.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get pdfDownload;

  /// No description provided for @pdfDownloadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save to your device'**
  String get pdfDownloadSubtitle;

  /// No description provided for @pdfShare.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get pdfShare;

  /// No description provided for @pdfShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Via email, messages, etc.'**
  String get pdfShareSubtitle;

  /// No description provided for @pdfDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report saved to Downloads'**
  String get pdfDownloadSuccess;

  /// No description provided for @pdfShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report shared!'**
  String get pdfShareSuccess;

  /// No description provided for @pdfExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the PDF. Please try again.'**
  String get pdfExportFailed;

  /// No description provided for @reportPreviewYourMatch.
  ///
  /// In en, this message translates to:
  /// **'YOUR {percentage}% MATCH'**
  String reportPreviewYourMatch(int percentage);

  /// No description provided for @reportPreviewCouldFit.
  ///
  /// In en, this message translates to:
  /// **'{breedName} could be a great fit'**
  String reportPreviewCouldFit(Object breedName);

  /// No description provided for @reportPreviewSignals.
  ///
  /// In en, this message translates to:
  /// **'Your quiz highlighted the following signals. Use them as a starting point before making a commitment.'**
  String get reportPreviewSignals;

  /// No description provided for @reportPreviewWhyWorks.
  ///
  /// In en, this message translates to:
  /// **'Why this match works'**
  String get reportPreviewWhyWorks;

  /// No description provided for @reportPreviewWorthConsidering.
  ///
  /// In en, this message translates to:
  /// **'Worth considering'**
  String get reportPreviewWorthConsidering;

  /// No description provided for @reportSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'FREE DECISION SAMPLE'**
  String get reportSampleLabel;

  /// No description provided for @reportSampleCatalogRating.
  ///
  /// In en, this message translates to:
  /// **'Dogality catalogue — {breedName} · {trait}: {score}/5'**
  String reportSampleCatalogRating(Object breedName, Object trait, int score);

  /// No description provided for @reportSampleTraitActivity.
  ///
  /// In en, this message translates to:
  /// **'energy'**
  String get reportSampleTraitActivity;

  /// No description provided for @reportSampleTraitGrooming.
  ///
  /// In en, this message translates to:
  /// **'grooming needs'**
  String get reportSampleTraitGrooming;

  /// No description provided for @reportSampleTraitNoise.
  ///
  /// In en, this message translates to:
  /// **'barking level'**
  String get reportSampleTraitNoise;

  /// No description provided for @reportSampleTraitGeneral.
  ///
  /// In en, this message translates to:
  /// **'size'**
  String get reportSampleTraitGeneral;

  /// No description provided for @reportSampleQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'One question before adoption'**
  String get reportSampleQuestionTitle;

  /// No description provided for @reportSampleQuestionActivity.
  ///
  /// In en, this message translates to:
  /// **'On an ordinary workday, when will you make time for exercise, enrichment and rest?'**
  String get reportSampleQuestionActivity;

  /// No description provided for @reportSampleQuestionGrooming.
  ///
  /// In en, this message translates to:
  /// **'Can you keep up with regular coat care, and have you checked local grooming availability?'**
  String get reportSampleQuestionGrooming;

  /// No description provided for @reportSampleQuestionNoise.
  ///
  /// In en, this message translates to:
  /// **'Will your home and neighbours be comfortable if your dog is more vocal than expected?'**
  String get reportSampleQuestionNoise;

  /// No description provided for @reportSampleQuestionGeneral.
  ///
  /// In en, this message translates to:
  /// **'Which daily care tasks will be yours, and who can help when your routine changes?'**
  String get reportSampleQuestionGeneral;

  /// No description provided for @reportSampleFirstWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'A first-week action you can use'**
  String get reportSampleFirstWeekTitle;

  /// No description provided for @reportSampleFirstWeekActivity.
  ///
  /// In en, this message translates to:
  /// **'Before bringing your dog home, plan realistic activity and quiet-rest windows for a normal weekday.'**
  String get reportSampleFirstWeekActivity;

  /// No description provided for @reportSampleFirstWeekGrooming.
  ///
  /// In en, this message translates to:
  /// **'Ask a local groomer about availability and start a gentle, reward-based handling routine at home.'**
  String get reportSampleFirstWeekGrooming;

  /// No description provided for @reportSampleFirstWeekNoise.
  ///
  /// In en, this message translates to:
  /// **'Choose a quiet resting spot and reward calm check-ins before introducing busier situations.'**
  String get reportSampleFirstWeekNoise;

  /// No description provided for @reportSampleFirstWeekGeneral.
  ///
  /// In en, this message translates to:
  /// **'Book an introductory vet visit and prepare a predictable food, sleep and toilet routine.'**
  String get reportSampleFirstWeekGeneral;

  /// No description provided for @reportSampleCaveat.
  ///
  /// In en, this message translates to:
  /// **'This is a starting point from your quiz and our breed catalogue, not a guarantee about an individual dog.'**
  String get reportSampleCaveat;

  /// No description provided for @reportPreviewUnlockFullPlan.
  ///
  /// In en, this message translates to:
  /// **'Unlock your full plan'**
  String get reportPreviewUnlockFullPlan;

  /// No description provided for @reportPreviewHealth.
  ///
  /// In en, this message translates to:
  /// **'Health records and questions for a vet'**
  String get reportPreviewHealth;

  /// No description provided for @reportPreviewTraining.
  ///
  /// In en, this message translates to:
  /// **'Practical training priorities'**
  String get reportPreviewTraining;

  /// No description provided for @reportPreviewCosts.
  ///
  /// In en, this message translates to:
  /// **'Cost-planning questions and a first-30-days checklist'**
  String get reportPreviewCosts;

  /// No description provided for @reportPreviewCreditExplanation.
  ///
  /// In en, this message translates to:
  /// **'Your matches are free. Choose a one-time credit pack only if you unlock this plan — no subscription. You can create an account later to keep it on every device.'**
  String get reportPreviewCreditExplanation;

  /// No description provided for @reportPreviewFullPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your full plan for {breedName}'**
  String reportPreviewFullPlanTitle(Object breedName);

  /// No description provided for @reportPreviewFullPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock adoption questions, a first-30-days checklist, training priorities and cautious health and cost guidance for your {percentage}% match.'**
  String reportPreviewFullPlanDescription(int percentage);

  /// No description provided for @reportPreviewUnlockOptions.
  ///
  /// In en, this message translates to:
  /// **'See unlock options'**
  String get reportPreviewUnlockOptions;

  /// No description provided for @matchExplanation.
  ///
  /// In en, this message translates to:
  /// **'{code, select, perfectEnergy{Perfect energy match} activityMismatch{Activity level mismatch} needsDailyExercise{Needs a lot of daily exercise} idealSize{Ideal size} differentSize{Different size than preferred} largeApartment{Large breed for apartment living} needsRoom{Needs more room than average} firstTimeChallenge{Very challenging for first-time owners} beginnerChallenge{May be harder for a beginner} beginnerFriendly{Beginner friendly} highlyTrainable{Highly trainable} harderToTrain{Harder to train} trainingStyle{Matches your training style} separationRisk{Separation anxiety risk} independentNature{Independent nature} closeCompanionship{Enjoys close companionship} goodWithChildren{Good with children} heatSensitive{Sensitive to heat} warmWeather{Handles warm weather well} coldSensitive{Sensitive to cold} coldWeather{Handles cold weather well} vocal{Can be vocal} quietBreed{Quiet breed} highGrooming{High grooming needs} lowGrooming{Low grooming needs} goodGuardian{Good guardian} lessProtective{Less protective than expected} guardingInstincts{Strong guarding instincts} companionTemperament{Companion-oriented temperament} higherFoodCosts{Higher food costs} higherGroomingCosts{Higher grooming costs} hypoallergenic{Hypoallergenic} other{}}'**
  String matchExplanation(String code);

  /// No description provided for @navQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get navQuiz;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navAdopt.
  ///
  /// In en, this message translates to:
  /// **'Adopt'**
  String get navAdopt;

  /// No description provided for @navMyDogs.
  ///
  /// In en, this message translates to:
  /// **'My Dogs'**
  String get navMyDogs;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @adoptionComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The adoption feature is coming soon!'**
  String get adoptionComingSoon;

  /// No description provided for @myDogsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Dogs'**
  String get myDogsTitle;

  /// No description provided for @myDogsGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Your dog’s progress, in one place.'**
  String get myDogsGuestTitle;

  /// No description provided for @myDogsGuestDescription.
  ///
  /// In en, this message translates to:
  /// **'Save personalised training, daily routines and milestones for every dog you care about.'**
  String get myDogsGuestDescription;

  /// No description provided for @myDogsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add your dog'**
  String get myDogsSignIn;

  /// No description provided for @myDogsFirstDogFree.
  ///
  /// In en, this message translates to:
  /// **'Your first dog and starter plan are free.'**
  String get myDogsFirstDogFree;

  /// No description provided for @myDogsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a routine your dog can enjoy.'**
  String get myDogsEmptyTitle;

  /// No description provided for @myDogsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your dog for a personalised daily plan, progress tracking and small wins worth celebrating.'**
  String get myDogsEmptyDescription;

  /// No description provided for @myDogsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add my dog'**
  String get myDogsAdd;

  /// No description provided for @myDogsAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another dog'**
  String get myDogsAddAnother;

  /// No description provided for @addDogBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get addDogBreed;

  /// No description provided for @addDogSelectBreed.
  ///
  /// In en, this message translates to:
  /// **'Select a breed'**
  String get addDogSelectBreed;

  /// No description provided for @addDogSelectedBreed.
  ///
  /// In en, this message translates to:
  /// **'Selected breed: {breedName}'**
  String addDogSelectedBreed(Object breedName);

  /// No description provided for @addDogProfilePurpose.
  ///
  /// In en, this message translates to:
  /// **'This profile is for'**
  String get addDogProfilePurpose;

  /// No description provided for @addDogMyDog.
  ///
  /// In en, this message translates to:
  /// **'My dog'**
  String get addDogMyDog;

  /// No description provided for @addDogConsidering.
  ///
  /// In en, this message translates to:
  /// **'Considering'**
  String get addDogConsidering;

  /// No description provided for @addDogName.
  ///
  /// In en, this message translates to:
  /// **'Dog’s name'**
  String get addDogName;

  /// No description provided for @addDogExampleName.
  ///
  /// In en, this message translates to:
  /// **'e.g. Buddy'**
  String get addDogExampleName;

  /// No description provided for @addDogEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get addDogEnterName;

  /// No description provided for @addDogNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get addDogNext;

  /// No description provided for @breedStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vital stats'**
  String get breedStatsTitle;

  /// No description provided for @breedStatEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy level'**
  String get breedStatEnergy;

  /// No description provided for @breedStatTrainability.
  ///
  /// In en, this message translates to:
  /// **'Trainability'**
  String get breedStatTrainability;

  /// No description provided for @breedStatKids.
  ///
  /// In en, this message translates to:
  /// **'Good with kids'**
  String get breedStatKids;

  /// No description provided for @breedStatSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get breedStatSize;

  /// No description provided for @breedStatProtectiveness.
  ///
  /// In en, this message translates to:
  /// **'Protectiveness'**
  String get breedStatProtectiveness;

  /// No description provided for @breedPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search breeds…'**
  String get breedPickerSearch;

  /// No description provided for @breedPickerMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed breed / unknown'**
  String get breedPickerMixed;

  /// No description provided for @breedPickerMixedDescription.
  ///
  /// In en, this message translates to:
  /// **'You can still start a general training plan'**
  String get breedPickerMixedDescription;

  /// No description provided for @breedPickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No breeds found for {query}'**
  String breedPickerNoResults(Object query);

  /// No description provided for @paywallCreditConfirmationPending.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed. Credit confirmation is still pending — you can safely come back later.'**
  String get paywallCreditConfirmationPending;

  /// No description provided for @paywallCreditsAdded.
  ///
  /// In en, this message translates to:
  /// **'Credits added to your account! 🎉'**
  String get paywallCreditsAdded;

  /// No description provided for @paywallRecoveryNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed, but recovery could not be saved. Keep this screen open while we confirm your credits.'**
  String get paywallRecoveryNotSaved;

  /// No description provided for @paywallCreditCheckUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed. We could not check your credits yet — you can safely try again shortly.'**
  String get paywallCreditCheckUnavailable;

  /// No description provided for @paywallPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase could not be completed. Please try again.'**
  String get paywallPurchaseFailed;

  /// No description provided for @paywallCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link.'**
  String get paywallCouldNotOpenLink;

  /// No description provided for @paywallCheckingCreditsStep.
  ///
  /// In en, this message translates to:
  /// **'Checking your credits'**
  String get paywallCheckingCreditsStep;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @historyQuizDate.
  ///
  /// In en, this message translates to:
  /// **'Quiz date {date}'**
  String historyQuizDate(Object date);

  /// No description provided for @addDogPhotoSemantics.
  ///
  /// In en, this message translates to:
  /// **'Add or change dog photo'**
  String get addDogPhotoSemantics;

  /// No description provided for @addDogAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addDogAddPhoto;

  /// No description provided for @addDogOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get addDogOptional;

  /// No description provided for @addDogFirstFocus.
  ///
  /// In en, this message translates to:
  /// **'Your first 7-day focus'**
  String get addDogFirstFocus;

  /// No description provided for @addDogFocusRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the goal you want to work on first.'**
  String get addDogFocusRequired;

  /// No description provided for @addDogFocusLeash.
  ///
  /// In en, this message translates to:
  /// **'Walking nicely on leash'**
  String get addDogFocusLeash;

  /// No description provided for @addDogFocusRecall.
  ///
  /// In en, this message translates to:
  /// **'Reliable recall'**
  String get addDogFocusRecall;

  /// No description provided for @addDogFocusBarking.
  ///
  /// In en, this message translates to:
  /// **'Less barking / calmer home'**
  String get addDogFocusBarking;

  /// No description provided for @addDogFocusAnxiety.
  ///
  /// In en, this message translates to:
  /// **'Confidence and calm'**
  String get addDogFocusAnxiety;

  /// No description provided for @addDogFocusObedience.
  ///
  /// In en, this message translates to:
  /// **'Focus and impulse control'**
  String get addDogFocusObedience;

  /// No description provided for @addDogFocusDescription.
  ///
  /// In en, this message translates to:
  /// **'We will put this plan first and adjust it as you progress.'**
  String get addDogFocusDescription;

  /// No description provided for @addDogExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get addDogExperience;

  /// No description provided for @addDogExperienceNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get addDogExperienceNew;

  /// No description provided for @addDogExperienceSome.
  ///
  /// In en, this message translates to:
  /// **'Some'**
  String get addDogExperienceSome;

  /// No description provided for @addDogExperienceConfident.
  ///
  /// In en, this message translates to:
  /// **'Confident'**
  String get addDogExperienceConfident;

  /// No description provided for @addDogTimePerDay.
  ///
  /// In en, this message translates to:
  /// **'Time / day'**
  String get addDogTimePerDay;

  /// No description provided for @addDogEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Your environment'**
  String get addDogEnvironment;

  /// No description provided for @addDogEnvironmentApartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment / city'**
  String get addDogEnvironmentApartment;

  /// No description provided for @addDogEnvironmentHouse.
  ///
  /// In en, this message translates to:
  /// **'House / garden'**
  String get addDogEnvironmentHouse;

  /// No description provided for @addDogEnvironmentMixed.
  ///
  /// In en, this message translates to:
  /// **'A bit of both'**
  String get addDogEnvironmentMixed;

  /// No description provided for @addDogAgeNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Age not added'**
  String get addDogAgeNotAdded;

  /// No description provided for @addDogHowOld.
  ///
  /// In en, this message translates to:
  /// **'How old is your dog?'**
  String get addDogHowOld;

  /// No description provided for @addDogAddAge.
  ///
  /// In en, this message translates to:
  /// **'Add age'**
  String get addDogAddAge;

  /// No description provided for @addDogSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get addDogSkipForNow;

  /// No description provided for @addDogAgeLater.
  ///
  /// In en, this message translates to:
  /// **'You can add this later from Edit profile.'**
  String get addDogAgeLater;

  /// No description provided for @addDogAgeHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — this helps tailor the routine.'**
  String get addDogAgeHint;

  /// No description provided for @addDogAgeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate age'**
  String get addDogAgeEstimate;

  /// No description provided for @addDogAgeExact.
  ///
  /// In en, this message translates to:
  /// **'Exact date'**
  String get addDogAgeExact;

  /// No description provided for @addDogSelectBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get addDogSelectBirthDate;

  /// No description provided for @addDogApproximateAge.
  ///
  /// In en, this message translates to:
  /// **'Approximate age'**
  String get addDogApproximateAge;

  /// No description provided for @addDogAgeRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Select an age range'**
  String get addDogAgeRangeHint;

  /// No description provided for @addDogAgePuppy.
  ///
  /// In en, this message translates to:
  /// **'Puppy · under 1 year'**
  String get addDogAgePuppy;

  /// No description provided for @addDogAgeYoung.
  ///
  /// In en, this message translates to:
  /// **'Young adult · 1–3 years'**
  String get addDogAgeYoung;

  /// No description provided for @addDogAgeAdult.
  ///
  /// In en, this message translates to:
  /// **'Adult · 4–7 years'**
  String get addDogAgeAdult;

  /// No description provided for @addDogAgeSenior.
  ///
  /// In en, this message translates to:
  /// **'Senior · 8+ years'**
  String get addDogAgeSenior;

  /// No description provided for @addDogBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get addDogBack;

  /// No description provided for @addDogSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get addDogSave;

  /// No description provided for @myDogsAddAnotherProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Add another profile'**
  String get myDogsAddAnotherProfileTitle;

  /// No description provided for @myDogsAdditionalProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Your free dog profile is already in use. You can still explore routines for breeds you are considering.'**
  String get myDogsAdditionalProfileDescription;

  /// No description provided for @myDogsExploreBreed.
  ///
  /// In en, this message translates to:
  /// **'Explore another breed'**
  String get myDogsExploreBreed;

  /// No description provided for @myDogsFreePlanningProfile.
  ///
  /// In en, this message translates to:
  /// **'Free planning profile · no progress tracking'**
  String get myDogsFreePlanningProfile;

  /// No description provided for @myDogsAddPremium.
  ///
  /// In en, this message translates to:
  /// **'Add another dog with Premium'**
  String get myDogsAddPremium;

  /// No description provided for @myDogsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get myDogsEditProfile;

  /// No description provided for @myDogsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get myDogsRemove;

  /// No description provided for @myDogsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {dogName}?'**
  String myDogsRemoveTitle(Object dogName);

  /// No description provided for @myDogsRemoveDescription.
  ///
  /// In en, this message translates to:
  /// **'This will remove the profile. Saved breeds are not affected.'**
  String get myDogsRemoveDescription;

  /// No description provided for @myDogsRemovedInSeconds.
  ///
  /// In en, this message translates to:
  /// **'{dogName} will be removed in 5 seconds.'**
  String myDogsRemovedInSeconds(Object dogName);

  /// No description provided for @myDogsUndo.
  ///
  /// In en, this message translates to:
  /// **'UNDO'**
  String get myDogsUndo;

  /// No description provided for @authError.
  ///
  /// In en, this message translates to:
  /// **'Authentication error'**
  String get authError;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get authWelcomeBack;

  /// No description provided for @authSaveDecisionPlan.
  ///
  /// In en, this message translates to:
  /// **'Save your decision plan'**
  String get authSaveDecisionPlan;

  /// No description provided for @authRecoverPurchases.
  ///
  /// In en, this message translates to:
  /// **'Sign in to recover your purchases.'**
  String get authRecoverPurchases;

  /// No description provided for @authKeepPlanAvailable.
  ///
  /// In en, this message translates to:
  /// **'Keep your plan, reports, and purchases available on every device.'**
  String get authKeepPlanAvailable;

  /// No description provided for @authEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailAddress;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authEmailInvalid;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long'**
  String get authPasswordInvalid;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get authOr;

  /// No description provided for @authAppleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get authAppleSignIn;

  /// No description provided for @authAppleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up with Apple'**
  String get authAppleSignUp;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account? '**
  String get authNoAccount;

  /// No description provided for @authHasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get authHasAccount;

  /// No description provided for @authRegistrationPrefix.
  ///
  /// In en, this message translates to:
  /// **'By registering, you accept the '**
  String get authRegistrationPrefix;

  /// No description provided for @authAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get authAnd;

  /// No description provided for @authPrivacyPolicySentenceEnd.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy.'**
  String get authPrivacyPolicySentenceEnd;

  /// No description provided for @profileAccountSecured.
  ///
  /// In en, this message translates to:
  /// **'Account secured'**
  String get profileAccountSecured;

  /// No description provided for @profileLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogOut;

  /// No description provided for @profileLogOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogOutTitle;

  /// No description provided for @profileLogOutDescription.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get profileLogOutDescription;

  /// No description provided for @profileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get profileConfirm;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get profileDeleteAccountTitle;

  /// No description provided for @profileDeleteAccountPermanent.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and cannot be undone.'**
  String get profileDeleteAccountPermanent;

  /// No description provided for @profileActiveSubscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'An active subscription was found. Cancel it in Apple Subscription Settings before deleting your account to avoid future charges.'**
  String get profileActiveSubscriptionWarning;

  /// No description provided for @profileSubscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'Deleting your Dogality account does not cancel Apple subscriptions. If you have one, cancel it in Apple Subscription Settings to avoid future charges.'**
  String get profileSubscriptionWarning;

  /// No description provided for @profileUnusedCredits.
  ///
  /// In en, this message translates to:
  /// **'You have {count} unused {count, plural, =1{credit} other{credits}} that will be permanently lost.'**
  String profileUnusedCredits(int count);

  /// No description provided for @profileManageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get profileManageSubscription;

  /// No description provided for @profilePurchases.
  ///
  /// In en, this message translates to:
  /// **'PURCHASES'**
  String get profilePurchases;

  /// No description provided for @profileDecisionBundleActive.
  ///
  /// In en, this message translates to:
  /// **'Decision Bundle (Active)'**
  String get profileDecisionBundleActive;

  /// No description provided for @profileUnlimitedComparisons.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI comparisons'**
  String get profileUnlimitedComparisons;

  /// No description provided for @profileAvailableCredits.
  ///
  /// In en, this message translates to:
  /// **'Available report credits'**
  String get profileAvailableCredits;

  /// No description provided for @profileManageSubscriptionError.
  ///
  /// In en, this message translates to:
  /// **'Could not open Apple Subscription Settings.'**
  String get profileManageSubscriptionError;

  /// No description provided for @profileDeletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get profileDeletingAccount;

  /// No description provided for @profileAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get profileAccountDeleted;

  /// No description provided for @profileDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not delete your account. Check your connection and try again.'**
  String get profileDeleteAccountFailed;

  /// No description provided for @familyQuizWaitingRoom.
  ///
  /// In en, this message translates to:
  /// **'Waiting room'**
  String get familyQuizWaitingRoom;

  /// No description provided for @familyQuizInviteFamily.
  ///
  /// In en, this message translates to:
  /// **'Invite family'**
  String get familyQuizInviteFamily;

  /// No description provided for @familyQuizParticipantsCount.
  ///
  /// In en, this message translates to:
  /// **'Participants ({count})'**
  String familyQuizParticipantsCount(int count);

  /// No description provided for @familyQuizRemoveParticipantTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String familyQuizRemoveParticipantTitle(Object name);

  /// No description provided for @familyQuizRemoveParticipantDescription.
  ///
  /// In en, this message translates to:
  /// **'Their saved answers will be removed from this family session.'**
  String get familyQuizRemoveParticipantDescription;

  /// No description provided for @familyQuizStartAlone.
  ///
  /// In en, this message translates to:
  /// **'Start alone?'**
  String get familyQuizStartAlone;

  /// No description provided for @familyQuizStartAloneDescription.
  ///
  /// In en, this message translates to:
  /// **'You are the only participant right now. You can still invite others later unless you close joining.'**
  String get familyQuizStartAloneDescription;

  /// No description provided for @familyQuizInviteFamilyFirst.
  ///
  /// In en, this message translates to:
  /// **'Invite family first'**
  String get familyQuizInviteFamilyFirst;

  /// No description provided for @familyQuizStartAnyway.
  ///
  /// In en, this message translates to:
  /// **'Start anyway'**
  String get familyQuizStartAnyway;

  /// No description provided for @familyQuizSetSharedHomeDetails.
  ///
  /// In en, this message translates to:
  /// **'Set shared home details'**
  String get familyQuizSetSharedHomeDetails;

  /// No description provided for @familyQuizAnswerPreferences.
  ///
  /// In en, this message translates to:
  /// **'Answer my preferences'**
  String get familyQuizAnswerPreferences;

  /// No description provided for @familyQuizHostStartHint.
  ///
  /// In en, this message translates to:
  /// **'You will set the shared home details first. Everyone then answers only their own preferences.'**
  String get familyQuizHostStartHint;

  /// No description provided for @familyQuizParticipantStartHint.
  ///
  /// In en, this message translates to:
  /// **'You can answer your preferences now. The host adds shared home details separately, and your answers stay personal.'**
  String get familyQuizParticipantStartHint;

  /// No description provided for @familyQuizCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied to clipboard'**
  String get familyQuizCodeCopied;

  /// No description provided for @familyQuizCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get familyQuizCopyCode;

  /// No description provided for @familyQuizResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Family SoulMutts'**
  String get familyQuizResultsTitle;

  /// No description provided for @familyQuizYourResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Family SoulMutts'**
  String get familyQuizYourResultsTitle;

  /// No description provided for @familyQuizAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your family answers…'**
  String get familyQuizAnalyzing;

  /// No description provided for @familyQuizStartNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new Family Quiz'**
  String get familyQuizStartNew;

  /// No description provided for @familyPlanNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No family match is available yet.'**
  String get familyPlanNoMatch;

  /// No description provided for @familyPlanBreedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This breed is not available right now.'**
  String get familyPlanBreedUnavailable;

  /// No description provided for @familyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family decision plan'**
  String get familyPlanTitle;

  /// No description provided for @familyPlanMatch.
  ///
  /// In en, this message translates to:
  /// **'FAMILY {percentage}% MATCH'**
  String familyPlanMatch(int percentage);

  /// No description provided for @familyPlanBreedCouldWork.
  ///
  /// In en, this message translates to:
  /// **'{breedName} could work for your household'**
  String familyPlanBreedCouldWork(Object breedName);

  /// No description provided for @familyPlanBuiltFrom.
  ///
  /// In en, this message translates to:
  /// **'Built from {count} family responses. It balances your shared needs and calls out the trade-offs to resolve together.'**
  String familyPlanBuiltFrom(int count);

  /// No description provided for @familyPlanWhyWorks.
  ///
  /// In en, this message translates to:
  /// **'Why this works for your family'**
  String get familyPlanWhyWorks;

  /// No description provided for @familyPlanDiscuss.
  ///
  /// In en, this message translates to:
  /// **'Discuss before you decide'**
  String get familyPlanDiscuss;

  /// No description provided for @familyPlanUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock your family plan'**
  String get familyPlanUnlockTitle;

  /// No description provided for @familyPlanBenefitDealBreakers.
  ///
  /// In en, this message translates to:
  /// **'Shared deal breakers and practical compromises'**
  String get familyPlanBenefitDealBreakers;

  /// No description provided for @familyPlanBenefitRoutine.
  ///
  /// In en, this message translates to:
  /// **'Training and home-routine guidance for your household'**
  String get familyPlanBenefitRoutine;

  /// No description provided for @familyPlanBenefitChecklist.
  ///
  /// In en, this message translates to:
  /// **'First-year cost and ownership checklist'**
  String get familyPlanBenefitChecklist;

  /// No description provided for @familyPlanFreeMatches.
  ///
  /// In en, this message translates to:
  /// **'Your family matches are free. One report credit unlocks this shared decision plan — no subscription.'**
  String get familyPlanFreeMatches;

  /// No description provided for @familyPlanViewOptions.
  ///
  /// In en, this message translates to:
  /// **'View family plan options'**
  String get familyPlanViewOptions;

  /// No description provided for @familyQuizPastTitle.
  ///
  /// In en, this message translates to:
  /// **'Past Family Quiz'**
  String get familyQuizPastTitle;

  /// No description provided for @familyQuizLoadingResults.
  ///
  /// In en, this message translates to:
  /// **'Loading family results…'**
  String get familyQuizLoadingResults;

  /// No description provided for @familyQuizLoadResultsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load these family quiz results.'**
  String get familyQuizLoadResultsFailed;

  /// No description provided for @familyQuizTryAgainSoon.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get familyQuizTryAgainSoon;

  /// No description provided for @familyQuizGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get familyQuizGoBack;

  /// No description provided for @trainingPlanMeta.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {difficulty}'**
  String trainingPlanMeta(int minutes, Object difficulty);

  /// No description provided for @trainingDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total} · {title}'**
  String trainingDayOf(int day, int total, Object title);

  /// No description provided for @trainingPreviewRoutine.
  ///
  /// In en, this message translates to:
  /// **'Preview today’s routine'**
  String get trainingPreviewRoutine;

  /// No description provided for @trainingRepeatSession.
  ///
  /// In en, this message translates to:
  /// **'Repeat session'**
  String get trainingRepeatSession;

  /// No description provided for @trainingStartToday.
  ///
  /// In en, this message translates to:
  /// **'Start today’s training'**
  String get trainingStartToday;

  /// No description provided for @trainingNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No training plans are available for this dog yet.'**
  String get trainingNoPlans;

  /// No description provided for @trainingPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get trainingPremium;

  /// No description provided for @trainingRoutinePreview.
  ///
  /// In en, this message translates to:
  /// **'{days}-day routine preview'**
  String trainingRoutinePreview(int days);

  /// No description provided for @trainingRoutineLength.
  ///
  /// In en, this message translates to:
  /// **'{days}-day routine'**
  String trainingRoutineLength(int days);

  /// No description provided for @trainingSessionsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} sessions completed'**
  String trainingSessionsCompleted(int completed, int total);

  /// No description provided for @trainingPlanFinished.
  ///
  /// In en, this message translates to:
  /// **'Routine complete — you can repeat a session anytime'**
  String get trainingPlanFinished;

  /// No description provided for @trainingUnlockRoutineDays.
  ///
  /// In en, this message translates to:
  /// **'Unlock all {days} days of this routine and the full training library'**
  String trainingUnlockRoutineDays(int days);

  /// No description provided for @trainingNextGoal.
  ///
  /// In en, this message translates to:
  /// **'Next goal: {title}'**
  String trainingNextGoal(Object title);

  /// No description provided for @trainingExploreRoutineDays.
  ///
  /// In en, this message translates to:
  /// **'Explore this breed’s {days}-day routine'**
  String trainingExploreRoutineDays(int days);

  /// No description provided for @trainingYourPlanDays.
  ///
  /// In en, this message translates to:
  /// **'Your {days}-day plan'**
  String trainingYourPlanDays(int days);

  /// No description provided for @trainingDogPlanDays.
  ///
  /// In en, this message translates to:
  /// **'{dogName}’s {days}-day plan: {focus}'**
  String trainingDogPlanDays(Object dogName, int days, Object focus);

  /// No description provided for @trainingFreePlanCompletedDays.
  ///
  /// In en, this message translates to:
  /// **'{dogName} completed a free {days}-day routine! 🎉'**
  String trainingFreePlanCompletedDays(Object dogName, int days);

  /// No description provided for @trainingUnlockForDog.
  ///
  /// In en, this message translates to:
  /// **'Next for {dogName}'**
  String trainingUnlockForDog(Object dogName);

  /// No description provided for @familyQuizParticipantWaitingStatus.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get familyQuizParticipantWaitingStatus;

  /// No description provided for @familyQuizParticipantInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get familyQuizParticipantInProgress;

  /// No description provided for @familyQuizParticipantDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get familyQuizParticipantDone;

  /// No description provided for @familyQuizParticipantYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String familyQuizParticipantYou(Object name);

  /// No description provided for @familyQuizRemoveParticipant.
  ///
  /// In en, this message translates to:
  /// **'Remove participant'**
  String get familyQuizRemoveParticipant;

  /// No description provided for @familyQuizTradeOff.
  ///
  /// In en, this message translates to:
  /// **'Trade-off: {warning}'**
  String familyQuizTradeOff(Object warning);

  /// No description provided for @familyQuizAlternativeDescription.
  ///
  /// In en, this message translates to:
  /// **'A strong alternative if this balance feels right for your family.'**
  String get familyQuizAlternativeDescription;

  /// No description provided for @familyQuizViewBreedDetails.
  ///
  /// In en, this message translates to:
  /// **'View breed details'**
  String get familyQuizViewBreedDetails;

  /// No description provided for @familyQuizUnavailableBreedDescription.
  ///
  /// In en, this message translates to:
  /// **'{breedName} is a {percentage}% family match. Its breed details are unavailable right now, but your family result is saved.'**
  String familyQuizUnavailableBreedDescription(
    Object breedName,
    int percentage,
  );

  /// No description provided for @familyQuizResultsSummary.
  ///
  /// In en, this message translates to:
  /// **'{participants} family members · {matches} strongest matches'**
  String familyQuizResultsSummary(int participants, int matches);

  /// No description provided for @familyQuizOtherCompromises.
  ///
  /// In en, this message translates to:
  /// **'Other good compromises'**
  String get familyQuizOtherCompromises;

  /// No description provided for @familyQuizOtherCompromisesDescription.
  ///
  /// In en, this message translates to:
  /// **'Each option balances a different part of your family’s preferences.'**
  String get familyQuizOtherCompromisesDescription;

  /// No description provided for @familyQuizConflictsTitle.
  ///
  /// In en, this message translates to:
  /// **'Family preferences that differ'**
  String get familyQuizConflictsTitle;

  /// No description provided for @familyConflictChoices.
  ///
  /// In en, this message translates to:
  /// **'Your family chose: {values}.'**
  String familyConflictChoices(Object values);

  /// No description provided for @familyConflictChoicesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your family chose different options.'**
  String get familyConflictChoicesUnavailable;

  /// No description provided for @familyConflictDiscuss.
  ///
  /// In en, this message translates to:
  /// **'Which option can everyone support?'**
  String get familyConflictDiscuss;

  /// No description provided for @familyConflictDiscussBudget.
  ///
  /// In en, this message translates to:
  /// **'What monthly amount can everyone commit to?'**
  String get familyConflictDiscussBudget;

  /// No description provided for @familyConflictDiscussAllergies.
  ///
  /// In en, this message translates to:
  /// **'Is an allergy-safe coat essential for anyone?'**
  String get familyConflictDiscussAllergies;

  /// No description provided for @familyConflictDiscussKids.
  ///
  /// In en, this message translates to:
  /// **'How will the dog spend time with the children?'**
  String get familyConflictDiscussKids;

  /// No description provided for @familyConflictDiscussTime.
  ///
  /// In en, this message translates to:
  /// **'Who can care for the dog on your busiest days?'**
  String get familyConflictDiscussTime;

  /// No description provided for @familyReasonTrainingStyle.
  ///
  /// In en, this message translates to:
  /// **'Training style aligns well'**
  String get familyReasonTrainingStyle;

  /// No description provided for @familyWarningBarkingTolerance.
  ///
  /// In en, this message translates to:
  /// **'Barking tolerance mismatch'**
  String get familyWarningBarkingTolerance;

  /// No description provided for @familyWarningGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming needs may feel high'**
  String get familyWarningGrooming;

  /// No description provided for @familyReasonDogRole.
  ///
  /// In en, this message translates to:
  /// **'Strong fit for preferred dog role'**
  String get familyReasonDogRole;

  /// No description provided for @familyWarningGroomingBudget.
  ///
  /// In en, this message translates to:
  /// **'Grooming upkeep may stretch budget'**
  String get familyWarningGroomingBudget;

  /// No description provided for @familyQuizNoSharedMatch.
  ///
  /// In en, this message translates to:
  /// **'No shared match yet'**
  String get familyQuizNoSharedMatch;

  /// No description provided for @familyQuizNoSharedMatchDescription.
  ///
  /// In en, this message translates to:
  /// **'Your household answers did not produce a reliable shared recommendation. Start a new session when you are ready to review the biggest trade-offs together.'**
  String get familyQuizNoSharedMatchDescription;

  /// No description provided for @familyQuizWhyForEveryone.
  ///
  /// In en, this message translates to:
  /// **'Why this works for everyone'**
  String get familyQuizWhyForEveryone;

  /// No description provided for @familyQuizStrongestNoReasons.
  ///
  /// In en, this message translates to:
  /// **'{breedName} is the strongest balance of your shared home needs and personal preferences.'**
  String familyQuizStrongestNoReasons(Object breedName);

  /// No description provided for @familyQuizStrongestWithReasons.
  ///
  /// In en, this message translates to:
  /// **'{reasons}. Together, these make {breedName} your strongest shared fit.'**
  String familyQuizStrongestWithReasons(Object reasons, Object breedName);

  /// No description provided for @familyQuizSharedPlan.
  ///
  /// In en, this message translates to:
  /// **'Your shared decision plan'**
  String get familyQuizSharedPlan;

  /// No description provided for @familyQuizSharedPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'{breedName} is your {percentage}% family match. See the trade-offs and first-year plan built for {participants} people.'**
  String familyQuizSharedPlanDescription(
    Object breedName,
    int percentage,
    int participants,
  );

  /// No description provided for @familyQuizPreviewPlan.
  ///
  /// In en, this message translates to:
  /// **'Preview family plan'**
  String get familyQuizPreviewPlan;

  /// No description provided for @familyQuizConflictSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family differs on {count, plural, =1{1 preference} other{{count} preferences}}'**
  String familyQuizConflictSummaryTitle(int count);

  /// No description provided for @familyQuizConflictSummaryDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep {count, plural, =1{this difference} other{these differences}} in mind while reviewing the match list below. The full list is at the bottom of the page.'**
  String familyQuizConflictSummaryDescription(int count);

  /// No description provided for @breedDetailsRemovedSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from your profile'**
  String get breedDetailsRemovedSaved;

  /// No description provided for @breedDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your profile'**
  String get breedDetailsSaved;

  /// No description provided for @breedDetailsAddMyDog.
  ///
  /// In en, this message translates to:
  /// **'Add as My Dog'**
  String get breedDetailsAddMyDog;

  /// No description provided for @breedDetailsRemoveSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get breedDetailsRemoveSaved;

  /// No description provided for @breedDetailsSaveBreed.
  ///
  /// In en, this message translates to:
  /// **'Save breed'**
  String get breedDetailsSaveBreed;

  /// No description provided for @breedDetailsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get breedDetailsClose;

  /// No description provided for @breedDetailsActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get breedDetailsActions;

  /// No description provided for @breedDetailsShareResult.
  ///
  /// In en, this message translates to:
  /// **'Share result'**
  String get breedDetailsShareResult;

  /// No description provided for @breedReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate report'**
  String get breedReportFailed;

  /// No description provided for @breedReportAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI-powered report'**
  String get breedReportAiTitle;

  /// No description provided for @breedReportAiDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a decision plan with adoption questions, training priorities, a first-30-days checklist and health and cost planning prompts. No unverified price or disease estimates.'**
  String get breedReportAiDescription;

  /// No description provided for @breedReportGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate report'**
  String get breedReportGenerate;

  /// No description provided for @breedReportPremiumFeature.
  ///
  /// In en, this message translates to:
  /// **'Premium feature'**
  String get breedReportPremiumFeature;

  /// No description provided for @breedReportReady.
  ///
  /// In en, this message translates to:
  /// **'Report ready'**
  String get breedReportReady;

  /// No description provided for @breedReportReadyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your plan for {breedName} is ready. Review your first-30-days checklist, training priorities and planning questions.'**
  String breedReportReadyDescription(Object breedName);

  /// No description provided for @breedReportViewFull.
  ///
  /// In en, this message translates to:
  /// **'View full report'**
  String get breedReportViewFull;

  /// No description provided for @breedReportUnlocked.
  ///
  /// In en, this message translates to:
  /// **'UNLOCKED'**
  String get breedReportUnlocked;

  /// No description provided for @breedReportChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get breedReportChecking;

  /// No description provided for @affiliateOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the store link.'**
  String get affiliateOpenFailed;

  /// No description provided for @historyQuizDeleted.
  ///
  /// In en, this message translates to:
  /// **'Quiz result deleted'**
  String get historyQuizDeleted;

  /// No description provided for @historyUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get historyUndo;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Dogopedia'**
  String get exploreTitle;

  /// No description provided for @exploreCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get exploreCompare;

  /// No description provided for @exploreCancelComparison.
  ///
  /// In en, this message translates to:
  /// **'Cancel ({count}/2)'**
  String exploreCancelComparison(int count);

  /// No description provided for @exploreSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search breeds…'**
  String get exploreSearchHint;

  /// No description provided for @exploreClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get exploreClearSearch;

  /// No description provided for @exploreFilterBreeds.
  ///
  /// In en, this message translates to:
  /// **'Filter breeds'**
  String get exploreFilterBreeds;

  /// No description provided for @exploreQuickPicks.
  ///
  /// In en, this message translates to:
  /// **'Quick picks'**
  String get exploreQuickPicks;

  /// No description provided for @exploreEnergyLevel.
  ///
  /// In en, this message translates to:
  /// **'Energy level'**
  String get exploreEnergyLevel;

  /// No description provided for @exploreAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get exploreAny;

  /// No description provided for @exploreEnergyUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {value}/5'**
  String exploreEnergyUpTo(int value);

  /// No description provided for @exploreSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get exploreSortBy;

  /// No description provided for @exploreClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get exploreClearFilters;

  /// No description provided for @exploreShowResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get exploreShowResults;

  /// No description provided for @exploreSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get exploreSize;

  /// No description provided for @exploreSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get exploreSizeSmall;

  /// No description provided for @exploreSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get exploreSizeMedium;

  /// No description provided for @exploreSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get exploreSizeLarge;

  /// No description provided for @exploreQuickApartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment-friendly'**
  String get exploreQuickApartment;

  /// No description provided for @exploreQuickKids.
  ///
  /// In en, this message translates to:
  /// **'Good with kids'**
  String get exploreQuickKids;

  /// No description provided for @exploreQuickQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quieter'**
  String get exploreQuickQuiet;

  /// No description provided for @exploreQuickLowGrooming.
  ///
  /// In en, this message translates to:
  /// **'Low grooming'**
  String get exploreQuickLowGrooming;

  /// No description provided for @exploreQuickEasyTraining.
  ///
  /// In en, this message translates to:
  /// **'Easy to train'**
  String get exploreQuickEasyTraining;

  /// No description provided for @exploreQuickWarmWeather.
  ///
  /// In en, this message translates to:
  /// **'Warm weather'**
  String get exploreQuickWarmWeather;

  /// No description provided for @exploreQuickColdWeather.
  ///
  /// In en, this message translates to:
  /// **'Cold weather'**
  String get exploreQuickColdWeather;

  /// No description provided for @exploreSortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get exploreSortAlphabetical;

  /// No description provided for @exploreSortBeginnerFriendly.
  ///
  /// In en, this message translates to:
  /// **'Beginner-friendly'**
  String get exploreSortBeginnerFriendly;

  /// No description provided for @exploreFilterSize.
  ///
  /// In en, this message translates to:
  /// **'{size} size'**
  String exploreFilterSize(Object size);

  /// No description provided for @exploreFilterEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy up to {value}/5'**
  String exploreFilterEnergy(int value);

  /// No description provided for @exploreFilterSort.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String exploreFilterSort(Object sort);

  /// No description provided for @exploreSearchCriterion.
  ///
  /// In en, this message translates to:
  /// **'Search: “{query}”'**
  String exploreSearchCriterion(Object query);

  /// No description provided for @exploreSelectTwo.
  ///
  /// In en, this message translates to:
  /// **'Select two breeds to compare.'**
  String get exploreSelectTwo;

  /// No description provided for @exploreSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 2 breeds selected.'**
  String exploreSelectedCount(int count);

  /// No description provided for @exploreShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing: {summary}'**
  String exploreShowing(Object summary);

  /// No description provided for @exploreSavedBreed.
  ///
  /// In en, this message translates to:
  /// **'Saved breed'**
  String get exploreSavedBreed;

  /// No description provided for @exploreTraitLowEnergy.
  ///
  /// In en, this message translates to:
  /// **'Low energy'**
  String get exploreTraitLowEnergy;

  /// No description provided for @exploreTraitModerateEnergy.
  ///
  /// In en, this message translates to:
  /// **'Moderate energy'**
  String get exploreTraitModerateEnergy;

  /// No description provided for @exploreTraitHighEnergy.
  ///
  /// In en, this message translates to:
  /// **'High energy'**
  String get exploreTraitHighEnergy;

  /// No description provided for @exploreTraitFamilyFriendly.
  ///
  /// In en, this message translates to:
  /// **'Family-friendly'**
  String get exploreTraitFamilyFriendly;

  /// No description provided for @exploreTraitIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent'**
  String get exploreTraitIndependent;

  /// No description provided for @exploreReportUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Report unlocked'**
  String get exploreReportUnlocked;

  /// No description provided for @exploreQuizMatches.
  ///
  /// In en, this message translates to:
  /// **'Your quiz matches'**
  String get exploreQuizMatches;

  /// No description provided for @exploreFromLatestQuiz.
  ///
  /// In en, this message translates to:
  /// **'From your latest quiz'**
  String get exploreFromLatestQuiz;

  /// No description provided for @exploreRecentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get exploreRecentlyViewed;

  /// No description provided for @exploreViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get exploreViewDetails;

  /// No description provided for @exploreSavedBreeds.
  ///
  /// In en, this message translates to:
  /// **'Saved breeds'**
  String get exploreSavedBreeds;

  /// No description provided for @exploreSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get exploreSaved;

  /// No description provided for @exploreNoResults.
  ///
  /// In en, this message translates to:
  /// **'No breeds match these filters'**
  String get exploreNoResults;

  /// No description provided for @exploreNoResultsDescription.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or broaden your filters.'**
  String get exploreNoResultsDescription;

  /// No description provided for @exploreClearSearchAndFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get exploreClearSearchAndFilters;

  /// No description provided for @exploreLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t load breeds'**
  String get exploreLoadFailed;

  /// No description provided for @exploreLoadFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get exploreLoadFailedDescription;

  /// No description provided for @exploreCompareNow.
  ///
  /// In en, this message translates to:
  /// **'Compare now'**
  String get exploreCompareNow;

  /// No description provided for @comparisonAiReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI decision report'**
  String get comparisonAiReportTitle;

  /// No description provided for @comparisonAiReportDescription.
  ///
  /// In en, this message translates to:
  /// **'See the practical trade-offs between {breedA} and {breedB}, plus which lifestyle each breed suits best.'**
  String comparisonAiReportDescription(Object breedA, Object breedB);

  /// No description provided for @comparisonOneCredit.
  ///
  /// In en, this message translates to:
  /// **'One credit unlocks this comparison. No subscription.'**
  String get comparisonOneCredit;

  /// No description provided for @comparisonUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock AI comparison'**
  String get comparisonUnlock;

  /// No description provided for @comparisonUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Comparison unlocked'**
  String get comparisonUnlocked;

  /// No description provided for @comparisonUnlockedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your expert side-by-side verdict is ready whenever you need it.'**
  String get comparisonUnlockedDescription;

  /// No description provided for @comparisonViewFull.
  ///
  /// In en, this message translates to:
  /// **'View full comparison'**
  String get comparisonViewFull;

  /// No description provided for @comparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get comparisonTitle;

  /// No description provided for @comparisonChangeBreeds.
  ///
  /// In en, this message translates to:
  /// **'Change breeds'**
  String get comparisonChangeBreeds;

  /// No description provided for @comparisonEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy level'**
  String get comparisonEnergy;

  /// No description provided for @comparisonSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get comparisonSize;

  /// No description provided for @comparisonTrainability.
  ///
  /// In en, this message translates to:
  /// **'Trainability'**
  String get comparisonTrainability;

  /// No description provided for @comparisonKids.
  ///
  /// In en, this message translates to:
  /// **'Good with kids'**
  String get comparisonKids;

  /// No description provided for @comparisonBarking.
  ///
  /// In en, this message translates to:
  /// **'Barking'**
  String get comparisonBarking;

  /// No description provided for @comparisonGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get comparisonGrooming;

  /// No description provided for @comparisonWhatDiffersMost.
  ///
  /// In en, this message translates to:
  /// **'What differs most'**
  String get comparisonWhatDiffersMost;

  /// No description provided for @comparisonAlignedDescription.
  ///
  /// In en, this message translates to:
  /// **'Their key lifestyle scores are closely aligned. Use the AI verdict to explore the practical differences.'**
  String get comparisonAlignedDescription;

  /// No description provided for @adoptionNoDogs.
  ///
  /// In en, this message translates to:
  /// **'No dogs found'**
  String get adoptionNoDogs;

  /// No description provided for @adoptionNoDogsDescription.
  ///
  /// In en, this message translates to:
  /// **'We didn’t find any dogs matching your criteria.\nTry changing the filters.'**
  String get adoptionNoDogsDescription;

  /// No description provided for @adoptionClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get adoptionClearFilters;

  /// No description provided for @adoptionFilterBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed: {value}'**
  String adoptionFilterBreed(Object value);

  /// No description provided for @adoptionFilterCity.
  ///
  /// In en, this message translates to:
  /// **'City: {value}'**
  String adoptionFilterCity(Object value);

  /// No description provided for @adoptionFilterRegion.
  ///
  /// In en, this message translates to:
  /// **'Region: {value}'**
  String adoptionFilterRegion(Object value);

  /// No description provided for @adoptionFilterSize.
  ///
  /// In en, this message translates to:
  /// **'Size: {value}'**
  String adoptionFilterSize(Object value);

  /// No description provided for @adoptionFilterMaxAge.
  ///
  /// In en, this message translates to:
  /// **'Max age: {years} years'**
  String adoptionFilterMaxAge(int years);

  /// No description provided for @comparisonSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar'**
  String get comparisonSimilar;

  /// No description provided for @comparisonMoreEnergetic.
  ///
  /// In en, this message translates to:
  /// **'More energetic'**
  String get comparisonMoreEnergetic;

  /// No description provided for @comparisonCalmer.
  ///
  /// In en, this message translates to:
  /// **'Calmer'**
  String get comparisonCalmer;

  /// No description provided for @comparisonLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get comparisonLarger;

  /// No description provided for @comparisonMoreCompact.
  ///
  /// In en, this message translates to:
  /// **'More compact'**
  String get comparisonMoreCompact;

  /// No description provided for @comparisonEasierToTrain.
  ///
  /// In en, this message translates to:
  /// **'Easier to train'**
  String get comparisonEasierToTrain;

  /// No description provided for @comparisonMoreIndependent.
  ///
  /// In en, this message translates to:
  /// **'More independent'**
  String get comparisonMoreIndependent;

  /// No description provided for @comparisonMoreChildFriendly.
  ///
  /// In en, this message translates to:
  /// **'More child-friendly'**
  String get comparisonMoreChildFriendly;

  /// No description provided for @comparisonLessChildFocused.
  ///
  /// In en, this message translates to:
  /// **'Less child-focused'**
  String get comparisonLessChildFocused;

  /// No description provided for @comparisonMoreVocal.
  ///
  /// In en, this message translates to:
  /// **'More vocal'**
  String get comparisonMoreVocal;

  /// No description provided for @comparisonQuieter.
  ///
  /// In en, this message translates to:
  /// **'Quieter'**
  String get comparisonQuieter;

  /// No description provided for @comparisonMoreGrooming.
  ///
  /// In en, this message translates to:
  /// **'More grooming'**
  String get comparisonMoreGrooming;

  /// No description provided for @comparisonLowerMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Lower maintenance'**
  String get comparisonLowerMaintenance;

  /// No description provided for @adoptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Adopt a dog'**
  String get adoptionTitle;

  /// No description provided for @adoptionFilterDogs.
  ///
  /// In en, this message translates to:
  /// **'Filter dogs'**
  String get adoptionFilterDogs;

  /// No description provided for @adoptionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get adoptionLocation;

  /// No description provided for @adoptionCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get adoptionCity;

  /// No description provided for @adoptionRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get adoptionRegion;

  /// No description provided for @adoptionSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get adoptionSize;

  /// No description provided for @adoptionMaxAgeYears.
  ///
  /// In en, this message translates to:
  /// **'Maximum age (years)'**
  String get adoptionMaxAgeYears;

  /// No description provided for @adoptionAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get adoptionAny;

  /// No description provided for @adoptionClearAgeLimit.
  ///
  /// In en, this message translates to:
  /// **'Clear age limit'**
  String get adoptionClearAgeLimit;

  /// No description provided for @adoptionTemperament.
  ///
  /// In en, this message translates to:
  /// **'Temperament'**
  String get adoptionTemperament;

  /// No description provided for @adoptionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get adoptionReset;

  /// No description provided for @adoptionApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get adoptionApplyFilters;

  /// No description provided for @adoptionSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get adoptionSizeSmall;

  /// No description provided for @adoptionSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get adoptionSizeMedium;

  /// No description provided for @adoptionSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get adoptionSizeLarge;

  /// No description provided for @adoptionSizeGiant.
  ///
  /// In en, this message translates to:
  /// **'Giant'**
  String get adoptionSizeGiant;

  /// No description provided for @adoptionSexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get adoptionSexMale;

  /// No description provided for @adoptionSexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get adoptionSexFemale;

  /// No description provided for @adoptionSexUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adoptionSexUnknown;

  /// No description provided for @adoptionStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get adoptionStatusAvailable;

  /// No description provided for @adoptionStatusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get adoptionStatusReserved;

  /// No description provided for @adoptionStatusAdopted.
  ///
  /// In en, this message translates to:
  /// **'Adopted'**
  String get adoptionStatusAdopted;

  /// No description provided for @adoptionStatusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get adoptionStatusHidden;

  /// No description provided for @adoptionTemperamentFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get adoptionTemperamentFriendly;

  /// No description provided for @adoptionTemperamentCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get adoptionTemperamentCalm;

  /// No description provided for @adoptionTemperamentPlayful.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get adoptionTemperamentPlayful;

  /// No description provided for @adoptionTemperamentIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent'**
  String get adoptionTemperamentIndependent;

  /// No description provided for @adoptionTemperamentProtective.
  ///
  /// In en, this message translates to:
  /// **'Protective'**
  String get adoptionTemperamentProtective;

  /// No description provided for @adoptionTemperamentEnergetic.
  ///
  /// In en, this message translates to:
  /// **'Energetic'**
  String get adoptionTemperamentEnergetic;

  /// No description provided for @adoptionShelter.
  ///
  /// In en, this message translates to:
  /// **'Shelter'**
  String get adoptionShelter;

  /// No description provided for @adoptionAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get adoptionAge;

  /// No description provided for @adoptionAgeValue.
  ///
  /// In en, this message translates to:
  /// **'{years} years, {months} months'**
  String adoptionAgeValue(int years, int months);

  /// No description provided for @adoptionGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get adoptionGender;

  /// No description provided for @adoptionBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get adoptionBreed;

  /// No description provided for @adoptionDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get adoptionDescription;

  /// No description provided for @adoptionHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get adoptionHealth;

  /// No description provided for @adoptionContactShelter.
  ///
  /// In en, this message translates to:
  /// **'Contact the shelter'**
  String get adoptionContactShelter;

  /// No description provided for @premiumUnlocked.
  ///
  /// In en, this message translates to:
  /// **'My Dogs Premium unlocked! 🎉'**
  String get premiumUnlocked;

  /// No description provided for @premiumPurchasePending.
  ///
  /// In en, this message translates to:
  /// **'Purchase confirmed. Premium access is syncing. Try Restore purchases if it does not appear soon.'**
  String get premiumPurchasePending;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock My Dogs Premium'**
  String get premiumTitle;

  /// No description provided for @premiumTitleWithDog.
  ///
  /// In en, this message translates to:
  /// **'Unlock {dogName}’s next step'**
  String premiumTitleWithDog(Object dogName);

  /// No description provided for @premiumDescription.
  ///
  /// In en, this message translates to:
  /// **'Build your dog’s routine with full access to plans, profiles, and progress.'**
  String get premiumDescription;

  /// No description provided for @premiumDescriptionWithDog.
  ///
  /// In en, this message translates to:
  /// **'Keep {dogName} moving with “{planTitle}” and every plan that follows.'**
  String premiumDescriptionWithDog(Object dogName, Object planTitle);

  /// No description provided for @premiumBenefitProfiles.
  ///
  /// In en, this message translates to:
  /// **'Unlimited dog profiles'**
  String get premiumBenefitProfiles;

  /// No description provided for @premiumBenefitPlans.
  ///
  /// In en, this message translates to:
  /// **'All training plans unlocked'**
  String get premiumBenefitPlans;

  /// No description provided for @premiumBenefitProgress.
  ///
  /// In en, this message translates to:
  /// **'Full progress and insights'**
  String get premiumBenefitProgress;

  /// No description provided for @premiumOfferingsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not load subscription options. Please check your connection and try again.'**
  String get premiumOfferingsUnavailable;

  /// No description provided for @premiumMonthly.
  ///
  /// In en, this message translates to:
  /// **'📅 Monthly'**
  String get premiumMonthly;

  /// No description provided for @premiumMonthlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Flexible monthly access'**
  String get premiumMonthlySubtitle;

  /// No description provided for @premiumYearly.
  ///
  /// In en, this message translates to:
  /// **'🏆 Yearly'**
  String get premiumYearly;

  /// No description provided for @premiumYearlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best value for long-term progress'**
  String get premiumYearlySubtitle;

  /// No description provided for @premiumSelectPlan.
  ///
  /// In en, this message translates to:
  /// **'Select a plan'**
  String get premiumSelectPlan;

  /// No description provided for @premiumRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestorePurchases;

  /// No description provided for @premiumLoadingPlans.
  ///
  /// In en, this message translates to:
  /// **'Loading plans…'**
  String get premiumLoadingPlans;

  /// No description provided for @premiumRenewalDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewable. Cancel anytime in App Store settings.'**
  String get premiumRenewalDisclosure;

  /// No description provided for @premiumAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get premiumAnd;

  /// No description provided for @premiumMonthlySubscription.
  ///
  /// In en, this message translates to:
  /// **'monthly subscription'**
  String get premiumMonthlySubscription;

  /// No description provided for @premiumYearlySubscription.
  ///
  /// In en, this message translates to:
  /// **'yearly subscription'**
  String get premiumYearlySubscription;

  /// No description provided for @premiumContinueWithSubscription.
  ///
  /// In en, this message translates to:
  /// **'Continue with {cadence} · {price}'**
  String premiumContinueWithSubscription(Object cadence, Object price);

  /// No description provided for @historyBreedReports.
  ///
  /// In en, this message translates to:
  /// **'Breed reports'**
  String get historyBreedReports;

  /// No description provided for @historyComparisonReports.
  ///
  /// In en, this message translates to:
  /// **'Comparison reports'**
  String get historyComparisonReports;

  /// No description provided for @historyReportsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reports'**
  String get historyReportsLoadFailed;

  /// No description provided for @historyNoReports.
  ///
  /// In en, this message translates to:
  /// **'No reports unlocked yet'**
  String get historyNoReports;

  /// No description provided for @historyRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get historyRefresh;

  /// No description provided for @historySavedOn.
  ///
  /// In en, this message translates to:
  /// **'Saved on {date}'**
  String historySavedOn(Object date);

  /// No description provided for @historyMatch.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% match'**
  String historyMatch(int percentage);

  /// No description provided for @historyShareResult.
  ///
  /// In en, this message translates to:
  /// **'Share result'**
  String get historyShareResult;

  /// No description provided for @historyViewAiReport.
  ///
  /// In en, this message translates to:
  /// **'View AI report'**
  String get historyViewAiReport;

  /// No description provided for @historyUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked: {date}'**
  String historyUnlocked(Object date);

  /// No description provided for @historyNoFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get historyNoFavorites;

  /// No description provided for @historyNoFavoritesDescription.
  ///
  /// In en, this message translates to:
  /// **'Take the quiz to find your soulmutt!'**
  String get historyNoFavoritesDescription;

  /// No description provided for @historyExploreBreeds.
  ///
  /// In en, this message translates to:
  /// **'Explore breeds'**
  String get historyExploreBreeds;

  /// No description provided for @historyBreedRemoved.
  ///
  /// In en, this message translates to:
  /// **'{breedName} removed'**
  String historyBreedRemoved(Object breedName);

  /// No description provided for @familyQuizSessionCodeValue.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String familyQuizSessionCodeValue(Object code);

  /// No description provided for @familyQuizActiveSessionSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}} · {role}'**
  String familyQuizActiveSessionSummary(int count, Object role);

  /// No description provided for @familyQuizExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String familyQuizExpiresAt(Object date);

  /// No description provided for @familyQuizContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue your Family Quiz'**
  String get familyQuizContinue;

  /// No description provided for @familyQuizPastSessionSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}} · Finished {date}'**
  String familyQuizPastSessionSummary(int count, Object date);

  /// No description provided for @familyQuizViewResults.
  ///
  /// In en, this message translates to:
  /// **'View results'**
  String get familyQuizViewResults;

  /// No description provided for @quizHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You have no quiz history yet'**
  String get quizHistoryEmptyTitle;

  /// No description provided for @quizHistoryEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Take some quizzes to see your history here!'**
  String get quizHistoryEmptyDescription;

  /// No description provided for @quizHistoryStartQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start Quiz'**
  String get quizHistoryStartQuiz;

  /// No description provided for @quizHistoryResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz Results'**
  String get quizHistoryResultsTitle;

  /// No description provided for @addDogTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get addDogTakePhoto;

  /// No description provided for @addDogChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get addDogChoosePhoto;

  /// No description provided for @addDogMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String addDogMinutes(int minutes);

  /// No description provided for @trainingFreePlanCompleted.
  ///
  /// In en, this message translates to:
  /// **'{dogName} completed the free 7-day plan! 🎉'**
  String trainingFreePlanCompleted(Object dogName);

  /// No description provided for @trainingKeepMomentum.
  ///
  /// In en, this message translates to:
  /// **'Keep the momentum with {planTitle}.'**
  String trainingKeepMomentum(Object planTitle);

  /// No description provided for @trainingUnlockNextPlan.
  ///
  /// In en, this message translates to:
  /// **'Unlock the next plan'**
  String get trainingUnlockNextPlan;

  /// No description provided for @trainingRoutinesToPreview.
  ///
  /// In en, this message translates to:
  /// **'Routines to preview'**
  String get trainingRoutinesToPreview;

  /// No description provided for @trainingMorePlans.
  ///
  /// In en, this message translates to:
  /// **'More plans'**
  String get trainingMorePlans;

  /// No description provided for @trainingMorePlansToExplore.
  ///
  /// In en, this message translates to:
  /// **'More plans to explore'**
  String get trainingMorePlansToExplore;

  /// No description provided for @changelogTitle.
  ///
  /// In en, this message translates to:
  /// **'What’s New'**
  String get changelogTitle;

  /// No description provided for @changelogLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load changelog.'**
  String get changelogLoadFailed;

  /// No description provided for @trainingPlanningProfile.
  ///
  /// In en, this message translates to:
  /// **'Planning profile'**
  String get trainingPlanningProfile;

  /// No description provided for @trainingPlanningProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore the routine this breed may need before you bring them home.'**
  String get trainingPlanningProfileDescription;

  /// No description provided for @trainingBreedAge.
  ///
  /// In en, this message translates to:
  /// **'{breedName} · {age} years old'**
  String trainingBreedAge(Object breedName, int age);

  /// No description provided for @trainingStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get trainingStreak;

  /// No description provided for @trainingSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get trainingSessions;

  /// No description provided for @trainingProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get trainingProgress;

  /// No description provided for @trainingAgeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Age unknown'**
  String get trainingAgeUnknown;

  /// No description provided for @breedDetailsDefaultDescription.
  ///
  /// In en, this message translates to:
  /// **'A wonderful companion waiting for the right owner.'**
  String get breedDetailsDefaultDescription;

  /// No description provided for @historyCompatibility.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% COMPATIBILITY'**
  String historyCompatibility(Object percentage);

  /// No description provided for @historyQuizHistory.
  ///
  /// In en, this message translates to:
  /// **'Quiz history'**
  String get historyQuizHistory;

  /// No description provided for @historyBreeds.
  ///
  /// In en, this message translates to:
  /// **'Breeds'**
  String get historyBreeds;

  /// No description provided for @historyReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get historyReports;

  /// No description provided for @familyQuizActiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Your active sessions'**
  String get familyQuizActiveSessions;

  /// No description provided for @familyQuizActiveSessionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load active sessions.'**
  String get familyQuizActiveSessionsLoadFailed;

  /// No description provided for @familyQuizActiveSessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your active family sessions will appear here once you create or join one while signed in.'**
  String get familyQuizActiveSessionsEmpty;

  /// No description provided for @familyQuizPastSessions.
  ///
  /// In en, this message translates to:
  /// **'Past family quizzes'**
  String get familyQuizPastSessions;

  /// No description provided for @familyQuizPastSessionsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load past family quizzes.'**
  String get familyQuizPastSessionsLoadFailed;

  /// No description provided for @familyQuizPastSessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your completed family quizzes will appear here once your first session is finished.'**
  String get familyQuizPastSessionsEmpty;

  /// No description provided for @familyQuizStatusLobby.
  ///
  /// In en, this message translates to:
  /// **'Lobby'**
  String get familyQuizStatusLobby;

  /// No description provided for @familyQuizStatusAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing'**
  String get familyQuizStatusAnalyzing;

  /// No description provided for @familyQuizStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get familyQuizStatusExpired;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateDescription.
  ///
  /// In en, this message translates to:
  /// **'To continue using Dogality, please update to the latest version. This update includes critical fixes and improvements.'**
  String get forceUpdateDescription;

  /// No description provided for @forceUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'UPDATE NOW'**
  String get forceUpdateNow;

  /// No description provided for @myDogsExploreRoutine.
  ///
  /// In en, this message translates to:
  /// **'Explore the training routine this breed needs'**
  String get myDogsExploreRoutine;

  /// No description provided for @myDogsSetFirstFocus.
  ///
  /// In en, this message translates to:
  /// **'Choose your first training focus'**
  String get myDogsSetFirstFocus;

  /// No description provided for @myDogsTodayFocus.
  ///
  /// In en, this message translates to:
  /// **'Today: {focus} · continue'**
  String myDogsTodayFocus(Object focus);

  /// No description provided for @myDogsConsideringBreed.
  ///
  /// In en, this message translates to:
  /// **'Considering · {breedName}'**
  String myDogsConsideringBreed(Object breedName);

  /// No description provided for @myDogsTrainingPlan.
  ///
  /// In en, this message translates to:
  /// **'Your training plan'**
  String get myDogsTrainingPlan;

  /// No description provided for @trainingExploreFocus.
  ///
  /// In en, this message translates to:
  /// **'Explore: {focus}'**
  String trainingExploreFocus(Object focus);

  /// No description provided for @trainingDogSevenDayPlan.
  ///
  /// In en, this message translates to:
  /// **'{dogName}’s 7-day plan: {focus}'**
  String trainingDogSevenDayPlan(Object dogName, Object focus);

  /// No description provided for @trainingBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get trainingBadges;

  /// No description provided for @trainingBadgeFirstStep.
  ///
  /// In en, this message translates to:
  /// **'First step'**
  String get trainingBadgeFirstStep;

  /// No description provided for @trainingBadgeFirstStepDescription.
  ///
  /// In en, this message translates to:
  /// **'Completed first session'**
  String get trainingBadgeFirstStepDescription;

  /// No description provided for @trainingBadgeOnFire.
  ///
  /// In en, this message translates to:
  /// **'On fire'**
  String get trainingBadgeOnFire;

  /// No description provided for @trainingBadgeOnFireDescription.
  ///
  /// In en, this message translates to:
  /// **'3-day streak'**
  String get trainingBadgeOnFireDescription;

  /// No description provided for @trainingBadgeGettingGood.
  ///
  /// In en, this message translates to:
  /// **'Getting good'**
  String get trainingBadgeGettingGood;

  /// No description provided for @trainingBadgeGettingGoodDescription.
  ///
  /// In en, this message translates to:
  /// **'10 sessions done'**
  String get trainingBadgeGettingGoodDescription;

  /// No description provided for @trainingBadgePerfectWeek.
  ///
  /// In en, this message translates to:
  /// **'Perfect week'**
  String get trainingBadgePerfectWeek;

  /// No description provided for @trainingBadgePerfectWeekDescription.
  ///
  /// In en, this message translates to:
  /// **'7-day streak'**
  String get trainingBadgePerfectWeekDescription;

  /// No description provided for @trainingBadgeFocusedPup.
  ///
  /// In en, this message translates to:
  /// **'Focused pup'**
  String get trainingBadgeFocusedPup;

  /// No description provided for @trainingBadgeFocusedPupDescription.
  ///
  /// In en, this message translates to:
  /// **'Score reached 50+'**
  String get trainingBadgeFocusedPupDescription;

  /// No description provided for @historyQuizResultUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This quiz result is no longer available.'**
  String get historyQuizResultUnavailable;

  /// No description provided for @historyNextForTopMatch.
  ///
  /// In en, this message translates to:
  /// **'NEXT FOR YOUR #1 MATCH · {breedName}'**
  String historyNextForTopMatch(Object breedName);

  /// No description provided for @historyPlanReady.
  ///
  /// In en, this message translates to:
  /// **'Your decision plan is ready'**
  String get historyPlanReady;

  /// No description provided for @historyPlanForBreed.
  ///
  /// In en, this message translates to:
  /// **'Your decision plan for {breedName}'**
  String historyPlanForBreed(Object breedName);

  /// No description provided for @historyPlanRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh your decision plan'**
  String get historyPlanRefresh;

  /// No description provided for @historyPlanReadyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your saved plan for {breedName} is ready whenever you need it.'**
  String historyPlanReadyDescription(Object breedName);

  /// No description provided for @historyPlanPreviewDescription.
  ///
  /// In en, this message translates to:
  /// **'Review why {breedName} may fit your quiz, then unlock adoption questions, a first-30-days checklist and health and cost planning prompts.'**
  String historyPlanPreviewDescription(Object breedName);

  /// No description provided for @historyPlanOlderDescription.
  ///
  /// In en, this message translates to:
  /// **'This older result does not include the answers needed for a tailored plan. Take a fresh quiz to update your recommendation.'**
  String get historyPlanOlderDescription;

  /// No description provided for @historyCheckingPlan.
  ///
  /// In en, this message translates to:
  /// **'Checking your plan…'**
  String get historyCheckingPlan;

  /// No description provided for @historyViewUnlockedPlan.
  ///
  /// In en, this message translates to:
  /// **'View your unlocked plan'**
  String get historyViewUnlockedPlan;

  /// No description provided for @historyPreviewBreedPlan.
  ///
  /// In en, this message translates to:
  /// **'Preview {breedName}’s plan'**
  String historyPreviewBreedPlan(Object breedName);

  /// No description provided for @historyRetakeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Retake your quiz'**
  String get historyRetakeQuiz;

  /// No description provided for @historyCompareTopTwoTitle.
  ///
  /// In en, this message translates to:
  /// **'Deciding between your top two?'**
  String get historyCompareTopTwoTitle;

  /// No description provided for @historyCompareTopTwoDescription.
  ///
  /// In en, this message translates to:
  /// **'{firstBreed} ({firstPercentage}%) and {secondBreed} ({secondPercentage}%) are close matches. See the lifestyle trade-offs side by side.'**
  String historyCompareTopTwoDescription(
    Object firstBreed,
    int firstPercentage,
    Object secondBreed,
    int secondPercentage,
  );

  /// No description provided for @historyCompareTopTwoAction.
  ///
  /// In en, this message translates to:
  /// **'Compare your top matches'**
  String get historyCompareTopTwoAction;

  /// No description provided for @historyFamilyQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Deciding with someone else?'**
  String get historyFamilyQuizTitle;

  /// No description provided for @historyFamilyQuizDescription.
  ///
  /// In en, this message translates to:
  /// **'Invite your household to answer separately and find one shared match together.'**
  String get historyFamilyQuizDescription;

  /// No description provided for @historyFamilyQuizAction.
  ///
  /// In en, this message translates to:
  /// **'Start a Family Quiz'**
  String get historyFamilyQuizAction;

  /// No description provided for @paywallTermsConnector.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get paywallTermsConnector;

  /// No description provided for @paywallDecisionSavings.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} ({percentage}%) vs 5 Starter Packs'**
  String paywallDecisionSavings(Object amount, int percentage);

  /// No description provided for @affiliateLargeFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Best Food for Large Breeds'**
  String get affiliateLargeFoodTitle;

  /// No description provided for @affiliateSmallFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition for Small Dogs'**
  String get affiliateSmallFoodTitle;

  /// No description provided for @affiliateLargeFoodDescription.
  ///
  /// In en, this message translates to:
  /// **'Vet-recommended formula with joint support.'**
  String get affiliateLargeFoodDescription;

  /// No description provided for @affiliateSmallFoodDescription.
  ///
  /// In en, this message translates to:
  /// **'Vet-recommended formula for an active metabolism.'**
  String get affiliateSmallFoodDescription;

  /// No description provided for @affiliateCheckPrice.
  ///
  /// In en, this message translates to:
  /// **'Check price on Amazon'**
  String get affiliateCheckPrice;

  /// No description provided for @affiliateActiveToysTitle.
  ///
  /// In en, this message translates to:
  /// **'Durable Toys for Active Dogs'**
  String get affiliateActiveToysTitle;

  /// No description provided for @affiliateCozyBedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cozy Beds for Napping'**
  String get affiliateCozyBedsTitle;

  /// No description provided for @affiliateActiveToysDescription.
  ///
  /// In en, this message translates to:
  /// **'Use that extra energy well.'**
  String get affiliateActiveToysDescription;

  /// No description provided for @affiliateCozyBedsDescription.
  ///
  /// In en, this message translates to:
  /// **'A comfortable spot to rest.'**
  String get affiliateCozyBedsDescription;

  /// No description provided for @affiliateViewBestSellers.
  ///
  /// In en, this message translates to:
  /// **'View best sellers'**
  String get affiliateViewBestSellers;

  /// No description provided for @breedDetailsPersonalityNeeds.
  ///
  /// In en, this message translates to:
  /// **'Personality & needs'**
  String get breedDetailsPersonalityNeeds;

  /// No description provided for @breedDetailsEssentialStarterPack.
  ///
  /// In en, this message translates to:
  /// **'Essential starter pack'**
  String get breedDetailsEssentialStarterPack;

  /// No description provided for @breedDetailsStarterPackDescription.
  ///
  /// In en, this message translates to:
  /// **'Recommended items for {breedName}’s specific needs.'**
  String breedDetailsStarterPackDescription(Object breedName);

  /// No description provided for @addDogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your dog'**
  String get addDogTitle;

  /// No description provided for @addDogEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit {dogName}'**
  String addDogEdit(Object dogName);

  /// No description provided for @addDogStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of 2'**
  String addDogStepProgress(int current);

  /// No description provided for @myDogsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get myDogsErrorTitle;

  /// No description provided for @authGuestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get authGuestAccount;

  /// No description provided for @authGuestAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'Link your account to save purchases and favourite breeds.'**
  String get authGuestAccountDescription;

  /// No description provided for @homeHero.
  ///
  /// In en, this message translates to:
  /// **'Don’t just adopt.\nFind your\nSoulMutt.'**
  String get homeHero;

  /// No description provided for @homeDescription.
  ///
  /// In en, this message translates to:
  /// **'The AI-powered personality test that matches a dog to your lifestyle, habits, and home.'**
  String get homeDescription;

  /// No description provided for @homeFindMatch.
  ///
  /// In en, this message translates to:
  /// **'Find my match — 2 min'**
  String get homeFindMatch;

  /// No description provided for @homeFamilyQuiz.
  ///
  /// In en, this message translates to:
  /// **'Taking the quiz together? Try Family Quiz'**
  String get homeFamilyQuiz;

  /// No description provided for @reportLoadingConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to AI intelligence…'**
  String get reportLoadingConnecting;

  /// No description provided for @reportLoadingHealth.
  ///
  /// In en, this message translates to:
  /// **'Reviewing breed health information…'**
  String get reportLoadingHealth;

  /// No description provided for @reportLoadingTraining.
  ///
  /// In en, this message translates to:
  /// **'Preparing training guidance…'**
  String get reportLoadingTraining;

  /// No description provided for @reportLoadingCosts.
  ///
  /// In en, this message translates to:
  /// **'Preparing cost-planning questions…'**
  String get reportLoadingCosts;

  /// No description provided for @reportLoadingInsights.
  ///
  /// In en, this message translates to:
  /// **'Creating personalised insights…'**
  String get reportLoadingInsights;

  /// No description provided for @reportLoadingFinalizing.
  ///
  /// In en, this message translates to:
  /// **'Finalising your decision plan…'**
  String get reportLoadingFinalizing;

  /// No description provided for @trainingConsideringBreed.
  ///
  /// In en, this message translates to:
  /// **'Considering {breedName}'**
  String trainingConsideringBreed(Object breedName);

  /// No description provided for @trainingAboutDog.
  ///
  /// In en, this message translates to:
  /// **'About {dogName}'**
  String trainingAboutDog(Object dogName);

  /// No description provided for @trainingExploreSevenDayRoutine.
  ///
  /// In en, this message translates to:
  /// **'Explore this breed’s 7-day routine'**
  String get trainingExploreSevenDayRoutine;

  /// No description provided for @trainingYourSevenDayPlan.
  ///
  /// In en, this message translates to:
  /// **'Your 7-day plan'**
  String get trainingYourSevenDayPlan;

  /// No description provided for @familyQuizSoloHostTitle.
  ///
  /// In en, this message translates to:
  /// **'You are the only participant so far.'**
  String get familyQuizSoloHostTitle;

  /// No description provided for @familyQuizSoloHostDescription.
  ///
  /// In en, this message translates to:
  /// **'Invite your family before starting if you want them included in the shared result. Session code: {sessionCode}'**
  String familyQuizSoloHostDescription(Object sessionCode);

  /// No description provided for @addDogBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Dog’s birth date'**
  String get addDogBirthDate;

  /// No description provided for @addDogSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not save this profile. Please try again.'**
  String get addDogSaveFailed;

  /// No description provided for @addDogSelectedBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Selected date of birth: {date}'**
  String addDogSelectedBirthDate(Object date);

  /// No description provided for @shareItsAMatch.
  ///
  /// In en, this message translates to:
  /// **'IT’S A MATCH!'**
  String get shareItsAMatch;

  /// No description provided for @shareFoundSoulMutt.
  ///
  /// In en, this message translates to:
  /// **'I found my\nSoulMutt.'**
  String get shareFoundSoulMutt;

  /// No description provided for @shareCompatibility.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% compatibility'**
  String shareCompatibility(int percentage);

  /// No description provided for @shareDogalityApp.
  ///
  /// In en, this message translates to:
  /// **'Dogality app'**
  String get shareDogalityApp;

  /// No description provided for @mailCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open your email app.'**
  String get mailCouldNotOpen;

  /// No description provided for @trainingLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String trainingLevel(int level);

  /// No description provided for @trainingLevelPup.
  ///
  /// In en, this message translates to:
  /// **'Pup'**
  String get trainingLevelPup;

  /// No description provided for @trainingLevelLearner.
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get trainingLevelLearner;

  /// No description provided for @trainingLevelGoodDog.
  ///
  /// In en, this message translates to:
  /// **'Good dog'**
  String get trainingLevelGoodDog;

  /// No description provided for @trainingLevelPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get trainingLevelPro;

  /// No description provided for @trainingLevelExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get trainingLevelExpert;

  /// No description provided for @trainingLevelChampion.
  ///
  /// In en, this message translates to:
  /// **'Champion'**
  String get trainingLevelChampion;

  /// No description provided for @familyAddendumUnlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not unlock the family plan. Please try again.'**
  String get familyAddendumUnlockFailed;

  /// No description provided for @authUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account was found for these details.'**
  String get authUserNotFound;

  /// No description provided for @authWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password is incorrect.'**
  String get authWrongPassword;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already uses this email address.'**
  String get authEmailInUse;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign in was cancelled.'**
  String get authSignInCancelled;

  /// No description provided for @imageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageUnavailable;

  /// No description provided for @shareBreedImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the breed poster to share. Please try again.'**
  String get shareBreedImageFailed;

  /// No description provided for @sharePosterBreedSpotlight.
  ///
  /// In en, this message translates to:
  /// **'Breed spotlight'**
  String get sharePosterBreedSpotlight;

  /// No description provided for @sharePosterFindYourMatch.
  ///
  /// In en, this message translates to:
  /// **'Find your SoulMutt'**
  String get sharePosterFindYourMatch;

  /// No description provided for @sharePosterBreedText.
  ///
  /// In en, this message translates to:
  /// **'Meet the {breedName} on Dogality. Which dog fits your life? {link} 🐾 #Dogality'**
  String sharePosterBreedText(Object breedName, Object link);

  /// No description provided for @myDogsMixedBreedProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'A general training profile for {dogName}.'**
  String myDogsMixedBreedProfileDescription(Object dogName);

  /// No description provided for @familyQuizParticipantRemoved.
  ///
  /// In en, this message translates to:
  /// **'The host removed you from this family session.'**
  String get familyQuizParticipantRemoved;

  /// No description provided for @familyQuizSessionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This family session was not found. Check the code and try again.'**
  String get familyQuizSessionNotFound;

  /// No description provided for @familyQuizJoiningClosed.
  ///
  /// In en, this message translates to:
  /// **'This family session has already started and can no longer be joined.'**
  String get familyQuizJoiningClosed;

  /// No description provided for @familyQuizAlreadyJoined.
  ///
  /// In en, this message translates to:
  /// **'You are already part of this family session.'**
  String get familyQuizAlreadyJoined;

  /// No description provided for @familyQuizAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this family session.'**
  String get familyQuizAccessDenied;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'We could not connect. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorContentPreparing.
  ///
  /// In en, this message translates to:
  /// **'This content is being prepared. Please try again shortly.'**
  String get errorContentPreparing;

  /// No description provided for @errorSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get errorSignInRequired;

  /// No description provided for @errorContentGeneration.
  ///
  /// In en, this message translates to:
  /// **'We could not prepare this content. Please try again.'**
  String get errorContentGeneration;

  /// No description provided for @shareFamilyQuizInvite.
  ///
  /// In en, this message translates to:
  /// **'Join our Dogality Family Quiz to find our best family dog match. Use code {sessionCode} or open: {inviteLink}'**
  String shareFamilyQuizInvite(Object sessionCode, Object inviteLink);

  /// No description provided for @shareBreedResultText.
  ///
  /// In en, this message translates to:
  /// **'I found my perfect dog match on Dogality! Discover yours: {link} 🐶 #SoulMutt #Dogality'**
  String shareBreedResultText(Object link);

  /// No description provided for @adoptionContactSubject.
  ///
  /// In en, this message translates to:
  /// **'Dogality: {dogName}'**
  String adoptionContactSubject(Object dogName);

  /// No description provided for @mailFeedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Feedback — Dogality app'**
  String get mailFeedbackSubject;

  /// No description provided for @trainingSavingProgress.
  ///
  /// In en, this message translates to:
  /// **'Saving your progress…'**
  String get trainingSavingProgress;

  /// No description provided for @trainingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t save your progress. Please try again.'**
  String get trainingSaveFailed;

  /// No description provided for @myDogsDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t delete this profile. Please try again.'**
  String get myDogsDeleteFailed;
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
      <String>['de', 'en', 'es', 'fr', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
