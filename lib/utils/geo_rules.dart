bool isWithinRadius(double distance, double radius) => distance <= radius;

bool isSessionActive(DateTime now, DateTime expiry) => now.isBefore(expiry);

bool allAnswered(List<int?> answers) => answers.every((a) => a != null);

bool canRecord(bool alreadyHasRecord) => !alreadyHasRecord;

int quizScore(List<int> answers, List<int> correct) {
  var score = 0;
  for (var i = 0; i < correct.length; i++) {
    if (answers[i] == correct[i]) score++;
  }
  return score;
}