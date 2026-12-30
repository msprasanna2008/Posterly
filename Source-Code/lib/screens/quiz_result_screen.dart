import 'package:material_ui/material_ui.dart';

import '../models/quiz_result.dart';
import '../models/safety_topic.dart';
import '../themes/app_spacing.dart';
import '../widgets/section_header.dart';

/// Shows the final score, every answer with its explanation, and a retry
/// button that resets the quiz.
class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({super.key, required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (result.fraction * 100).round();
    final missed = result.missedQuestions;

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz results')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: ExcludeSemantics(
                      child: Icon(
                        missed.isEmpty
                            ? Icons.emoji_events_rounded
                            : Icons.school_rounded,
                        size: 32,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    header: true,
                    child: Text(
                      result.headline,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${result.score} / ${result.total}',
                    key: const Key('quiz-result-score'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '$percent% correct',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    child: LinearProgressIndicator(
                      value: result.fraction,
                      minHeight: 10,
                      semanticsLabel: 'Quiz score',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'You answered ${result.score} of ${result.total} '
                    'questions correctly.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(
            title: missed.isEmpty
                ? 'All answers correct'
                : 'Review your answers',
            icon: missed.isEmpty
                ? Icons.verified_rounded
                : Icons.fact_check_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          if (missed.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Perfect score! You did not miss any questions.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'You missed ${missed.length} '
              'question${missed.length == 1 ? '' : 's'}. '
              'Review the correct answers and explanations below.',
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < result.questions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _QuestionReviewCard(
                index: i + 1,
                question: result.questions[i],
                result: result,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const Key('quiz-retry-button'),
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry quiz'),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const Key('quiz-done-button'),
            onPressed: () => Navigator.of(context).pop(false),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

class _QuestionReviewCard extends StatelessWidget {
  const _QuestionReviewCard({
    required this.index,
    required this.question,
    required this.result,
  });

  final int index;
  final QuizQuestion question;
  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final correct = result.isCorrect(question);
    final selected = result.selectedFor(question);
    final statusColor = correct ? scheme.primary : scheme.error;
    final statusContainer = correct
        ? scheme.primaryContainer
        : scheme.errorContainer;
    final onStatus = correct ? scheme.onPrimaryContainer : scheme.onErrorContainer;

    return Card(
      key: Key('review-${question.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: statusContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: ExcludeSemantics(
                    child: Icon(
                      correct
                          ? Icons.check_rounded
                          : Icons.close_rounded,
                      size: 18,
                      color: onStatus,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    label: 'Question $index. ${question.prompt}. '
                        '${correct ? 'Correct' : 'Incorrect'}.',
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Question $index',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            question.prompt,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _AnswerLine(
              label: 'Your answer',
              value: selected == null
                  ? 'Not answered'
                  : question.options[selected],
              valueColor: correct ? scheme.onSurface : scheme.error,
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            _AnswerLine(
              label: 'Correct answer',
              value: question.correctAnswer,
              valueColor: scheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      question.explanation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
