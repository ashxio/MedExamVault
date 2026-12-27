class AnswerOption {
  final String optionId;
  final String optionText;

  AnswerOption({
    required this.optionId,
    required this.optionText,
  }) {
    if (optionId.trim().isEmpty) {
      throw ArgumentError('Option ID cannot be empty.');
    }
    if (optionText.trim().isEmpty) {
      throw ArgumentError('Option text cannot be empty.');
    }
  }
}


