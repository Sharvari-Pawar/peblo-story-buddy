// This file contains the structural model and data for our Story and Quiz

class QuizQuestion {
  final String questionText;
  final List<String> options;
  final int correctAnswerIndex;

  QuizQuestion({
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
  });
}

class StoryData {
  static const String storyTitle = "Peblo and the Magic Tree";
  
  static const String storyContent = 
      "Once upon a time, in a vibrant forest, lived a little bird named Peblo. "
      "Peblo loved exploring new places. One sunny morning, Peblo found a glowing magic tree. "
      "The tree whispered, 'If you answer my riddles correctly, I will grant you a wish!' "
      "Peblo was excited and ready for the challenge.";

  static final List<QuizQuestion> quizQuestions = [
    QuizQuestion(
      questionText: "What was the name of the little bird?",
      options: ["Peblo", "Robin", "Charlie", "Sky"],
      correctAnswerIndex: 0, // Peblo is correct
    ),
    QuizQuestion(
      questionText: "What did Peblo find in the forest?",
      options: ["A river", "A magic tree", "A treasure box", "A golden key"],
      correctAnswerIndex: 1, // A magic tree is correct
    ),
    QuizQuestion(
      questionText: "What did the magic tree ask Peblo to do?",
      options: ["Sing a song", "Fly high", "Answer riddles", "Bring water"],
      correctAnswerIndex: 2, // Answer riddles is correct
    ),
  ];
}