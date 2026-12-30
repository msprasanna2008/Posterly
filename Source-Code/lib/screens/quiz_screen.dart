import 'package:material_ui/material_ui.dart';

import '../models/quiz_result.dart';
import '../models/safety_topic.dart';
import '../state/app_scope.dart';
import '../themes/app_spacing.dart';
import '../widgets/empty_state.dart';
import 'quiz_result_screen.dart';

/// A multiple-choice quiz built from the bundled safety questions.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, int> _answers = <String, int>{};
  int _currentIndex = 0;

  void _selectAnswer(String questionId, int optionIndex) {
    setState(() => _answers[questionId] = optionIndex);
  }

  void _previous() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    }
  }

  void _next(int questionCount) {
    if (_currentIndex < questionCount - 1) {
      setState(() => _currentIndex++);
    }
  }

  Future<void> _submit(List<QuizQuestion> questions) async {
    final result = QuizResult(
      questions: questions,
      answers: Map<String, int>.from(_answers),
    );
    final retry = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => QuizResultScreen(result: result),
      ),
    );
    if (!mounted) {
      return;
    }
    if (retry == true) {
      setState(() {
        _answers.clear();
        _currentIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = AppScope.of(context);
    final questions = controller.quizQuestions;

    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const EmptyState(
          icon: Icons.quiz_outlined,
          title: 'No quiz questions available',
          message: 'Quiz questions will appear here once content is loaded.',
        ),
      );
    }

    final index = _currentIndex.clamp(0, questions.length - 1);
    final question = questions[index];
    final selectedOption = _answers[question.id];
    final isLast = index == questions.length - 1;
    final answeredCount = _answers.length;
    final allAnswered = answeredCount == questions.length;
    final topic = controller.content?.topicById(question.topicId);

    return Scaffold(
      appBar: AppBar(title: const Text('Safety quiz')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    'Question ${index + 1} of ${questions.length}',
                    key: const Key('quiz-progress-label'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    '$answeredCount answered',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              child: LinearProgressIndicator(
                value: (index + 1) / questions.length,
                minHeight: 8,
                semanticsLabel: 'Quiz question progress',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('quiz-scroll-view'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (topic != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Text(
                          topic.category.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Semantics(
                      header: true,
                      child: Text(
                        question.prompt,
                        key: const Key('quiz-prompt'),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (var i = 0; i < question.options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.md,
                        ),
                        child: _QuizOptionTile(
                          tileKey: Key('quiz-option-${question.id}-$i'),
                          index: i,
                          option: question.options[i],
                          selected: selectedOption == i,
                          onTap: () =>
                              _selectAnswer(question.id, i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                allAnswered
                    ? 'All questions answered. You can submit the quiz.'
                    : 'Answer all ${questions.length} questions to submit.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('quiz-previous-button'),
                    onPressed: index == 0 ? null : _previous,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: isLast
                      ? FilledButton.icon(
                          key: const Key('quiz-submit-button'),
                          onPressed: allAnswered
                              ? () => _submit(questions)
                              : null,
                          icon: const Icon(Icons.fact_check_rounded),
                          label: const Text('Submit'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                        )
                      : FilledButton.icon(
                          key: const Key('quiz-next-button'),
                          onPressed: () => _next(questions.length),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Next'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  const _QuizOptionTile({
    required this.tileKey,
    required this.index,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final Key tileKey;
  final int index;
  final String option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: 'Option ${index + 1}: $option',
      child: Material(
        color: selected
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall + 2),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: tileKey,
          onTap: onTap,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      option,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: selected
                            ? scheme.onSecondaryContainer
                            : scheme.onSurface,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
