import 'package:flutter/material.dart';
import '../../widgets/hand_sign_widget.dart';

class DailyWordsScreen extends StatelessWidget {
  const DailyWordsScreen({super.key});

  static const _categories = [
    _WordCategory(
      name: 'Family',
      icon: Icons.family_restroom,
      color: Color(0xFF8B5CF6),
      words: [
        _Word(word: 'Mother', description: 'Open hand, thumb touches chin twice.', handSign: '5'),
        _Word(word: 'Father', description: 'Open hand, thumb touches forehead twice.', handSign: '5'),
        _Word(word: 'Brother', description: 'Sign "Boy" then move both index fingers forward together.', handSign: '1'),
        _Word(word: 'Sister', description: 'Sign "Girl" then move both index fingers forward together.', handSign: '1'),
        _Word(word: 'Baby', description: 'Cradle your arms and rock them side to side.', handSign: 'B'),
        _Word(word: 'Family', description: 'Both hands make F shapes, move in a circle to meet.', handSign: 'F'),
      ],
    ),
    _WordCategory(
      name: 'Emotions',
      icon: Icons.emoji_emotions,
      color: Color(0xFFF43F5E),
      words: [
        _Word(word: 'Happy', description: 'Brush your chest upward repeatedly with a flat hand.', handSign: 'B'),
        _Word(word: 'Sad', description: 'Draw both open hands down in front of your face.', handSign: '5'),
        _Word(word: 'Angry', description: 'Claw hand in front of face, pull down and away.', handSign: 'E'),
        _Word(word: 'Scared', description: 'Both fists move toward center of body, opening as they move.', handSign: 'S'),
        _Word(word: 'Tired', description: 'Place both curved hands on chest, let them drop/fall.', handSign: 'C'),
        _Word(word: 'Excited', description: 'Both middle fingers brush chest alternately in circles.', handSign: '5'),
      ],
    ),
    _WordCategory(
      name: 'Places',
      icon: Icons.location_on,
      color: Color(0xFF0EA5E9),
      words: [
        _Word(word: 'Home', description: 'Flattened O hand touches cheek then moves to jaw area.', handSign: 'O'),
        _Word(word: 'School', description: 'Clap hands twice, as a teacher getting attention.', handSign: 'B'),
        _Word(word: 'Hospital', description: 'Draw a cross on your upper arm with H-finger.', handSign: 'H'),
        _Word(word: 'Market', description: 'Both curved hands swing outward from body repeatedly.', handSign: 'C'),
        _Word(word: 'Temple', description: 'Press palms together (namaste) and raise slightly.', handSign: 'B'),
      ],
    ),
    _WordCategory(
      name: 'Actions',
      icon: Icons.directions_run,
      color: Color(0xFF10B981),
      words: [
        _Word(word: 'Eat', description: 'Bring flattened O hand to mouth repeatedly.', handSign: 'O'),
        _Word(word: 'Drink', description: 'C-shaped hand tips toward mouth.', handSign: 'C'),
        _Word(word: 'Sleep', description: 'Rest head on palm of hand, tilt head.', handSign: 'B'),
        _Word(word: 'Walk', description: 'Two fingers "walk" forward on a flat surface.', handSign: 'V'),
        _Word(word: 'Read', description: 'V-hand sweeps across open palm like scanning a page.', handSign: 'V'),
        _Word(word: 'Write', description: 'Mime writing on your open palm with pinched fingers.', handSign: 'O'),
      ],
    ),
    _WordCategory(
      name: 'Colors',
      icon: Icons.palette,
      color: Color(0xFFF59E0B),
      words: [
        _Word(word: 'Red', description: 'Drag index finger down from lower lip.', handSign: '1'),
        _Word(word: 'Blue', description: 'Twist B-hand in the air (wrist rotation).', handSign: 'B'),
        _Word(word: 'Green', description: 'Twist G-hand in the air.', handSign: 'G'),
        _Word(word: 'Yellow', description: 'Twist Y-hand (pinky + thumb extended) in the air.', handSign: 'Y'),
        _Word(word: 'White', description: 'Pull flat hand away from chest, closing into flattened O.', handSign: '5'),
        _Word(word: 'Black', description: 'Draw index finger across forehead.', handSign: '1'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Words'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          return _CategorySection(category: cat);
        },
      ),
    );
  }
}

class _WordCategory {
  final String name;
  final IconData icon;
  final Color color;
  final List<_Word> words;

  const _WordCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.words,
  });
}

class _Word {
  final String word;
  final String description;
  final String handSign;

  const _Word({required this.word, required this.description, required this.handSign});
}

class _CategorySection extends StatefulWidget {
  final _WordCategory category;

  const _CategorySection({required this.category});

  @override
  State<_CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<_CategorySection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cat = widget.category;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cat.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(cat.icon, color: cat.color, size: 24),
                const SizedBox(width: 12),
                Text(
                  cat.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cat.color,
                  ),
                ),
                const Spacer(),
                Text(
                  '${cat.words.length} words',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cat.color.withOpacity(0.7),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: cat.color,
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: cat.words.map((w) => _WordTile(word: w, color: cat.color)).toList(),
            ),
          ),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
      ],
    );
  }
}

class _WordTile extends StatelessWidget {
  final _Word word;
  final Color color;

  const _WordTile({required this.word, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: HandSignWidget(
                sign: word.handSign,
                size: 40,
                backgroundColor: Colors.transparent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.word,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    word.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
