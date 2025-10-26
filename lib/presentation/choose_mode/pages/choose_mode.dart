import 'package:flutter/material.dart';
import 'package:flutter_app/common/widgets/button/basic_app_button.dart';
import 'package:flutter_app/core/configs/assets/app_images.dart';
import 'package:flutter_app/core/configs/assets/app_vectors.dart';
import 'package:flutter_app/presentation/auth/pages/signup_or_login.dart';
import 'package:flutter_app/presentation/choose_mode/pages/bloc/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class ChooseModePage extends StatefulWidget {
  const ChooseModePage({super.key});

  @override
  State<ChooseModePage> createState() => _ChooseModePageState();
}

class _ChooseModePageState extends State<ChooseModePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _logoAnimation;
  late Animation<double> _contentAnimation;

  // Track which button is being pressed for animation
  bool _isDarkPressed = false;
  bool _isLightPressed = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Logo animates first (0% - 50% of timeline)
    _logoAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.0, 1.0, curve: Curves.easeOut),
      ),
    );

    // Content animates after logo (50% - 100% of timeline)
    _contentAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Helper method to build mode selection button with animation
  Widget _buildModeButton({
    required String iconAsset,
    required String label,
    required ThemeMode themeMode,
    required ThemeMode currentMode,
    required VoidCallback onTap,
  }) {
    final isSelected = currentMode == themeMode;
    final isPressed =
        (themeMode == ThemeMode.dark && _isDarkPressed) ||
        (themeMode == ThemeMode.light && _isLightPressed);

    return Column(
      children: [
        GestureDetector(
          onTapDown: (_) {
            setState(() {
              if (themeMode == ThemeMode.dark) {
                _isDarkPressed = true;
              } else {
                _isLightPressed = true;
              }
            });
          },
          onTapUp: (_) {
            setState(() {
              if (themeMode == ThemeMode.dark) {
                _isDarkPressed = false;
              } else {
                _isLightPressed = false;
              }
            });
            onTap();
          },
          onTapCancel: () {
            setState(() {
              _isDarkPressed = false;
              _isLightPressed = false;
            });
          },
          child: AnimatedScale(
            scale: isPressed ? 0.85 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: isSelected
                    ? Color(0xff42C83C).withAlpha(200)
                    : Color(0xff30393c).withAlpha(150),
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: Color(0xff42C83C), width: 3)
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Color(0xff42C83C).withAlpha(100),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset(
                    iconAsset,
                    fit: BoxFit.none,
                    colorFilter: isSelected
                        ? ColorFilter.mode(Colors.white, BlendMode.srcIn)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 15),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            color: isSelected ? Color(0xff42C83C) : Colors.white,
            fontSize: isSelected ? 17 : 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          child: Text(label),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 50),
            decoration: BoxDecoration(
              image: DecorationImage(
                fit: BoxFit.fill,
                image: AssetImage(AppImages.chooseModeBg),
              ),
            ),
          ),
          Container(color: Colors.black.withAlpha(150)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
            child: Column(
              children: [
                // Animated logo
                FadeTransition(
                  opacity: _logoAnimation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, -0.3),
                      end: Offset.zero,
                    ).animate(_logoAnimation),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SvgPicture.asset(AppVectors.logo),
                    ),
                  ),
                ),
                Spacer(),
                // Animated content section
                FadeTransition(
                  opacity: _contentAnimation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(_contentAnimation),
                    child: Column(
                      children: [
                        Text(
                          'Choose Your Mode',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 21),
                        BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, themeMode) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildModeButton(
                                  iconAsset: AppVectors.moon,
                                  label: 'Dark Mode',
                                  themeMode: ThemeMode.dark,
                                  currentMode: themeMode,
                                  onTap: () {
                                    context.read<ThemeCubit>().updateTheme(
                                      ThemeMode.dark,
                                    );
                                  },
                                ),
                                SizedBox(width: 40),
                                _buildModeButton(
                                  iconAsset: AppVectors.sun,
                                  label: 'Light Mode',
                                  themeMode: ThemeMode.light,
                                  currentMode: themeMode,
                                  onTap: () {
                                    context.read<ThemeCubit>().updateTheme(
                                      ThemeMode.light,
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: 40),
                        BasicAppButton(
                          title: 'Continue',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (BuildContext context) {
                                  return SignupOrLoginPage();
                                },
                              ),
                            );
                          },
                          height: 80,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
