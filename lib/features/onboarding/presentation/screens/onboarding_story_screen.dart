import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/gradient_background.dart';
import '../../../auth/login_screen.dart';
import '../../../shell/main_shell.dart';
import '../../widgets/story_page.dart';

class OnboardingStoryScreen extends StatefulWidget {
  const OnboardingStoryScreen({super.key});
  static const routeName = '/onboarding';

  @override
  State<OnboardingStoryScreen> createState() => _OnboardingStoryScreenState();
}

class _OnboardingStoryScreenState extends State<OnboardingStoryScreen> {
  final _controller = PageController();
  int _index = 0;
  Timer? _timer;

  final _images = const [
    'https://images.unsplash.com/photo-1443507172480-5e0b0c70aa13',
    'https://images.unsplash.com/photo-1461896836934-ffe607ba8211',
    'https://images.unsplash.com/photo-1471295253337-3ceaaedca402',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _index = (_index + 1) % _images.length;
      _controller.animateToPage(
        _index,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    await prefs.setString('auth_mode', 'guest');
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _completeOnboarding,
                  child: Text(l10n.t('skip')),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemCount: _images.length,
                  itemBuilder: (context, index) => StoryPage(
                    title: index == 0
                        ? l10n.t('onboard_live_title')
                        : index == 1
                            ? l10n.t('onboard_squad_title')
                            : l10n.t('onboard_news_title'),
                    subtitle: index == 0
                        ? l10n.t('onboard_live_sub')
                        : index == 1
                            ? l10n.t('onboard_squad_sub')
                            : l10n.t('onboard_news_sub'),
                    imageUrl: _images[index],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _index > 0
                          ? () => _controller.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease)
                          : null,
                      child: Text(l10n.t('next')),
                    ),
                    Row(
                      children: List.generate(
                        _images.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _index == index ? 16 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(40),
                            gradient: _index == index
                                ? const LinearGradient(colors: [Color(0xFF5D5FEF), Color(0xFF2CD9FF)])
                                : null,
                            color: _index == index ? null : Colors.white24,
                          ),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        if (_index == _images.length - 1) {
                          _completeOnboarding();
                        } else {
                          _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                        }
                      },
                      child: Text(_index == _images.length - 1 ? l10n.t('get_started') : l10n.t('next')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
