// lib/widgets/loading_skeleton.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // Shimmer.fromColors daje onaj lepi, svetlucavi efekat animacije
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!, // Boja pozadine skeletona
      highlightColor: Colors.grey[700]!, // Boja svetlucavog dela
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Skica za "Match:" tekst
            _buildPlaceholder(height: 20, width: 80),
            const SizedBox(height: 30),

            // Skica za grbove i imena timova
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTeamPlaceholder(),
                const SizedBox(width: 16),
                _buildTeamPlaceholder(),
              ],
            ),
            const SizedBox(height: 30),

            // Skica za ime lige, vreme i stadion
            _buildPlaceholder(height: 22, width: 200),
            const SizedBox(height: 12),
            _buildPlaceholder(height: 18, width: 250),
            const SizedBox(height: 12),
            _buildPlaceholder(height: 18, width: 180),
            const SizedBox(height: 50),

            // Skica za countdown
            _buildPlaceholder(height: 20, width: 150),
            const SizedBox(height: 12),
            _buildPlaceholder(height: 32, width: 280),
          ],
        ),
      ),
    );
  }

  // Pomoćni vidžet za crtanje jednog sivog pravougaonika
  Widget _buildPlaceholder({required double height, required double width}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
  
  // Pomoćni vidžet za crtanje skice jednog tima (grb + ime)
  Widget _buildTeamPlaceholder() {
    return Expanded(
      child: Column(
        children: [
          // Skica za formu (W/L/D)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (_) => _buildPlaceholder(height: 20, width: 20)),
          ),
          const SizedBox(height: 12),
          // Skica za grb (krug)
          Container(
            height: 100,
            width: 100,
            decoration: const BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 12),
          // Skica za ime tima
          _buildPlaceholder(height: 18, width: 100),
        ],
      ),
    );
  }
}