import 'package:flutter/material.dart';
import '../../widgets/hand_sign_widget.dart';

class CommonPhrasesScreen extends StatelessWidget {
  const CommonPhrasesScreen({super.key});

  static const _phrases = [
    _Phrase(
      phrase: 'Hello',
      category: 'Greeting',
      description: 'Wave your open hand from side to side, palm facing outward.',
      icon: Icons.waving_hand,
      handSign: 'B',
    ),
    _Phrase(
      phrase: 'Thank You',
      category: 'Courtesy',
      description: 'Touch your chin with your fingertips and move your hand forward and slightly down.',
      icon: Icons.volunteer_activism,
      handSign: 'B',
    ),
    _Phrase(
      phrase: 'Sorry',
      category: 'Courtesy',
      description: 'Make a fist and rub it in a circular motion over your chest.',
      icon: Icons.sentiment_satisfied_alt,
      handSign: 'S',
    ),
    _Phrase(
      phrase: 'Please',
      category: 'Courtesy',
      description: 'Place your flat hand on your chest and move it in a circular motion.',
      icon: Icons.favorite_border,
      handSign: 'B',
    ),
    _Phrase(
      phrase: 'Yes',
      category: 'Response',
      description: 'Make a fist and nod it up and down, like your hand is nodding "yes".',
      icon: Icons.check_circle_outline,
      handSign: 'S',
    ),
    _Phrase(
      phrase: 'No',
      category: 'Response',
      description: 'Extend index and middle finger together with thumb and snap them closed repeatedly.',
      icon: Icons.cancel_outlined,
      handSign: 'U',
    ),
    _Phrase(
      phrase: 'Help',
      category: 'Emergency',
      description: 'Place a fist on the open palm of your other hand and raise both hands upward.',
      icon: Icons.sos,
      handSign: 'A',
    ),
    _Phrase(
      phrase: 'I Love You',
      category: 'Emotion',
      description: 'Extend your thumb, index finger, and pinky while keeping middle and ring fingers down.',
      icon: Icons.favorite,
      handSign: 'Y',
    ),
    _Phrase(
      phrase: 'Good Morning',
      category: 'Greeting',
      description: 'Sign "Good" (flat hand from chin forward) then "Morning" (arm rises like the sun).',
      icon: Icons.wb_sunny,
      handSign: 'B',
    ),
    _Phrase(
      phrase: 'How Are You?',
      category: 'Greeting',
      description: 'Point to the person, then curve both hands in front of your chest and move them up and outward.',
      icon: Icons.question_mark,
      handSign: '1',
    ),
    _Phrase(
      phrase: 'My Name Is...',
      category: 'Introduction',
      description: 'Point to yourself, then tap your extended index and middle fingers of each hand together twice (H handshape).',
      icon: Icons.badge,
      handSign: 'H',
    ),
    _Phrase(
      phrase: 'Water',
      category: 'Needs',
      description: 'Make a W with three fingers and tap it to your chin twice.',
      icon: Icons.water_drop,
      handSign: 'W',
    ),
    _Phrase(
      phrase: 'Food / Eat',
      category: 'Needs',
      description: 'Bring your flattened O hand (fingertips touching thumb) to your mouth repeatedly.',
      icon: Icons.restaurant,
      handSign: 'O',
    ),
    _Phrase(
      phrase: 'Goodbye',
      category: 'Greeting',
      description: 'Open and close your fingers against your palm repeatedly, like a waving motion.',
      icon: Icons.back_hand,
      handSign: '5',
    ),
    _Phrase(
      phrase: 'Friend',
      category: 'Relationship',
      description: 'Hook your index fingers together, then reverse them and hook again.',
      icon: Icons.people,
      handSign: 'X',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final categories = _phrases.map((p) => p.category).toSet().toList();

    return DefaultTabController(
      length: categories.length + 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Common Phrases'),
          centerTitle: true,
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(text: 'All'),
              ...categories.map((c) => Tab(text: c)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PhraseList(phrases: _phrases),
            ...categories.map(
              (c) => _PhraseList(
                phrases: _phrases.where((p) => p.category == c).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Phrase {
  final String phrase;
  final String category;
  final String description;
  final IconData icon;
  final String handSign;

  const _Phrase({
    required this.phrase,
    required this.category,
    required this.description,
    required this.icon,
    required this.handSign,
  });
}

class _PhraseList extends StatelessWidget {
  final List<_Phrase> phrases;

  const _PhraseList({required this.phrases});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: phrases.length,
      itemBuilder: (context, index) {
        final p = phrases[index];
        return _PhraseCard(phrase: p);
      },
    );
  }
}

class _PhraseCard extends StatefulWidget {
  final _Phrase phrase;

  const _PhraseCard({required this.phrase});

  @override
  State<_PhraseCard> createState() => _PhraseCardState();
}

class _PhraseCardState extends State<_PhraseCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = widget.phrase;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: _expanded ? 4 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: HandSignWidget(
                      sign: p.handSign,
                      size: 40,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.phrase,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            p.category,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.front_hand, size: 20, color: theme.colorScheme.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            p.description,
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 250),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
