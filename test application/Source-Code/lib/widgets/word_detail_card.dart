import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/word_entry.dart';
import '../services/pronunciation_service.dart';
import 'wordiva_ui.dart';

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

  @override
  void dispose() {
    unawaited(PronunciationService.instance.stopSpeaking());
    super.dispose();
  }

  Future<void> _playPronunciation() async {
    if (_playingAudio) return;
    setState(() => _playingAudio = true);
    final ok = await PronunciationService.instance.playPronunciation(
      audioUrl: widget.entry.audioUrl,
      fallbackText: widget.entry.word,
    );
    if (!mounted) return;
    setState(() => _playingAudio = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pronunciation is not available right now. Check your device TTS or volume.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entry = widget.entry;
    final partsOfSpeech = entry.partsOfSpeech;
    final synonyms = entry.synonyms;
    final antonyms = entry.antonyms;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.52),
        ),
        boxShadow: Theme.of(context).brightness == Brightness.dark
            ? null
            : [
                BoxShadow(
                  color: WordivaPalette.deepNavy.withValues(alpha: 0.07),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 22, 18, 20),
            decoration: const BoxDecoration(gradient: WordivaGradients.hero),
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
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              if (entry.isOffline)
                                const WordivaPillBadge(
                                  label: 'Offline ready',
                                  icon: Icons.offline_pin_outlined,
                                  backgroundColor: Color(0x28FFFFFF),
                                  foregroundColor: Colors.white,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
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
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    entry.phonetic!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              else
                                Text(
                                  'Pronunciation: ${entry.word}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              for (final pos in partsOfSpeech)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    pos,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Play pronunciation',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: WordivaPalette.deepNavy,
                      ),
                      onPressed: _playingAudio ? null : _playPronunciation,
                      icon: Icon(
                        _playingAudio
                            ? Icons.graphic_eq_rounded
                            : Icons.volume_up_rounded,
                      ),
                    ).animate(target: _playingAudio ? 1 : 0).scale(
                      duration: 450.ms,
                      curve: Curves.easeInOut,
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      tooltip: widget.isFavorite
                          ? 'Remove favourite'
                          : 'Save favourite',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: widget.onFavoritePressed,
                      icon: Icon(
                        widget.isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                    ),
                  ],
                ),
                if (widget.onPracticeSpeaking != null) ...[
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.42),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => widget.onPracticeSpeaking!(entry.word),
                    icon: const Icon(Icons.mic_none_rounded, size: 18),
                    label: const Text('Practise saying it'),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: WordivaGradients.softTint(scheme),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 18,
                          color: scheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SIMPLE EXPLANATION',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.effectiveSimpleExplanation,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                for (var index = 0; index < entry.meanings.length; index++)
                  _MeaningSection(
                    meaning: entry.meanings[index],
                    number: index + 1,
                  ),
                const Divider(height: 22),
                _WordTags(
                  label: 'Synonyms',
                  icon: Icons.sync_alt_rounded,
                  values: synonyms,
                  emptyText: 'No synonyms listed for this word.',
                  tint: scheme.primaryContainer.withValues(alpha: 0.65),
                  onSelected: widget.onWordSelected,
                ),
                const SizedBox(height: 14),
                _WordTags(
                  label: 'Antonyms',
                  icon: Icons.compare_arrows_rounded,
                  values: antonyms,
                  emptyText: 'No direct antonyms listed for this word.',
                  tint: scheme.secondaryContainer.withValues(alpha: 0.72),
                  onSelected: widget.onWordSelected,
                ),
              ],
            ),
          ),
        ],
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
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: WordivaGradients.cardAccent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  meaning.partOfSpeech,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final definition in meaning.definitions)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 12),
              child: Container(
                padding: const EdgeInsets.only(left: 14),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: scheme.secondary.withValues(alpha: 0.35),
                      width: 2.5,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(definition.text, style: theme.textTheme.bodyLarge),
                    if (definition.example != null &&
                        definition.example!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '“${definition.example}”',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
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

class _WordTags extends StatelessWidget {
  const _WordTags({
    required this.label,
    required this.icon,
    required this.values,
    required this.emptyText,
    required this.tint,
    this.onSelected,
  });

  final String label;
  final IconData icon;
  final List<String> values;
  final String emptyText;
  final Color tint;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: scheme.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (values.isEmpty)
          Text(
            emptyText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: values
                .map(
                  (value) => onSelected == null
                      ? Chip(
                          label: Text(value),
                          backgroundColor: tint,
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                        )
                      : ActionChip(
                          label: Text(value),
                          backgroundColor: tint,
                          side: BorderSide.none,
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
