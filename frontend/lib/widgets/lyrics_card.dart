import 'package:flutter/material.dart';

class LyricsCard extends StatefulWidget {
  const LyricsCard({super.key});

  @override
  State<LyricsCard> createState() => _LyricsCardState();
}

class _LyricsCardState extends State<LyricsCard> {
  bool _isExpanded = false;

  final String _mockLyrics = '''
I'm walking in the rain
Trying to wash away the pain
But it just won't go away
No, it just won't go away

And I'm looking for the sun
To shine its light on me
But it's nowhere to be found
No, it's nowhere to be found

(Chorus)
Oh, I'm lost in the dark
And I don't know where to turn
I need someone to guide me
I need someone to love me

I'm walking in the rain
Trying to wash away the pain
But it just won't go away
No, it just won't go away
''';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          height: _isExpanded ? MediaQuery.of(context).size.height * 0.6 : 150,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Lyrics',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_more : Icons.expand_less,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  physics: _isExpanded ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                  child: Text(
                    _mockLyrics,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      height: 2.0,
                      fontSize: _isExpanded ? 22 : 16,
                      fontWeight: _isExpanded ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
