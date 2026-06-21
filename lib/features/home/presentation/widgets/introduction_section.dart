import 'package:flutter/material.dart';

class IntroductionSection extends StatelessWidget {
  const IntroductionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            "Welcome to Paradise",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          const Text(
            "Nestled on the pristine shores of a tropical paradise, our resort offers an unparalleled escape from the ordinary.",
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset("assets/images/slice-image-1.jpg"),
          ),

          const SizedBox(height: 24),

          const Text(
            "Your Perfect Getaway Awaits",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          const Text(
            "Discover a world where luxury meets nature, where every detail has been carefully crafted to ensure your comfort and satisfaction.",
            textAlign: TextAlign.justify,
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    "assets/images/slice-image-2.jpg",
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    "assets/images/slice-image-3.jpg",
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
