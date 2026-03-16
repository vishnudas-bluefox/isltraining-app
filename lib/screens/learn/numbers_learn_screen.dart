import 'package:flutter/material.dart';
import '../../widgets/hand_sign_widget.dart';

class NumbersLearnScreen extends StatefulWidget {
  const NumbersLearnScreen({super.key});

  @override
  State<NumbersLearnScreen> createState() => _NumbersLearnScreenState();
}

class _NumbersLearnScreenState extends State<NumbersLearnScreen> {
  int _currentPage = 0;
  final _controller = PageController();

  static const _numbers = [
    _NumberSign(
      number: '0',
      description: 'Make an O shape by touching all fingertips to the thumb.',
      tip: 'Similar to the letter O in fingerspelling.',
    ),
    _NumberSign(
      number: '1',
      description: 'Extend only the index finger, keeping all other fingers in a fist.',
      tip: 'Point your index finger straight up.',
    ),
    _NumberSign(
      number: '2',
      description: 'Extend the index and middle fingers in a V shape.',
      tip: 'Like making a peace sign.',
    ),
    _NumberSign(
      number: '3',
      description: 'Extend the thumb, index, and middle fingers while keeping ring and pinky folded.',
      tip: 'Thumb sticks out to the side.',
    ),
    _NumberSign(
      number: '4',
      description: 'Extend all four fingers (index, middle, ring, pinky) with thumb folded across the palm.',
      tip: 'Keep fingers together or slightly apart.',
    ),
    _NumberSign(
      number: '5',
      description: 'Spread all five fingers open with palm facing forward.',
      tip: 'An open hand wave position.',
    ),
    _NumberSign(
      number: '6',
      description: 'Extend the thumb and pinky finger, fold the middle three fingers down. Then tap pinky to thumb.',
      tip: 'Touch your pinky to your thumb.',
    ),
    _NumberSign(
      number: '7',
      description: 'Extend the thumb and ring finger, fold the other fingers. Tap ring finger to thumb.',
      tip: 'Touch your ring finger to your thumb.',
    ),
    _NumberSign(
      number: '8',
      description: 'Extend the thumb and middle finger, fold the others. Tap middle finger to thumb.',
      tip: 'Touch your middle finger to your thumb.',
    ),
    _NumberSign(
      number: '9',
      description: 'Extend the thumb and index finger, fold the others. Tap index finger to thumb.',
      tip: 'Touch your index finger to your thumb.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('ISL Numbers'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_currentPage + 1}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  ' / ${_numbers.length}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          LinearProgressIndicator(
            value: (_currentPage + 1) / _numbers.length,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: const Color(0xFF06B6D4),
            minHeight: 3,
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _numbers.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, index) {
                final item = _numbers[index];
                return _NumberCard(item: item);
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Previous'),
                      ),
                    )
                  else
                    const Spacer(),
                  const SizedBox(width: 12),
                  if (_currentPage < _numbers.length - 1)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                      ),
                    )
                  else
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.check),
                        label: const Text('Done'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberSign {
  final String number;
  final String description;
  final String tip;

  const _NumberSign({
    required this.number,
    required this.description,
    required this.tip,
  });
}

class _NumberCard extends StatelessWidget {
  final _NumberSign item;

  const _NumberCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          HandSignImageCard(
            sign: item.number,
            size: 180,
            gradientColors: const [Color(0xFF06B6D4), Color(0xFF0EA5E9)],
          ),
          const SizedBox(height: 28),
          Text(
            'Number ${item.number}',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.front_hand, color: theme.colorScheme.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.description,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.amber[700], size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.tip,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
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
