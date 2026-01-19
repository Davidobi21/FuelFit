import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_activity_selection_entity.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_gender_selection_entity.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_goal_selection_entity.dart';
import 'package:opennutritracker/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:opennutritracker/features/onboarding/presentation/onboarding_intro_page_body.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_birthday_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_goal_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_desired_weight_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_gender_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_final_overview_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_activity_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/highlight_button.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_height_weight_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_workout_frequency_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_weight_loss_speed_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_generate_plan_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_loading_page.dart';
import 'package:opennutritracker/features/onboarding/presentation/widgets/onboarding_save_progress_page.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late OnboardingBloc _onboardingBloc;
  final _introKey = GlobalKey<IntroductionScreenState>();

  final _pageDecoration = const PageDecoration(
      safeArea: 0, bodyAlignment: Alignment.topCenter, bodyFlex: 6);

  final _defaultImageWidget = null;

  bool _introPageButtonActive = false;
  bool _genderPageButtonActive = false;
  bool _birthdayPageButtonActive = false;
  bool _heightWeightPageButtonActive = false;
  bool _workoutFrequencyPageButtonActive = false;
  bool _thirdPageButtonActive = false;
  bool _fourthPageButtonActive = false;
  bool _desiredWeightPageButtonActive = false;
  bool _weightLossSpeedPageButtonActive = false;
  bool _overviewPageButtonActive = false;

  WorkoutFrequency? _selectedWorkoutFrequency;
  double? _selectedDesiredWeight;
  double? _selectedWeightLossSpeed;
  bool _shouldShowDesiredWeightPage = false;
  bool _shouldShowWeightLossSpeedPage = false;

  @override
  void initState() {
    _onboardingBloc = locator<OnboardingBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OnboardingBloc, OnboardingState>(
          bloc: _onboardingBloc,
          builder: (context, state) {
            if (state is OnboardingInitialState) {
              _onboardingBloc.add(LoadOnboardingEvent());
              return _getLoadingContent();
            } else if (state is OnboardingLoadingState) {
              return _getLoadingContent();
            } else if (state is OnboardingLoadedState) {
              return _getLoadedContent(context);
            }
            return _getLoadingContent();
          },
        ),
      ),
    );
  }

  Widget _getLoadingContent() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _getLoadedContent(BuildContext context) {
    return Stack(
      children: [
        IntroductionScreen(
            key: _introKey,
            scrollPhysics: const NeverScrollableScrollPhysics(),
            showBackButton: false,
            showNextButton: false,
            showDoneButton: false,
            isProgressTap: false,
            dotsFlex: 0,
            dotsDecorator: DotsDecorator(
              size: const Size(10.0, 10.0),
              color: Colors.grey[300]!,
              activeColor: Color(0xFF4CAF50),
              activeSize: const Size(22.0, 10.0),
              activeShape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(25.0)),
              ),
            ),
            onChange: onPageChanged,
            pages: _getPageViewModels()),
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () {
                _introKey.currentState?.previous();
              },
            ),
          ),
        ),
      ],
    );
  }

  List<PageViewModel> _getPageViewModels() => <PageViewModel>[
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingIntroPageBody(
              setPageContent: _setIntroPageData,
              onGetStarted: () => _scrollToPage(1),
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingGenderPage(
              setPageContent: _setGenderPageData,
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: () => _scrollToPage(2),
              buttonActive: _genderPageButtonActive,
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingBirthdayPage(
              setPageContent: _setBirthdayPageData,
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: () => _scrollToPage(3),
              buttonActive: _birthdayPageButtonActive,
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingHeightWeightPage(
              setButtonContent: _setHeightWeightPageData,
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: () => _scrollToPage(4),
              buttonActive: _heightWeightPageButtonActive,
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingWorkoutFrequencyPage(
              setPageContent: _setWorkoutFrequencyPageData,
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: () => _scrollToPage(5),
              buttonActive: _workoutFrequencyPageButtonActive,
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingActivityPage(
              setButtonContent: _setThirdPageButton,
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: () => _scrollToPage(6),
              buttonActive: _thirdPageButtonActive,
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingGoalPage(
              setButtonContent: _setFourthPageButton,
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: _handleGoalPageNext,
              buttonActive: _fourthPageButtonActive,
            )),
        if (_shouldShowDesiredWeightPage)
          PageViewModel(
              titleWidget: const SizedBox(),
              decoration: _pageDecoration,
              image: _defaultImageWidget,
              bodyWidget: OnboardingDesiredWeightPage(
                goal: _onboardingBloc.userSelection.goal!,
                currentWeight: _onboardingBloc.userSelection.weight ?? 70.0,
                isImperial: _onboardingBloc.userSelection.usesImperialUnits,
                setButtonContent: _setDesiredWeightPageData,
              ),
              footer: HighlightButton(
                buttonLabel: 'Continue',
                onButtonPressed: () => _scrollToPage(8),
                buttonActive: _desiredWeightPageButtonActive,
              )),
        if (_shouldShowWeightLossSpeedPage)
          PageViewModel(
              titleWidget: const SizedBox(),
              decoration: _pageDecoration,
              image: _defaultImageWidget,
              bodyWidget: OnboardingWeightLossSpeedPage(
                desiredWeightLoss: (_selectedDesiredWeight ?? 10.0),
                isImperial: _onboardingBloc.userSelection.usesImperialUnits,
                isGainingWeight: _onboardingBloc.userSelection.goal ==
                    UserGoalSelectionEntity.gainWeigh,
                setButtonContent: _setWeightLossSpeedPageData,
              ),
              footer: HighlightButton(
                buttonLabel: 'Continue',
                onButtonPressed: () => _scrollToPage(9),
                buttonActive: _weightLossSpeedPageButtonActive,
              )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingGeneratePlanPage(
              onContinue: () => _scrollToPage(10),
            ),
            footer: HighlightButton(
              buttonLabel: 'Continue',
              onButtonPressed: () => _scrollToPage(10),
              buttonActive: true,
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingLoadingPage(
              onComplete: () => _scrollToPage(11),
            )),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingSaveProgressPage(
              onSkip: () {
                // Skip to overview page
                _scrollToPage(12);
              },
              onAppleSignIn: () {
                // Apple Sign In not implemented yet
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Apple Sign-In coming soon!')),
                );
              },
              onGoogleSignIn: () => _handleGoogleSignIn(context),
            ),
            footer: SizedBox.shrink()),
        PageViewModel(
            titleWidget: const SizedBox(),
            decoration: _pageDecoration,
            image: _defaultImageWidget,
            bodyWidget: OnboardingFinalOverviewPage(
              goalStatement: _getGoalStatement(),
              caloriesGoal: _onboardingBloc
                      .getOverviewCalorieGoal()
                      ?.toInt()
                      .toString() ??
                  "1569",
              carbsGoal:
                  _onboardingBloc.getOverviewCarbsGoal()?.toInt().toString() ??
                      "185",
              proteinGoal: _onboardingBloc
                      .getOverviewProteinGoal()
                      ?.toInt()
                      .toString() ??
                  "118",
              fatsGoal:
                  _onboardingBloc.getOverviewFatGoal()?.toInt().toString() ??
                      "52",
            ),
            footer: HighlightButton(
              buttonLabel: "Let's get started!",
              onButtonPressed: () {
                _onOverviewStartButtonPressed(context);
              },
              buttonActive: true,
            )),
      ];

  void _scrollToPage(int page) {
    FocusScope.of(context).requestFocus(FocusNode()); // Dismiss Keyboard
    _introKey.currentState?.animateScroll(page);
  }

  void _setIntroPageData(bool active, bool acceptedDataCollection) {
    setState(() {
      _onboardingBloc.userSelection.acceptDataCollection =
          acceptedDataCollection;

      _introPageButtonActive = active;
    });
  }

  void _setGenderPageData(
      bool active, UserGenderSelectionEntity? selectedGender) {
    setState(() {
      _onboardingBloc.userSelection.gender = selectedGender;
      _genderPageButtonActive = active;
    });
  }

  void _setBirthdayPageData(bool active, DateTime? selectedBirthday) {
    setState(() {
      _onboardingBloc.userSelection.birthday = selectedBirthday;
      _birthdayPageButtonActive = active;
    });
  }

  void _setHeightWeightPageData(bool active, double? selectedHeight,
      double? selectedWeight, bool usesImperial) {
    setState(() {
      _onboardingBloc.userSelection.height = selectedHeight;
      _onboardingBloc.userSelection.weight = selectedWeight;
      _onboardingBloc.userSelection.usesImperialUnits = usesImperial;

      _heightWeightPageButtonActive = active;
    });
  }

  void _setWorkoutFrequencyPageData(
      bool active, WorkoutFrequency? selectedFrequency) {
    setState(() {
      _selectedWorkoutFrequency = selectedFrequency;
      _workoutFrequencyPageButtonActive = active;
    });
  }

  void _setThirdPageButton(
      bool active, UserActivitySelectionEntity? selectedActivity) {
    setState(() {
      _onboardingBloc.userSelection.activity = selectedActivity;

      _thirdPageButtonActive = active;
    });
  }

  void _setFourthPageButton(
      bool active, UserGoalSelectionEntity? selectedGoal) {
    setState(() {
      _onboardingBloc.userSelection.goal = selectedGoal;
      _fourthPageButtonActive = active;

      // Determine if we should show desired weight and speed pages
      final shouldShowExtraPages = selectedGoal != null &&
          selectedGoal != UserGoalSelectionEntity.maintainWeight;
      _shouldShowDesiredWeightPage = shouldShowExtraPages;
      _shouldShowWeightLossSpeedPage = shouldShowExtraPages;
    });
  }

  void _handleGoalPageNext() {
    // Both cases go to page 7:
    // - If showing desired weight page: page 7 = desired weight page
    // - If not showing (maintain weight): page 7 = overview page
    _scrollToPage(7);
  }

  void _setDesiredWeightPageData(bool active, double? desiredWeight) {
    setState(() {
      _selectedDesiredWeight = desiredWeight;
      _desiredWeightPageButtonActive = active;
    });
  }

  void _setWeightLossSpeedPageData(bool active, double lossPerWeek) {
    setState(() {
      _selectedWeightLossSpeed = lossPerWeek;
      _weightLossSpeedPageButtonActive = active;
    });
  }

  void onPageChanged(int page) {
    checkUserDataProvided();
  }

  void checkUserDataProvided() {
    _onboardingBloc.userSelection.checkDataProvided()
        ? _setOverviewPageContent(true)
        : _setOverviewPageContent(false);
  }

  String _getGoalStatement() {
    final goal = _onboardingBloc.userSelection.goal;
    final desiredWeight = _selectedDesiredWeight ?? 10.0;
    final lossSpeed = _selectedWeightLossSpeed ?? 1.0;
    final unit = _onboardingBloc.userSelection.usesImperialUnits ? 'lbs' : 'kg';

    if (goal == UserGoalSelectionEntity.loseWeight) {
      final weeks = (desiredWeight / lossSpeed).ceil();
      final months = (weeks / 4).ceil();
      final targetDate = DateTime.now().add(Duration(days: weeks * 7));
      final monthName = _getMonthName(targetDate.month);
      return 'Lose ${desiredWeight.toInt()} $unit by $monthName ${targetDate.day}';
    } else if (goal == UserGoalSelectionEntity.gainWeigh) {
      return 'Gain ${desiredWeight.toInt()} $unit';
    } else {
      return 'Maintain current weight';
    }
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month];
  }

  void _setOverviewPageContent(bool active) {
    setState(() {
      _overviewPageButtonActive = active;
    });
  }

  void _onOverviewStartButtonPressed(BuildContext context) {
    final userEntity = _onboardingBloc.userSelection.toUserEntity();
    final hasAcceptedDataCollection =
        _onboardingBloc.userSelection.acceptDataCollection;
    final usesImperialUnits = _onboardingBloc.userSelection.usesImperialUnits;
    if (userEntity != null) {
      _onboardingBloc.saveOnboardingData(
          context, userEntity, hasAcceptedDataCollection, usesImperialUnits);
      Navigator.pushReplacementNamed(context, NavigationOptions.mainRoute);
    } else {
      // Error with user input
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).onboardingSaveUserError)));
      _scrollToPage(1);
    }
  }

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Sign in with Google - platform-specific redirect
      final response = await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb
            ? null // Web uses default redirect
            : 'io.supabase.flutterquickstart://login-callback/',
      );

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // For web, the OAuth flow opens in a new window and returns here
      // For mobile, we need to wait for the deep link callback
      if (kIsWeb) {
        // Wait a bit for the auth state to update
        await Future.delayed(const Duration(seconds: 1));
      }

      // Get the current user
      final user = Supabase.instance.client.auth.currentUser;

      if (user != null) {
        // Create user profile in database
        await _createUserProfile(user);

        // Save onboarding data
        final userEntity = _onboardingBloc.userSelection.toUserEntity();
        final hasAcceptedDataCollection =
            _onboardingBloc.userSelection.acceptDataCollection;
        final usesImperialUnits =
            _onboardingBloc.userSelection.usesImperialUnits;

        if (userEntity != null) {
          _onboardingBloc.saveOnboardingData(context, userEntity,
              hasAcceptedDataCollection, usesImperialUnits);
        }

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Signed in as ${user.email}')),
          );

          // Go to overview page
          _scrollToPage(12);
        }
      }
    } on AuthException catch (error) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: ${error.message}')),
        );
      }
    } catch (error) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error')),
        );
      }
    }
  }

  Future<void> _createUserProfile(User user) async {
    try {
      // Check if profile already exists
      final existingProfile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existingProfile == null) {
        // Create new profile
        await Supabase.instance.client.from('profiles').insert({
          'id': user.id,
          'email': user.email,
          'name': user.userMetadata?['name'] ?? user.email?.split('@')[0] ?? '',
          'avatar_url': user.userMetadata?['avatar_url'] ?? '',
        });
      }
    } catch (error) {
      // Profile creation failed, but continue anyway
      print('Error creating profile: $error');
    }
  }
}
