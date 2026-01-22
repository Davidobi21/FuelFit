import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/widgets/dynamic_ont_logo.dart';
import 'package:opennutritracker/core/utils/locale_provider.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';

class OnboardingIntroPageBody extends StatefulWidget {
  const OnboardingIntroPageBody({
    super.key,
    required this.setPageContent,
    required this.onGetStarted,
    this.onSignIn,
  });

  final Function(bool active, bool acceptedDataCollection) setPageContent;
  final VoidCallback onGetStarted;
  final VoidCallback? onSignIn;

  @override
  State<OnboardingIntroPageBody> createState() =>
      _OnboardingIntroPageBodyState();
}

class _OnboardingIntroPageBodyState extends State<OnboardingIntroPageBody> {
  @override
  void initState() {
    super.initState();
    // Enable the footer start button by default
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.setPageContent(true, false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Language selector in top right
        Positioned(
          top: 16,
          right: 16,
          child: InkWell(
            onTap: () => _showLanguageDialog(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getLanguageFlag(context),
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getLanguageCode(context),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Main content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              const SizedBox(height: 40),
              // Large FuelFit Logo
              const SizedBox(
                width: 280,
                height: 280,
                child: DynamicFuelFitLogo(),
              ),
              const SizedBox(height: 40),
              // Headline text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  S.of(context).onboardingHeadline,
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1C1C1C),
                    height: 1.1,
                    letterSpacing: -1.0,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 48.0),
              // Get Started button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: widget.onGetStarted,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF1C1C1C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28.0),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Sign In button for returning users
              if (widget.onSignIn != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: TextButton(
                    onPressed: widget.onSignIn,
                    child: Text(
                      'Already have an account? Sign In',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  String _getLanguageFlag(BuildContext context) {
    final locale = Localizations.localeOf(context);
    switch (locale.languageCode) {
      case 'en':
        return '🇺🇸';
      case 'de':
        return '🇩🇪';
      case 'tr':
        return '🇹🇷';
      default:
        return '🇺🇸';
    }
  }

  String _getLanguageCode(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode.toUpperCase();
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption(context, '🇺🇸', 'English', 'en'),
              const SizedBox(height: 12),
              _buildLanguageOption(context, '🇩🇪', 'Deutsch', 'de'),
              const SizedBox(height: 12),
              _buildLanguageOption(context, '🇹🇷', 'Türkçe', 'tr'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
      BuildContext context, String flag, String name, String code) {
    final currentLocale = Localizations.localeOf(context);
    final isSelected = currentLocale.languageCode == code;

    return InkWell(
      onTap: () {
        Provider.of<LocaleProvider>(context, listen: false)
            .setLocale(Locale(code));
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Text(flag, style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check, color: Theme.of(context).colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
