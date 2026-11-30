import 'dart:math' as math;

class Question {
  final String question;
  final List<String> possibleAnswers;
  final int correctAnswer;
  Question(this.question, this.possibleAnswers, this.correctAnswer);
}

class QuestionBank {
  final List<Question> _questions = _createQuestions();

  bool get hasNextQuestion => _questions.isNotEmpty;
  int get remainingQuestions => _questions.length;

  Question? getRandomQuestion() {
    if (_questions.isEmpty) {
      return null;
    }

    var i = math.Random().nextInt(_questions.length);
    var question = _questions[i];

    _questions.removeAt(i);
    return question;
  }
}

List<Question> _createQuestions() {
  return [
    Question(
      'File apa yang digunakan untuk mendefinisikan layanan multi-container pada Docker?',
      ['docker-compose.yml', 'Dockerfile', 'package.json', 'nginx.conf'],
      0,
    ),
    Question(
      'ORM modern pada ekosistem TypeScript/Node.js yang menggunakan file schema.prisma adalah?',
      ['Sequelize', 'Prisma', 'Mongoose', 'TypeORM'],
      1,
    ),
    Question(
      'Status kode HTTP mana yang menandakan request berhasil dan resource baru telah dibuat?',
      ['200 OK', '201 Created', '204 No Content', '400 Bad Request'],
      1,
    ),
    Question(
      'Komponen Nginx yang berfungsi meneruskan request klien ke server backend disebut?',
      ['Load Balancer', 'Static Serving', 'Reverse Proxy', 'DNS Resolver'],
      2,
    ),
    Question(
      'Pola arsitektur Flutter yang memisahkan logika bisnis dan state dari tampilan UI adalah?',
      ['Singleton', 'MVVM', 'Factory', 'Adapter'],
      1,
    ),
  ];
}
