// lib/presentation/pages/onboarding/onboarding_page.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../data/models/user_settings_model.dart';

class OnboardingPage
    extends StatefulWidget {
  const OnboardingPage({
    super.key,
  });

  @override
  State<OnboardingPage>
      createState() =>
          _OnboardingPageState();
}

class _OnboardingPageState
    extends State<OnboardingPage> {
  final TextEditingController
      _nameController =
      TextEditingController();

  final PageController
      _pageController =
      PageController();

  int _currentStep = 0;

  final List<OnboardingStep>
      _steps = [
    OnboardingStep(
      title:
          'Добро пожаловать в LVLUP-IRL!',
      description:
          'Твой персональный трекер времени для саморазвития',
      icon: '🎯',
    ),
    OnboardingStep(
      title:
          'Как в Steam, но для жизни',
      description:
          'Отслеживай время, проведённое за полезными делами и смотри свой прогресс',
      icon: '📊',
    ),
    OnboardingStep(
      title: 'Как тебя зовут?',
      description:
          'Введи своё имя, чтобы приложение могло обращаться к тебе',
      icon: '👋',
      isInputStep: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration:
            const BoxDecoration(
          gradient: LinearGradient(
            begin:
                Alignment.topCenter,
            end:
                Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
            ],
          ),
        ),
        child: SafeArea(
          child: PageView.builder(
            controller:
                _pageController,
            itemCount:
                _steps.length,
            onPageChanged:
                (index) {
              setState(() {
                _currentStep =
                    index;
              });
            },
            itemBuilder:
                (
                  context,
                  index,
                ) {
              final step =
                  _steps[index];

              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(
                    minHeight:
                        MediaQuery.of(
                              context,
                            ).size.height -
                            48,
                  ),
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .center,
                    children: [
                      const SizedBox(
                        height: 24,
                      ),

                      Text(
                        step.icon,
                        style:
                            const TextStyle(
                          fontSize: 80,
                        ),
                      ),

                      const SizedBox(
                        height: 32,
                      ),

                      Text(
                        step.title,
                        textAlign:
                            TextAlign
                                .center,
                        style:
                            const TextStyle(
                          fontSize:
                              28,
                          fontWeight:
                              FontWeight
                                  .bold,
                          color:
                              Colors
                                  .white,
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      Text(
                        step.description,
                        textAlign:
                            TextAlign
                                .center,
                        style:
                            const TextStyle(
                          fontSize:
                              16,
                          color:
                              Colors
                                  .grey,
                          height: 1.4,
                        ),
                      ),

                      if (step
                          .isInputStep) ...[
                        const SizedBox(
                          height:
                              32,
                        ),

                        TextField(
                          controller:
                              _nameController,
                          style:
                              const TextStyle(
                            color:
                                Colors.white,
                          ),
                          decoration:
                              InputDecoration(
                            hintText:
                                'Твоё имя',
                            hintStyle:
                                const TextStyle(
                              color:
                                  Colors.grey,
                            ),
                            filled:
                                true,
                            fillColor:
                                Colors
                                    .white
                                    .withValues(
                              alpha:
                                  0.1,
                            ),
                            border:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                12,
                              ),
                              borderSide:
                                  BorderSide.none,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(
                        height: 48,
                      ),

                      SizedBox(
                        width:
                            double.infinity,
                        child:
                            ElevatedButton(
                          onPressed:
                              _onNextPressed,
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(
                              0xFF9B7BFF,
                            ),
                            padding:
                                const EdgeInsets.symmetric(
                              vertical:
                                  16,
                            ),
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(
                                14,
                              ),
                            ),
                          ),
                          child: Text(
                            _currentStep ==
                                    _steps.length -
                                        1
                                ? 'Начать'
                                : 'Вперёд',
                            style:
                                const TextStyle(
                              color:
                                  Colors
                                      .white,
                              fontSize:
                                  16,
                              fontWeight:
                                  FontWeight
                                      .w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 24,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void>
      _onNextPressed() async {
    if (_currentStep <
        _steps.length - 1) {
      await _pageController
          .nextPage(
        duration:
            const Duration(
          milliseconds: 300,
        ),
        curve: Curves.easeInOut,
      );

      return;
    }

    final userName =
        _nameController.text.trim();

    if (userName.isEmpty) {
      ScaffoldMessenger.of(
              context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Пожалуйста, введите своё имя',
          ),
        ),
      );

      return;
    }

    final box =
        Hive.box<dynamic>(
      'app_settings',
    );

    final settings =
        UserSettingsModel(
      userName: userName,
      hasSeenOnboarding: true,
    );

    await box.put(
      'userSettings',
      settings,
    );

    if (!mounted) {
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      '/dashboard',
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();

    super.dispose();
  }
}

class OnboardingStep {
  final String title;

  final String description;

  final String icon;

  final bool isInputStep;

  OnboardingStep({
    required this.title,
    required this.description,
    required this.icon,
    this.isInputStep = false,
  });
}