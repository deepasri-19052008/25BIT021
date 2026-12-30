import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/conversation_scenarios.dart';
import '../data/learning_progress.dart';
import '../services/pronunciation_service.dart';
import '../widgets/wordiva_ui.dart';
import 'practice/interview_screen.dart';
import 'practice/speaking_screen.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    required this.progress,
    this.onSearch,
    super.key,
  });

  final LearningProgressStore progress;
  final ValueChanged<String>? onSearch;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  ConversationScenario? _scenario;
  int _turnIndex = 0;
  int? _selectedReply;
  int _score = 0;
  final List<bool> _results = [];
  bool _completed = false;

  void _start(ConversationScenario scenario) {
    setState(() {
      _scenario = scenario;
      _turnIndex = 0;
      _selectedReply = null;
      _score = 0;
      _results.clear();
      _completed = false;
    });
  }

  void _select(int index) {
    final scenario = _scenario;
    if (scenario == null || _selectedReply != null) return;
    final reply = scenario.turns[_turnIndex].replies[index];
    setState(() {
      _selectedReply = index;
      if (reply.isNatural) _score++;
      _results.add(reply.isNatural);
    });
  }

  void _continue() {
    final scenario = _scenario;
    if (scenario == null) return;
    if (_turnIndex == scenario.turns.length - 1) {
      setState(() => _completed = true);
      widget.progress.recordPractice(scenario.title);
      return;
    }
    setState(() {
      _turnIndex++;
      _selectedReply = null;
    });
  }

  void _exit() => setState(() {
    _scenario = null;
    _selectedReply = null;
    _completed = false;
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scenario = _scenario;
    Widget conversation;
    if (scenario == null) {
      conversation = _ScenarioList(onStart: _start);
    } else if (_completed) {
      conversation = _CompletionCard(
        scenario: scenario,
        score: _score,
        results: _results,
        onRetry: () => _start(scenario),
        onExit: _exit,
        onSearch: widget.onSearch,
      );
    } else {
      conversation = _ConversationView(
        scenario: scenario,
        turnIndex: _turnIndex,
        selectedReply: _selectedReply,
        results: _results,
        onSelect: _select,
        onContinue: _continue,
        onExit: _exit,
        onSearch: widget.onSearch,
      );
    }
    return DefaultTabController(
      length: 3,
      child: WordivaScaffoldBackdrop(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    gradient: WordivaGradients.cardAccent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: scheme.onSurfaceVariant,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                  tabs: const [
                    Tab(
                      text: 'Conversations',
                      icon: Icon(Icons.forum_outlined, size: 18),
                    ),
                    Tab(
                      text: 'Speaking',
                      icon: Icon(Icons.mic_none_rounded, size: 18),
                    ),
                    Tab(
                      text: 'Interview',
                      icon: Icon(Icons.business_center_outlined, size: 18),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  conversation,
                  SpeakingScreen(
                    progress: widget.progress,
                    onSearch: widget.onSearch,
                  ),
                  InterviewScreen(
                    progress: widget.progress,
                    onSearch: widget.onSearch,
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

class _ScenarioList extends StatelessWidget {
  const _ScenarioList({required this.onStart});

  final ValueChanged<ConversationScenario> onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        const WordivaHeroBanner(
          eyebrow: 'COMMUNICATION PRACTICE',
          icon: Icons.forum_rounded,
          title: 'Everyday conversations',
          subtitle:
              'Choose a real-life situation, pick the most natural reply, and learn why it works.',
        ).animate().fade(duration: 280.ms).slideY(begin: 0.04, end: 0),
        const SizedBox(height: 18),
        for (var index = 0; index < conversationScenarios.length; index++) ...[
          Builder(
            builder: (context) {
              final scenario = conversationScenarios[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: WordivaElevatedCard(
                  onTap: () => onStart(scenario),
                  padding: const EdgeInsets.all(16),
                  radius: 20,
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: WordivaGradients.softTint(scheme),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          scenario.icon,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              scenario.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              scenario.subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            WordivaPillBadge(
                              label: '${scenario.turns.length} turns',
                              icon: Icons.chat_bubble_outline_rounded,
                              backgroundColor: scheme.primaryContainer,
                              foregroundColor: scheme.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ),
              )
                  .animate(delay: (index * 40).ms)
                  .fade()
                  .slideY(begin: 0.04, end: 0);
            },
          ),
        ],
      ],
    );
  }
}

class _ConversationView extends StatelessWidget {
  const _ConversationView({
    required this.scenario,
    required this.turnIndex,
    required this.selectedReply,
    required this.results,
    required this.onSelect,
    required this.onContinue,
    required this.onExit,
    required this.onSearch,
  });

  final ConversationScenario scenario;
  final int turnIndex;
  final int? selectedReply;
  final List<bool> results;
  final ValueChanged<int> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onExit;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final turn = scenario.turns[turnIndex];
    final reply = selectedReply == null ? null : turn.replies[selectedReply!];
    final lastTurn = turnIndex == scenario.turns.length - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        WordivaElevatedCard(
          padding: const EdgeInsets.all(14),
          radius: 20,
          child: Column(
            children: [
              Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'All scenarios',
                    onPressed: onExit,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scenario.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Turn ${turnIndex + 1} of ${scenario.turns.length}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  WordivaPillBadge(
                    label:
                        '${results.where((r) => r).length}/${scenario.turns.length} natural',
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (turnIndex + 1) / scenario.turns.length,
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < turnIndex; i++) ...[
          _ChatBubble(
            speaker: scenario.turns[i].speaker,
            text: scenario.turns[i].line,
            isUser: false,
          ),
          if (i < results.length && results[i])
            _ChatBubble(
              speaker: 'You',
              text: scenario.turns[i].replies
                  .firstWhere((item) => item.isNatural)
                  .text,
              isUser: true,
            ),
          const SizedBox(height: 10),
        ],
        _ChatBubble(
          speaker: turn.speaker,
          text: turn.line,
          isUser: false,
        ).animate().fade(duration: 220.ms).slideX(begin: -0.03, end: 0),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: WordivaGradients.softTint(scheme),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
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
                  Icons.auto_awesome,
                  size: 17,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Key phrase: ${turn.keyPhrase}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Listen to phrase',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.volume_up_outlined,
                            size: 18,
                            color: scheme.primary,
                          ),
                          onPressed: () => PronunciationService.instance
                              .speak(turn.keyPhrase),
                        ),
                        if (onSearch != null)
                          IconButton(
                            tooltip: 'Look up phrase',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: scheme.primary,
                            ),
                            onPressed: () => onSearch!(turn.keyPhrase),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      turn.tip,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Choose the most natural reply',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < turn.replies.length; i++) ...[
          _ReplyOption(
            letter: String.fromCharCode(65 + i),
            text: turn.replies[i].text,
            selected: selectedReply == i,
            isNatural: turn.replies[i].isNatural,
            showResult: selectedReply != null,
            onTap: selectedReply == null ? () => onSelect(i) : null,
          ),
          const SizedBox(height: 9),
        ],
        if (reply != null) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: reply.isNatural
                  ? WordivaPalette.successContainer(context)
                  : scheme.errorContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (reply.isNatural
                        ? WordivaPalette.successAccent(context)
                        : scheme.error)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  reply.isNatural
                      ? Icons.check_circle_rounded
                      : Icons.tips_and_updates_rounded,
                  color: reply.isNatural
                      ? WordivaPalette.onSuccessContainer(context)
                      : scheme.onErrorContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    reply.feedback,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: reply.isNatural
                          ? WordivaPalette.onSuccessContainer(context)
                          : scheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fade(duration: 220.ms),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onContinue,
            icon: Icon(
              lastTurn ? Icons.flag_rounded : Icons.arrow_forward_rounded,
            ),
            label: Text(lastTurn ? 'Finish practice' : 'Continue'),
          ),
        ],
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.speaker,
    required this.text,
    required this.isUser,
  });

  final String speaker;
  final String text;
  final bool isUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isUser ? WordivaGradients.cardAccent : null,
          color: isUser ? null : scheme.surfaceContainerLow,
          border: isUser
              ? null
              : Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          boxShadow: Theme.of(context).brightness == Brightness.dark
              ? null
              : [
                  BoxShadow(
                    color: WordivaPalette.deepNavy.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              speaker,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isUser
                    ? Colors.white.withValues(alpha: 0.85)
                    : scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isUser ? Colors.white : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () => PronunciationService.instance.speak(text),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.volume_up_outlined,
                    size: 16,
                    color: isUser
                        ? Colors.white.withValues(alpha: 0.88)
                        : scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyOption extends StatelessWidget {
  const _ReplyOption({
    required this.letter,
    required this.text,
    required this.selected,
    required this.isNatural,
    required this.showResult,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final bool isNatural;
  final bool showResult;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final successColor = WordivaPalette.successAccent(context);
    final color = !showResult
        ? scheme.surfaceContainerLow
        : selected && isNatural
        ? WordivaPalette.successContainer(context)
        : selected
        ? scheme.errorContainer
        : isNatural
        ? WordivaPalette.successContainer(context).withValues(alpha: 0.55)
        : scheme.surfaceContainerLow;
    final borderColor = !showResult
        ? null
        : isNatural
        ? successColor
        : selected
        ? scheme.error
        : null;
    return WordivaElevatedCard(
      onTap: onTap,
      color: color,
      borderColor: borderColor,
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: showResult && isNatural
                  ? successColor
                  : showResult && selected
                  ? scheme.error
                  : scheme.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: showResult && (isNatural || selected)
                    ? Colors.white
                    : scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
          if (showResult && (selected || isNatural))
            Icon(
              isNatural ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: isNatural ? successColor : scheme.error,
              size: 20,
            ),
        ],
      ),
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({
    required this.scenario,
    required this.score,
    required this.results,
    required this.onRetry,
    required this.onExit,
    required this.onSearch,
  });

  final ConversationScenario scenario;
  final int score;
  final List<bool> results;
  final VoidCallback onRetry;
  final VoidCallback onExit;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final successColor = WordivaPalette.successAccent(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        WordivaHeroBanner(
          eyebrow: 'CONVERSATION COMPLETE',
          icon: Icons.chat_bubble_outline_rounded,
          title: '$score of ${scenario.turns.length} natural replies',
          subtitle: scenario.title,
          bottom: const WordivaPillBadge(
            label: '+20 XP earned',
            icon: Icons.bolt_rounded,
            backgroundColor: Color(0x28FFFFFF),
            foregroundColor: Colors.white,
          ),
        ).animate().fade(duration: 300.ms).slideY(begin: 0.04, end: 0),
        const SizedBox(height: 20),
        Text(
          'Useful phrases',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < scenario.turns.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WordivaElevatedCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              radius: 18,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  results[i] ? Icons.check_circle_rounded : Icons.info_outline,
                  color: results[i] ? successColor : scheme.primary,
                ),
                title: Text(
                  scenario.turns[i].keyPhrase,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(scenario.turns[i].tip),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Listen',
                      onPressed: () => PronunciationService.instance
                          .speak(scenario.turns[i].keyPhrase),
                      icon: const Icon(Icons.volume_up_outlined, size: 19),
                    ),
                    if (onSearch != null)
                      IconButton(
                        tooltip: 'Look up phrase',
                        onPressed: () => onSearch!(scenario.turns[i].keyPhrase),
                        icon: const Icon(Icons.search_rounded, size: 19),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onExit,
                icon: const Icon(Icons.list_rounded),
                label: const Text('Scenarios'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Practise again'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
