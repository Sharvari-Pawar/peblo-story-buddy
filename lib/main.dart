import 'dart:convert';
import 'dart:math';
import 'dart:async'; // टायमरसाठी आवश्यक
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const PebloStoryBuddyApp());
}

class PebloStoryBuddyApp extends StatelessWidget {
  const PebloStoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Peblo AI Story Buddy',
      theme: ThemeData(
        primarySwatch: Colors.purple,
      ),
      home: const StoryHomeScreen(),
    );
  }
}

class StoryHomeScreen extends StatefulWidget {
  const StoryHomeScreen({super.key});

  @override
  State<StoryHomeScreen> createState() => _StoryHomeScreenState();
}

class _StoryHomeScreenState extends State<StoryHomeScreen> {
  bool isDarkMode = false;

  final List<Map<String, String>> stories = [
    {
      "title": "Peblo and the Magic Tree",
      "fileName": "quiz_data.json",
      "icon": "🌳",
      "desc": "Join Peblo on a magical adventure with a whispering tree!"
    },
    {
      "title": "The Lion and the Mouse",
      "fileName": "lion_mouse.json",
      "icon": "🦁",
      "desc": "A classic tale of a tiny friend helping a mighty king."
    }
  ];

  @override
  Widget build(BuildContext context) {
    Color scaffoldBg = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F3FF);
    Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text("📚 Peblo AI Story Buddy", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: isDarkMode ? const Color(0xFF2D1B4E) : Colors.purple,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
            onPressed: () => setState(() => isDarkMode = !isDarkMode),
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text("Choose a Story to Begin:", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.purpleAccent : Colors.purple[800])),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: stories.length,
                  itemBuilder: (context, index) {
                    var story = stories[index];
                    return Card(
                      color: cardColor,
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        leading: Text(story['icon']!, style: const TextStyle(fontSize: 35)),
                        title: Text(story['title']!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(story['desc']!, style: TextStyle(color: isDarkMode ? Colors.white60 : Colors.black54)),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StoryQuizScreen(
                                jsonFileName: story['fileName']!,
                                initialDarkMode: isDarkMode,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StoryQuizScreen extends StatefulWidget {
  final String jsonFileName;
  final bool initialDarkMode;

  const StoryQuizScreen({super.key, required this.jsonFileName, required this.initialDarkMode});

  @override
  State<StoryQuizScreen> createState() => _StoryQuizScreenState();
}

class _StoryQuizScreenState extends State<StoryQuizScreen> with TickerProviderStateMixin {
  String storyTitle = "Loading...";
  String storyContent = "";
  List<dynamic> quizQuestions = [];
  
  int currentQuestionIndex = 0;
  int score = 0;
  bool isQuizFinished = false;
  bool isLoading = true;
  late bool isDarkMode;

  // 🎮 गेमिंग सिस्टीम व्हेरिएबल्स
  int totalPoints = 0;
  int currentStreak = 0;
  int maxStreak = 0;
  int secondsElapsed = 0;
  Timer? questionTimer;
  String streakMessage = "";

  late FlutterTts flutterTts;
  bool isSpeaking = false;
  late AnimationController _shakeController;
  late AnimationController _confettiController;
  late AnimationController _streakAnimationController;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    isDarkMode = widget.initialDarkMode;
    initTTS();
    loadJsonData();

    _shakeController = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    _confettiController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _streakAnimationController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
  }

  void initTTS() {
    flutterTts = FlutterTts();
    flutterTts.setStartHandler(() => setState(() => isSpeaking = true));
    flutterTts.setCompletionHandler(() => setState(() => isSpeaking = false));
    flutterTts.setErrorHandler((msg) => setState(() => isSpeaking = false));
  }

  Future<void> speakStory() async {
    if (isSpeaking) {
      await flutterTts.stop();
      setState(() => isSpeaking = false);
    } else {
      await flutterTts.setLanguage("en-US");
      await flutterTts.setPitch(1.0);
      await flutterTts.speak(storyContent);
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    questionTimer?.cancel();
    _shakeController.dispose();
    _confettiController.dispose();
    _streakAnimationController.dispose();
    super.dispose();
  }

  Future<void> loadJsonData() async {
    try {
      final String response = await rootBundle.loadString('assets/${widget.jsonFileName}');
      final data = await json.decode(response);
      setState(() {
        storyTitle = data['storyTitle'];
        storyContent = data['storyContent'];
        quizQuestions = data['quizQuestions'];
        isLoading = false;
        startTimer(); // डेटा लोड झाल्यावर टायमर चालू करा
      });
    } catch (e) {
      setState(() {
        storyTitle = "Error loading data";
        isLoading = false;
      });
    }
  }

  // प्रत्येक प्रश्नासाठी वेळ मोजणारा टायमर
  void startTimer() {
    secondsElapsed = 0;
    questionTimer?.cancel();
    questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        secondsElapsed++;
      });
    });
  }

  Animation<double> get _shakeAnimation => Tween<double>(begin: 0.0, end: 24.0)
      .chain(CurveTween(curve: Curves.elasticIn))
      .animate(_shakeController);

  void checkAnswer(int selectedIndex) {
    questionTimer?.cancel(); // उत्तर दिल्यावर टायमर थांबवा
    int correctAnswer = quizQuestions[currentQuestionIndex]['correctAnswerIndex'];
    
    if (selectedIndex == correctAnswer) {
      score++;
      currentStreak++;
      if (currentStreak > maxStreak) maxStreak = currentStreak;

      // ⏱️ टाईम-बेस्ड पॉईंट्स कॅल्क्युलेशन (कमी वेळ = जास्त पॉईंट्स, मिनिमम २० पॉईंट्स)
      int pointsEarned = max(20, 100 - (secondsElapsed * 5));
      
      // 🔥 स्ट्रीक बोनस पॉईंट्स
      if (currentStreak >= 2) {
        pointsEarned += (currentStreak * 10);
        triggerStreakAnimation(currentStreak);
      }

      totalPoints += pointsEarned;

      setState(() => _showConfetti = true);
      _confettiController.forward(from: 0.0).then((_) {
        setState(() => _showConfetti = false);
        moveToNext();
      });
    } else {
      // उत्तर चुकल्यास स्ट्रीक तुटणार
      setState(() {
        currentStreak = 0;
      });
      _shakeController.forward(from: 0.0).then((_) => moveToNext());
    }
  }

  // स्ट्रीक पॉप-अप ॲनिमेशन
  void triggerStreakAnimation(int streak) {
    setState(() {
      streakMessage = streak >= 3 ? "$streak​​x Combo Streak! ⚡🔥" : "$streak​​x Combo! 🔥";
    });
    _streakAnimationController.forward(from: 0.0).then((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() {
            streakMessage = "";
          });
        }
      });
    });
  }

  void moveToNext() {
    setState(() {
      if (currentQuestionIndex < quizQuestions.length - 1) {
        currentQuestionIndex++;
        startTimer(); // पुढच्या प्रश्नासाठी टायमर रीस्टार्ट
      } else {
        isQuizFinished = true;
        flutterTts.stop();
      }
    });
  }

  void restartQuiz() {
    setState(() {
      currentQuestionIndex = 0;
      score = 0;
      totalPoints = 0;
      currentStreak = 0;
      maxStreak = 0;
      isQuizFinished = false;
      startTimer();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    Color scaffoldBg = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F3FF);
    Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = isDarkMode ? Colors.white : Colors.black87;
    Color storyTextColor = isDarkMode ? Colors.white70 : Colors.black87;
    Color buttonBg = isDarkMode ? const Color(0xFF332940) : const Color(0xFFF3E5F5);
    Color buttonText = isDarkMode ? const Color(0xFFE0B0FF) : Colors.purple[800]!;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(storyTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: isDarkMode ? const Color(0xFF2D1B4E) : Colors.purple,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            flutterTts.stop();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
            onPressed: () => setState(() => isDarkMode = !isDarkMode),
          ),
          IconButton(
            icon: Icon(isSpeaking ? Icons.volume_up : Icons.volume_off, color: Colors.white),
            onPressed: speakStory,
          )
        ],
      ),
      body: Stack(
        children: [
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 700),
              child: AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(sin(_shakeAnimation.value) * 10, 0),
                    child: child,
                  );
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: isQuizFinished ? buildAdvancedScorecard(cardColor, textColor) : buildQuizCard(cardColor, textColor, storyTextColor, buttonBg, buttonText),
                ),
              ),
            ),
          ),
          // ⚡ स्ट्रीक ॲनिमेशन ओव्हरले
          if (streakMessage.isNotEmpty)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.3, end: 1.3).animate(
                    CurvedAnimation(parent: _streakAnimationController, curve: Curves.elasticOut),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                    ),
                    child: Text(
                      streakMessage,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ),
              ),
            ),
          if (_showConfetti)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _confettiController,
                builder: (context, child) {
                  return CustomPaint(painter: ConfettiPainter(progress: _confettiController.value));
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget buildQuizCard(Color cardColor, Color textColor, Color storyTextColor, Color buttonBg, Color buttonText) {
    var currentQuestion = quizQuestions[currentQuestionIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 🎮 गेमिंग डॅशबोर्ड (पॉईंट्स आणि लाईव्ह स्ट्रीक स्टेटस)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              avatar: const Icon(Icons.monetization_on, color: Colors.amber, size: 20),
              label: Text("$totalPoints Pts", style: const TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: cardColor,
            ),
            if (currentStreak > 0)
              Chip(
                avatar: const Text("🔥", style: TextStyle(fontSize: 16)),
                label: Text("$currentStreak Streak", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                backgroundColor: cardColor,
              ),
            Chip(
              avatar: const Icon(Icons.timer, color: Colors.purpleAccent, size: 20),
              label: Text("${secondsElapsed}s", style: const TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: cardColor,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          elevation: 3,
          color: cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(storyTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.purpleAccent)),
                const SizedBox(height: 10),
                Text(storyContent, style: TextStyle(fontSize: 16, height: 1.5, color: storyTextColor), textAlign: TextAlign.justify),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          "Question ${currentQuestionIndex + 1} of ${quizQuestions.length}",
          style: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600], fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        Text(currentQuestion['questionText'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 15),
        ...List.generate(currentQuestion['options'].length, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: ElevatedButton(
              onPressed: () => checkAnswer(index),
              style: ElevatedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                backgroundColor: buttonBg,
                foregroundColor: buttonText,
              ),
              child: Text(currentQuestion['options'][index], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ),
          );
        }),
      ],
    );
  }

  // 🏆 ॲडव्हान्स्ड गेमिंग स्कोरकार्ड
  Widget buildAdvancedScorecard(Color cardColor, Color textColor) {
    // परफॉर्मन्स मेडल ठरवणे
    String medalEmoji = "🥉";
    String rankName = "Story Explorer";
    if (score == quizQuestions.length) {
      medalEmoji = "🥇";
      rankName = "Grand Champion!";
    } else if (score >= quizQuestions.length / 2) {
      medalEmoji = "🥈";
      rankName = "Smart Buddy!";
    }

    return Card(
      elevation: 5,
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            Text(medalEmoji, style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 5),
            Text(rankName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.purpleAccent)),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            
            // आकडेवारीची ग्रिड (Stats Grid)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildStatColumn("Total Score", "$score/${quizQuestions.length}", Icons.quiz, Colors.blue),
                buildStatColumn("Total Points", "$totalPoints", Icons.monetization_on, Colors.amber),
                buildStatColumn("Max Streak", "$maxStreak 🔥", Icons.bolt, Colors.orange),
              ],
            ),
            
            const SizedBox(height: 25),
            const Divider(),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: restartQuiz,
              icon: const Icon(Icons.refresh),
              label: const Text("Play Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildStatColumn(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class ConfettiPainter extends CustomPainter {
  final double progress;
  ConfettiPainter({required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    final List<Color> colors = [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.pink, Colors.orange];
    for (int i = 0; i < 50; i++) {
      final double seed = i.toDouble();
      final double x = (sin(seed) * 0.5 + 0.5) * size.width + (cos(seed * progress) * 50);
      final double y = progress * size.height * (0.5 + (seed % 5) / 5);
      final Paint paint = Paint()..color = colors[i % colors.length]..style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTWH(x, y, 8, 12), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}