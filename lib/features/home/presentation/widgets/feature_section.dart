import 'package:flutter/material.dart';

class FeatureSection extends StatelessWidget {
  const FeatureSection({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      {
        "icon": Icons.location_on,
        "title": "Prime Location",
        "desc": "Beachfront paradise setting",
      },
      {
        "icon": Icons.wifi,
        "title": "Free WiFi",
        "desc": "High-speed internet 24/7",
      },
      {
        "icon": Icons.local_parking,
        "title": "Free Parking",
        "desc": "Secure and convenient",
      },
      {
        "icon": Icons.restaurant,
        "title": "Fine Dining",
        "desc": "5-star restaurant experience",
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            "Why Choose Paradise Resort?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: features.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final item = features[index];

              return Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item["icon"] as IconData,
                        size: 40,
                        color: Colors.teal,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        item["title"] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 8),

                      Text(item["desc"] as String, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
