import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/pronunciation_service.dart';

class WordDetailCard extends StatefulWidget {
  const WordDetailCard({
    required this.entry,
    required this.isFavorite,
    required this.onFavoritePressed,
    this.onWordSelected,
    this.onPracticeSpeaking,
    super.key,
  });

  final WordEntry entry;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;
  final ValueChanged<String>? onWordSelected;
  final ValueChanged<String>? onPracticeSpeaking;

  @override
  State<WordDetailCard> createState() => _WordDetailCardState();
}

class _WordDetailCardState extends State<WordDetailCard> {
  bool _playingAudio = false;
  Timer? _playingTimer;

  @override
  void dispose() {
    _playingTimer?.cancel();
    unawaited(PronunciationService.instance.stopSpeaking());
    super.dispose();
  }

  Future<void> _playPronunciation() async {
    setState(() => _playingAudio = true);
    _playingTimer?.cancel();
    await PronunciationService.instance.playPronunciation(
      audioUrl: widget.entry.audioUrl,
      fallbackText: widget.entry.word,
    );
    _playingTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _playingAudio = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = widget.entry;
    final partsOfSpeech = entry.partsOfSpeech;
    final synonyms = entry.synonyms;
    final antonyms = entry.antonyms;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          Text(
                            entry.word,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (entry.isOffline)
                            Chip(
                              avatar: const Icon(
                                Icons.offline_pin_outlined,
                                size: 16,
                              ),
                              label: const Text('Offline ready'),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (entry.phonetic != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                entry.phonetic!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          else
                            Text(
                              'Pronunciation: ${entry.word}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          for (final pos in partsOfSpeech)
                            Chip(
                              label: Text(pos),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Play pronunciation',
                  onPressed: _playingAudio ? null : _playPronunciation,
                  icon: Icon(
                    _playingAudio ? Icons.graphic_eq : Icons.volume_up_outlined,
                  ),
                ).animate(target: _playingAudio ? 1 : 0).scale(
                  duration: 450.ms,
                  curve: Curves.easeInOut,
                ),
                IconButton(
                  tooltip: widget.isFavorite
                      ? 'Remove favourite'
                      : 'Save favourite',
                  onPressed: widget.onFavoritePressed,
                  icon: Icon(
                    widget.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                    color: widget.isFavorite ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
            ),
            if (widget.onPracticeSpeaking != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      widget.onPracticeSpeaking!(entry.word),
                  icon: const Icon(Icons.mic_none, size: 18),
                  label: const Text('Practise saying it'),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withValues(
                  alpha: 0.5,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Simple explanation',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          entry.effectiveSimpleExplanation,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (var index = 0; index < entry.meanings.length; index++)
              _MeaningSection(
                meaning: entry.meanings[index],
                number: index + 1,
              ),
            const SizedBox(height: 8),
            _WordTags(
              label: 'Synonyms',
              values: synonyms,
              emptyText: 'No synonyms listed for this word.',
              onSelected: widget.onWordSelected,
            ),
            const SizedBox(height: 12),
            _WordTags(
              label: 'Antonyms',
              values: antonyms,
              emptyText: 'No direct antonyms listed for this word.',
              onSelected: widget.onWordSelected,
            ),
          ],
        ),
      ),
    );
  }
}

class _MeaningSection extends StatelessWidget {
  const _MeaningSection({required this.meaning, required this.number});

  final WordMeaning meaning;
  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 25,
                height: 25,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                meaning.partOfSpeech,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final definition in meaning.definitions)
            Padding(
              padding: const EdgeInsets.only(left: 34, bottom: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(definition.text, style: theme.textTheme.bodyLarge),
                  if (definition.example != null &&
                      definition.example!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        '“${definition.example}”',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WordTags extends StatelessWidget {
  const _WordTags({
    required this.label,
    required this.values,
    required this.emptyText,
    this.onSelected,
  });

  final String label;
  final List<String> values;
  final String emptyText;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        const SizedBox(height: 7),
        if (values.isEmpty)
          Text(
            emptyText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 7,
            runSpacing: 4,
            children: values
                .map(
                  (value) => onSelected == null
                      ? Chip(
                          label: Text(value),
                          visualDensity: VisualDensity.compact,
                        )
                      : ActionChip(
                          label: Text(value),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onSelected!(value),
                        ),
                )
                .toList(),
          ),
      ],
    );
  }
}
