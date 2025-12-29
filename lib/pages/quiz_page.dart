import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VocabularyItem {
  final String native;
  final String reading;
  final String english;
  const VocabularyItem({required this.native, required this.reading, required this.english});
}

enum Language { japanese, italian }

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  Language? _quizLanguage;
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _quizFinished = false;
  List<VocabularyItem> _quizItems = [];
  String? _selectedAnswer;
  bool _hasAnswered = false;

  void _startQuiz(Language lang) {
    final sourceList = lang == Language.japanese ? _japaneseVocabulary : _italianVocabulary;
    final random = Random();
    List<VocabularyItem> shuffled = List.from(sourceList)..shuffle(random);
    
    setState(() {
      _quizLanguage = lang;
      _quizItems = shuffled.take(10).toList();
      _currentQuestionIndex = 0;
      _score = 0;
      _quizFinished = false;
      _hasAnswered = false;
      _selectedAnswer = null;
    });
  }

  void _submitAnswer(String answer) {
    if (_hasAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _hasAnswered = true;
      if (answer == _quizItems[_currentQuestionIndex].english) {
        _score++;
      }
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        if (_currentQuestionIndex < _quizItems.length - 1) {
          setState(() {
            _currentQuestionIndex++;
            _hasAnswered = false;
            _selectedAnswer = null;
          });
        } else {
          _finishQuiz();
        }
      }
    });
  }

  Future<void> _finishQuiz() async {
    setState(() => _quizFinished = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint("User not logged in. Cannot save score.");
      return;
    }

    try {
      final db = FirebaseFirestore.instance;
      final userRef = db.collection('users').doc(user.uid);

      // Determine which fields to update based on language
      String scoreField = _quizLanguage == Language.japanese 
          ? 'japaneseScore' 
          : 'italianScore';
      String wordsField = _quizLanguage == Language.japanese 
          ? 'japaneseWordsLearned' 
          : 'italianWordsLearned';

      // Update user profile with merge to avoid overwriting other fields
      await userRef.set({
        'totalScore': FieldValue.increment(_score),
        'totalQuizzesTaken': FieldValue.increment(1),
        scoreField: FieldValue.increment(_score),
        wordsField: FieldValue.increment(_score),
        'lastLoginAt': FieldValue.serverTimestamp(),
        'uid': user.uid,
        'name': user.displayName ?? 'User',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
      }, SetOptions(merge: true));

      // Also save individual quiz result for leaderboard
      await db.collection('quizResults').add({
        'userId': user.uid,
        'userName': user.displayName ?? 'User',
        'userPhoto': user.photoURL ?? '',
        'score': _score,
        'language': _quizLanguage?.name ?? 'unknown',
        'timestamp': FieldValue.serverTimestamp(),
      });

      debugPrint("Quiz score saved successfully!");
    } catch (e) {
      debugPrint("Error saving quiz score: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving score: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.grey[50],
        child: _buildMainContent(),
      ),
    );
  }

  Widget _buildMainContent() {
    if (_quizLanguage == null) return _buildLanguageSelection();
    if (_quizFinished) return _buildResults();
    return _buildQuizQuestion();
  }

  Widget _buildLanguageSelection() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Language'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Navigate back to home
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.school_outlined, size: 80, color: Colors.indigo),
              const SizedBox(height: 24),
              const Text(
                'Vocabulary Quiz',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 48),
              _langButton(
                Language.japanese,
                'Japanese',
                Icons.translate,
                Colors.redAccent,
              ),
              const SizedBox(height: 16),
              _langButton(
                Language.italian,
                'Italian',
                Icons.language,
                Colors.green,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langButton(Language lang, String label, IconData icon, Color color) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _startQuiz(lang),
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizQuestion() {
    final currentItem = _quizItems[_currentQuestionIndex];
    List<String> options = [currentItem.english];
    final allWords = _quizLanguage == Language.japanese 
        ? _japaneseVocabulary 
        : _italianVocabulary;
    var random = Random();
    
    while (options.length < 4) {
      String randomWord = allWords[random.nextInt(allWords.length)].english;
      if (!options.contains(randomWord)) options.add(randomWord);
    }
    options.shuffle();

    return Column(
      children: [
        AppBar(
          title: Text('${_quizLanguage?.name.toUpperCase()} Quiz'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                _quizLanguage = null;
                _currentQuestionIndex = 0;
                _score = 0;
                _quizFinished = false;
              });
            },
          ),
        ),
        LinearProgressIndicator(
          value: (_currentQuestionIndex + 1) / _quizItems.length,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Text(
                          currentItem.native,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentItem.reading,
                          style: const TextStyle(
                            fontSize: 20,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ...options.map((opt) {
                  final isCorrect = opt == currentItem.english;
                  final isSelected = opt == _selectedAnswer;
                  final showResult = _hasAnswered;

                  Color? borderColor;
                  Color? bgColor;

                  if (showResult) {
                    if (isCorrect) {
                      borderColor = Colors.green;
                      bgColor = Colors.green[50];
                    } else if (isSelected && !isCorrect) {
                      borderColor = Colors.red;
                      bgColor = Colors.red[50];
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: _hasAnswered ? null : () => _submitAnswer(opt),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(20),
                        side: BorderSide(
                          color: borderColor ?? Colors.indigo[100]!,
                          width: 2,
                        ),
                        backgroundColor: bgColor,
                      ),
                      child: Text(
                        opt,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _score >= 7 ? Icons.emoji_events : Icons.check_circle,
            size: 100,
            color: _score >= 7 ? Colors.amber : Colors.green,
          ),
          const SizedBox(height: 24),
          Text(
            _score >= 7 ? 'Excellent!' : 'Good Job!',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Score: $_score / 10',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: () => setState(() => _quizLanguage = null),
            icon: const Icon(Icons.replay),
            label: const Text('Play Again'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              // Navigate back to home using the navigation controller
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                // If using bottom navigation, reset to home tab
                DefaultTabController.of(context)?.animateTo(0);
              }
            },
            icon: const Icon(Icons.home),
            label: const Text('Back to Home'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const List<VocabularyItem> _japaneseVocabulary = [
    VocabularyItem(native: 'こんにちは', reading: 'Konnichiwa', english: 'Hello'),
    VocabularyItem(native: 'ありがとう', reading: 'Arigatou', english: 'Thank you'),
    VocabularyItem(native: 'さようなら', reading: 'Sayonara', english: 'Goodbye'),
    VocabularyItem(native: 'はい', reading: 'Hai', english: 'Yes'),
    VocabularyItem(native: 'いいえ', reading: 'Iie', english: 'No'),
    VocabularyItem(native: '水', reading: 'Mizu', english: 'Water'),
    VocabularyItem(native: '猫', reading: 'Neko', english: 'Cat'),
    VocabularyItem(native: '犬', reading: 'Inu', english: 'Dog'),
    VocabularyItem(native: '本', reading: 'Hon', english: 'Book'),
    VocabularyItem(native: '学校', reading: 'Gakkou', english: 'School'),
  ];

  static const List<VocabularyItem> _italianVocabulary = [
    VocabularyItem(native: 'Ciao', reading: 'Ciao', english: 'Hello'),
    VocabularyItem(native: 'Grazie', reading: 'Grazie', english: 'Thank you'),
    VocabularyItem(native: 'Prego', reading: 'Prego', english: 'You\'re welcome'),
    VocabularyItem(native: 'Sì', reading: 'Sì', english: 'Yes'),
    VocabularyItem(native: 'No', reading: 'No', english: 'No'),
    VocabularyItem(native: 'Acqua', reading: 'Acqua', english: 'Water'),
    VocabularyItem(native: 'Gatto', reading: 'Gatto', english: 'Cat'),
    VocabularyItem(native: 'Cane', reading: 'Cane', english: 'Dog'),
    VocabularyItem(native: 'Libro', reading: 'Libro', english: 'Book'),
    VocabularyItem(native: 'Scuola', reading: 'Scuola', english: 'School'),
  ];
}