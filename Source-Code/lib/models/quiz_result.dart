import 'safety_topic.dart';

/// The outcome of submitting a quiz attempt.
class QuizResult {
  QuizResult({required this.questions, required Map<String, int> answers})
    : answers = Map.unmodifiable(answers);

  final List<QuizQuestion> questions;

  /// Maps question id to the selected option index.
  final Map<String, int> answers;

  int get total => questions.length;

  int get answeredCount =>
      questions.where((question) => answers.containsKey(question.id)).length;

  bool isAnswered(QuizQuestion question) => answers.containsKey(question.id);

  bool isCorrect(QuizQuestion question) =>
      answers[question.id] == question.correctIndex;

  int? selectedFor(QuizQuestion question) => answers[question.id];

  int get score => questions.where(isCorrect).length;

  double get fraction => total == 0 ? 0 : score / total;

  List<QuizQuestion> get missedQuestions =>
      questions.where((question) => !isCorrect(question)).toList(growable: false);

  List<QuizQuestion> get correctQuestions =>
      questions.where(isCorrect).toList(growable: false);

  /// A short, encouraging headline for the results screen.
  String get headline {
    if (total == 0) {
      return 'No questions available';
    }
    if (score == total) {
      return 'Perfect score!';
    }
    if (fraction >= 0.8) {
      return 'Excellent work!';
    }
    if (fraction >= 0.5) {
      return 'Good effort!';
    }
    return 'Keep practising';
  }
}
