part of 'profile_page.dart';

// ===== Completion kártya
class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.percent});
  final double percent;

  @override
  Widget build(BuildContext context) {
    final p = (percent * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text('Profil completitudine: $p%')),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            height: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percent.clamp(0, 1),
                backgroundColor: Colors.white.withOpacity(0.12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

