import 'package:flutter/material.dart';

class Appbars extends StatelessWidget {
  final String names;
  final String? description1;
  final String? description2;
  final dynamic image;

  const Appbars({
    super.key,
    required this.names,
    this.image,
    this.description1 = "",
    this.description2 = "",
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 30, bottom: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back, size: 30),
                  color: colorScheme.primary,
                ),
              ),

              // Title
              Text(
                names,
                style: TextStyle(
                  fontSize: 15,
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),

              // Close Button
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.close, size: 30),
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),

          // Image
          if (image != null)
            Container(margin: const EdgeInsets.all(10), child: image),

          // Description 1
          if (description1 != null && description1!.isNotEmpty)
            Text(
              description1!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),

          // Description 2
          if (description2 != null && description2!.isNotEmpty)
            Text(
              description2!,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
        ],
      ),
    );
  }
}
