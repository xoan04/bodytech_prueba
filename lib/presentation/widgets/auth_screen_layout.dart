import 'package:bodytech/core/theme/app_colors.dart';
import 'package:bodytech/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    required this.title,
    required this.subtitle,
    required this.formTitle,
    required this.formSubtitle,
    required this.form,
    required this.footer,
    super.key,
  });

  final String title;
  final String subtitle;
  final String formTitle;
  final String formSubtitle;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _MeshBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              child: Column(
                children: [
                  _AuthHero(title: title, subtitle: subtitle),
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(formTitle, style: AppTextStyles.headlineMd),
                        const SizedBox(height: 4),
                        Text(formSubtitle, style: AppTextStyles.bodyMd),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  form,
                  const SizedBox(height: 32),
                  footer,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeshBackground extends StatelessWidget {
  const _MeshBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        gradient: RadialGradient(
          center: const Alignment(-1, -1),
          radius: 1.2,
          colors: [
            AppColors.primaryContainer.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0, 0.5],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(1, -1),
            radius: 1.2,
            colors: [
              AppColors.secondaryContainer.withValues(alpha: 0.05),
              Colors.transparent,
            ],
            stops: const [0, 0.5],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -20,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -40,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondaryContainer.withValues(alpha: 0.1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.shadowL1,
              ),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.catching_pokemon,
                  size: 56,
                  color: AppColors.primary,
                ),
              ),
            ),
            Positioned(
              top: -12,
              right: -12,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                  boxShadow: AppColors.shadowL1,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 20,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(title, style: AppTextStyles.headlineLgMobile, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: AppTextStyles.bodyLg,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
