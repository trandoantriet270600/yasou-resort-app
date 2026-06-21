import 'package:flutter/material.dart';
import 'widgets/hero_slider.dart';
import 'widgets/introduction_section.dart';
import 'widgets/feature_section.dart';
import 'widgets/cta_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            HeroSlider(),
            IntroductionSection(),
            FeatureSection(),
            CtaSection(),
          ],
        ),
      ),
    );
  }
}
