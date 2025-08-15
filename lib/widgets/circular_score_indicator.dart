import 'package:flutter/material.dart';

class CircularScoreIndicator extends StatelessWidget {
  final double score; // 0.0 - 1.0
  final String label;
  const CircularScoreIndicator({required this.score, required this.label, Key? key}) : super(key: key);

  Color _getColorForScore(double score) {
    final percentage = score * 100;
    if (percentage < 30) {
      return Colors.green;
    } else if (percentage < 70) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Always use green for the progress ring as in the second image
    const color = Colors.green;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 140, // Increased height to accommodate the text better
            width: 140,  // Increased width to accommodate the text better
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Circular progress indicator
                SizedBox(
                  height: 140,
                  width: 140,
                  child: CircularProgressIndicator(
                    value: score,
                    strokeWidth: 10, // Thinner stroke to give more space for text
                    backgroundColor: Colors.grey[800],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                // Score text positioned in the center
                Text(
                  '${(score * 100).toInt()}', // Integer only, no percent sign
                  style: const TextStyle(
                    fontSize: 32, // Back to original size since we have more space
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
} 