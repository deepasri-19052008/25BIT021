import 'dart:async';
import 'dart:convert';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/interview_prep.dart';
import '../../data/learning_progress.dart';
import '../../services/pronunciation_service.dart';
import 'speaking_screen.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({
    required this.progress,
    this.onSearch,
    super.key,
  });

  final LearningProgressStore progress;
  final ValueChanged<String>? onSearch;

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  static const _reviewedKey = 'interview_reviewed_ids';

  String _category = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _filter = '';
  String? _expandedId;
  Set<String> _reviewed = {};

  @override
  void initState() {
    super.initState();
    _loadReviewed();
  }

  @override
  void dispose() {
    _searchController.dispose();
    unawaited(PronunciationService.instance.stopSpeaking());
    super.dispose();
  }

  void _loadReviewed() {
    final raw = widget.progress.getString(_reviewedKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _reviewed = decoded.whereType<String>().toSet();
      }
    } catch (_) {}
  }

  Future<void> _toggleReviewed(String id) async {
    setState(() {
      if (_reviewed.contains(id)) {
        _reviewed.remove(id);
      } else {
        _reviewed.add(id);
        widget.progress.recordPractice('Interview: $id');
      }
    });
    await widget.progress.setString(
      _reviewedKey,
      jsonEncode(_reviewed.toList()),
    );
  }

  List<InterviewQuestion> get _questions {
    return interviewQuestions.where((question) {
      final matchesCategory =
          _category == 'All' || question.category == _category;
      final query = _filter.toLowerCase().trim();
      final matchesQuery = query.isEmpty ||
          question.question.toLowerCase().contains(query) ||
          question.keyPhrases
              .any((phrase) => phrase.toLowerCase().contains(query));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _openSpeaking(InterviewQuestion question) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpeakingScreen(
          progress: widget.progress,
          initialText: question.modelAnswer,
          initialTitle: question.question,
          onSearch: widget.onSearch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final questions = _questions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.business_center_outlined,
                      color: scheme.onPrimary),
                  const SizedBox(width: 8),
                  Text(
                    'Interview preparation',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Master common questions with STAR answers, model phrasing, and voice practice.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimary.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 16, color: scheme.onPrimary),
                  const SizedBox(width: 6),
                  Text(
                    '${_reviewed.length} of ${interviewQuestions.length} questions reviewed',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ).animate().fade(duration: 300.ms).slideY(begin: 0.05, end: 0),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _filter = value),
          decoration: InputDecoration(
            hintText: 'Search interview questions or phrases',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _filter.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _filter = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: interviewCategories
                .map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) =>
                          setState(() => _category = category),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        if (questions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No questions matched your search.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          for (final question in questions)
            _QuestionCard(
              question: question,
              expanded: _expandedId == question.id,
              reviewed: _reviewed.contains(question.id),
              onToggleExpand: () => setState(
                () => _expandedId =
                    _expandedId == question.id ? null : question.id,
              ),
              onToggleReviewed: () => _toggleReviewed(question.id),
              onListen: () =>
                  PronunciationService.instance.speak(question.modelAnswer),
              onPractice: () => _openSpeaking(question),
              onSearch: widget.onSearch,
            ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.expanded,
    required this.reviewed,
    required this.onToggleExpand,
    required this.onToggleReviewed,
    required this.onListen,
    required this.onPractice,
    required this.onSearch,
  });

  final InterviewQuestion question;
  final bool expanded;
  final bool reviewed;
  final VoidCallback onToggleExpand;
  final VoidCallback onToggleReviewed;
  final VoidCallback onListen;
  final VoidCallback onPractice;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: reviewed
                          ? scheme.primaryContainer
                          : scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      reviewed ? Icons.check_circle : Icons.record_voice_over,
                      color: reviewed
                          ? scheme.onPrimaryContainer
                          : scheme.onSecondaryContainer,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          question.category.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          question.question,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoLine(
                    icon: Icons.info_outline,
                    label: 'Why they ask',
                    text: question.whyAsked,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome,
                                size: 17,
                                color: scheme.onPrimaryContainer),
                            const SizedBox(width: 6),
                            Text(
                              'Model answer',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          question.modelAnswer,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'STAR structure',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final step in [
                    ('S', 'Situation', question.situation),
                    ('T', 'Task', question.task),
                    ('A', 'Action', question.action),
                    ('R', 'Result', question.result),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: scheme.secondaryContainer,
                            child: Text(
                              step.$1,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurface,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${step.$2}: ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextSpan(text: step.$3),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    'Key vocabulary',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 7,
                    children: question.keyPhrases
                        .map(
                          (word) => ActionChip(
                            label: Text(word),
                            visualDensity: VisualDensity.compact,
                            onPressed: onSearch == null
                                ? null
                                : () => onSearch!(word),
                          ),
                        )
                        .toList(),
                  ),
                  if (question.followUp != null) ...[
                    const SizedBox(height: 10),
                    _InfoLine(
                      icon: Icons.question_answer_outlined,
                      label: 'Possible follow-up',
                      text: question.followUp!,
                    ),
                  ],
                  const SizedBox(height: 8),
                  _InfoLine(
                    icon: Icons.tips_and_updates_outlined,
                    label: 'Coach tip',
                    text: question.tip,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: onListen,
                        icon: const Icon(Icons.volume_up_outlined, size: 18),
                        label: const Text('Listen'),
                      ),
                      OutlinedButton.icon(
                        onPressed: onToggleReviewed,
                        icon: Icon(
                          reviewed
                              ? Icons.check_circle
                              : Icons.check_circle_outline,
                          size: 18,
                        ),
                        label: Text(
                          reviewed ? 'Reviewed' : 'Mark reviewed',
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: onPractice,
                        icon: const Icon(Icons.mic_none, size: 18),
                        label: const Text('Practise answering'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate().fade(duration: 220.ms);
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.text,
  });

  final IconData icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
