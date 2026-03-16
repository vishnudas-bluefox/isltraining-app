import 'package:flutter/material.dart';
import '../../widgets/hand_sign_widget.dart';

class AlphabetLearnScreen extends StatefulWidget {
  const AlphabetLearnScreen({super.key});

  @override
  State<AlphabetLearnScreen> createState() => _AlphabetLearnScreenState();
}

class _AlphabetLearnScreenState extends State<AlphabetLearnScreen> {
  String? _selectedLetter;

  static const _alphabets = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J',
    'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T',
    'U', 'V', 'W', 'X', 'Y', 'Z',
  ];

  static const Map<String, String> _descriptions = {
    'A': 'Make a fist with your thumb resting on the side of your index finger.',
    'B': 'Hold your hand flat with fingers together and thumb tucked across the palm.',
    'C': 'Curve your hand into a C shape, as if holding a cup.',
    'D': 'Touch your thumb to your middle, ring, and pinky fingers while index finger points up.',
    'E': 'Curl all fingers down to touch the thumb, forming a claw shape.',
    'F': 'Touch index finger and thumb together, other three fingers spread up.',
    'G': 'Point index finger sideways with thumb parallel, like a gun shape.',
    'H': 'Extend index and middle fingers together horizontally.',
    'I': 'Make a fist with only the pinky finger extended upward.',
    'J': 'Extend the pinky finger and trace a J motion in the air.',
    'K': 'Extend index and middle finger in a V, with thumb between them.',
    'L': 'Extend thumb and index finger to form an L shape.',
    'M': 'Tuck your thumb under your first three fingers (index, middle, ring).',
    'N': 'Tuck your thumb under your first two fingers (index and middle).',
    'O': 'Touch all fingertips together with the thumb to form an O shape.',
    'P': 'Similar to K but point downward at an angle.',
    'Q': 'Similar to G but point downward.',
    'R': 'Cross your index and middle fingers.',
    'S': 'Make a fist with the thumb over the front of the fingers.',
    'T': 'Tuck your thumb between your index and middle fingers.',
    'U': 'Extend index and middle fingers together, pointing up.',
    'V': 'Extend index and middle fingers apart in a V shape.',
    'W': 'Extend index, middle, and ring fingers apart.',
    'X': 'Hook your index finger like a claw.',
    'Y': 'Extend thumb and pinky finger, other fingers folded.',
    'Z': 'Trace the letter Z in the air with your index finger.',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('ISL Alphabets'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _selectedLetter != null
                ? _LetterDetail(
                    letter: _selectedLetter!,
                    description: _descriptions[_selectedLetter!] ?? '',
                  )
                : const SizedBox.shrink(),
          ),
          if (_selectedLetter == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Tap a letter to see how to sign it',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.75,
              ),
              itemCount: _alphabets.length,
              itemBuilder: (context, index) {
                final letter = _alphabets[index];
                final isSelected = _selectedLetter == letter;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedLetter = isSelected ? null : letter;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            )
                          : null,
                      color: isSelected ? null : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFF6366F1).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        HandSignWidget(
                          sign: letter,
                          size: 48,
                          backgroundColor: isSelected
                              ? Colors.white.withOpacity(0.2)
                              : theme.colorScheme.primary.withOpacity(0.08),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          letter,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LetterDetail extends StatelessWidget {
  final String letter;
  final String description;

  const _LetterDetail({required this.letter, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HandSignWidget(
            sign: letter,
            size: 110,
            backgroundColor: Colors.white.withOpacity(0.15),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign for "$letter"',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.front_hand, color: Colors.white.withOpacity(0.6), size: 14),
                    const SizedBox(width: 5),
                    Text(
                      'Practice with your hand',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
