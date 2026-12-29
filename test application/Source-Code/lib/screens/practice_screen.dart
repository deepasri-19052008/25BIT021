import 'package:material_ui/material_ui.dart';

import '../data/conversation_scenarios.dart';
import '../data/learning_progress.dart';
import '../services/pronunciation_service.dart';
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
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Conversations', icon: Icon(Icons.forum_outlined)),
              Tab(text: 'Speaking', icon: Icon(Icons.mic_none)),
              Tab(text: 'Interview', icon: Icon(Icons.business_center_outlined)),
            ],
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
        Text('Communication practice', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 5),
        Text(
          'Choose a real-life situation and practise natural replies.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outlined,
                  color: scheme.onPrimaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Pick the most natural response at each turn, then read the tip to learn why it works.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final scenario in conversationScenarios) ...[
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onStart(scenario),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(14),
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            scenario.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${scenario.turns.length} turns',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16,
                        color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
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
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'All scenarios',
              onPressed: onExit,
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scenario.title,
                    style: theme.textTheme.titleLarge?.copyWith(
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
            Text(
              '${results.where((r) => r).length}/${scenario.turns.length}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: (turnIndex + 1) / scenario.turns.length,
          minHeight: 6,
          borderRadius: BorderRadius.circular(99),
        ),
        const SizedBox(height: 20),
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
          const SizedBox(height: 12),
        ],
        _ChatBubble(
          speaker: turn.speaker,
          text: turn.line,
          isUser: false,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline,
                  size: 18, color: scheme.onSecondaryContainer),
              const SizedBox(width: 9),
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
                              fontWeight: FontWeight.w700,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Listen to phrase',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.volume_up_outlined,
                              size: 18,
                              color: scheme.onSecondaryContainer),
                          onPressed: () => PronunciationService.instance
                              .speak(turn.keyPhrase),
                        ),
                        if (onSearch != null)
                          IconButton(
                            tooltip: 'Look up phrase',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(Icons.search,
                                size: 18,
                                color: scheme.onSecondaryContainer),
                            onPressed: () => onSearch!(turn.keyPhrase),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      turn.tip,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Choose the most natural reply',
            style: theme.textTheme.titleMedium),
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: reply.isNatural
                  ? scheme.primaryContainer
                  : scheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  reply.isNatural ? Icons.check_circle : Icons.tips_and_updates,
                  color: reply.isNatural
                      ? scheme.onPrimaryContainer
                      : scheme.onErrorContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    reply.feedback,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: reply.isNatural
                          ? scheme.onPrimaryContainer
                          : scheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onContinue,
            icon: Icon(lastTurn ? Icons.flag : Icons.arrow_forward),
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
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
        decoration: BoxDecoration(
          color: isUser ? scheme.primary : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              speaker,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isUser
                    ? scheme.onPrimary.withValues(alpha: 0.85)
                    : scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isUser ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () =>
                    PronunciationService.instance.speak(text),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    Icons.volume_up_outlined,
                    size: 16,
                    color: isUser
                        ? scheme.onPrimary.withValues(alpha: 0.85)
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
    final color = !showResult
        ? scheme.surfaceContainerLow
        : selected && isNatural
        ? scheme.primaryContainer
        : selected
        ? scheme.errorContainer
        : isNatural
        ? scheme.primaryContainer.withValues(alpha: 0.45)
        : scheme.surfaceContainerLow;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(letter,
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface)),
              ),
              const SizedBox(width: 11),
              Expanded(child: Text(text)),
              if (showResult && (selected || isNatural))
                Icon(
                  isNatural ? Icons.check_circle : Icons.cancel,
                  color: isNatural ? scheme.primary : scheme.error,
                  size: 20,
                ),
            ],
          ),
        ),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(Icons.chat_bubble_outline,
                    size: 40, color: scheme.onPrimaryContainer),
                const SizedBox(height: 8),
                Text(
                  'Conversation complete!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$score of ${scenario.turns.length} natural replies',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Useful phrases', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        for (var i = 0; i < scenario.turns.length; i++) ...[
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                results[i] ? Icons.check_circle : Icons.info_outline,
                color: results[i] ? scheme.primary : scheme.onSurfaceVariant,
              ),
              title: Text(scenario.turns[i].keyPhrase,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(scenario.turns[i].tip),
              trailing: onSearch == null
                  ? null
                  : IconButton(
                      tooltip: 'Look up phrase',
                      onPressed: () => onSearch!(scenario.turns[i].keyPhrase),
                      icon: const Icon(Icons.search, size: 19),
                    ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onExit,
                icon: const Icon(Icons.list),
                label: const Text('Scenarios'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Practise again'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
