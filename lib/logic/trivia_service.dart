import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:html_unescape/html_unescape.dart';
import 'package:crypto/crypto.dart';
import '../models/question.dart';

class TriviaService {
  static final unescape = HtmlUnescape();
  static String? _sessionToken;

  static String generateId(String text) {
    return sha1.convert(utf8.encode(text.trim().toLowerCase())).toString();
  }

  static List<Question> localQuestions = [
    Question(
      id: generateId("What is the capital of France?"),
      text: "What is the capital of France?",
      options: ["London", "Berlin", "Paris", "Madrid"],
      correctAnswerIndex: 2,
      subject: "Geography",
      difficulty: QuestionDifficulty.easy,
    ),
    Question(
      id: generateId("Which planet is known as the Red Planet?"),
      text: "Which planet is known as the Red Planet?",
      options: ["Earth", "Mars", "Jupiter", "Venus"],
      correctAnswerIndex: 1,
      subject: "Science & Nature",
      difficulty: QuestionDifficulty.easy,
    ),
    Question(
      id: generateId("What is the largest mammal on Earth?"),
      text: "What is the largest mammal on Earth?",
      options: ["Elephant", "Blue Whale", "Giraffe", "Orca"],
      correctAnswerIndex: 1,
      subject: "Science & Nature",
      difficulty: QuestionDifficulty.medium,
    ),
    Question(
      id: generateId("In what year did the Great Fire of London occur?"),
      text: "In what year did the Great Fire of London occur?",
      options: ["1666", "1776", "1555", "1888"],
      correctAnswerIndex: 0,
      subject: "History",
      difficulty: QuestionDifficulty.hard,
    ),
    Question(
      id: generateId("Which animal is the fastest land mammal?"),
      text: "Which animal is the fastest land mammal?",
      options: ["Cheetah", "Lion", "Pronghorn", "Wildebeest"],
      correctAnswerIndex: 0,
      subject: "Animals",
      difficulty: QuestionDifficulty.easy,
    ),
    Question(
      id: generateId("In which sport would you use a shuttlecock?"),
      text: "In which sport would you use a shuttlecock?",
      options: ["Tennis", "Badminton", "Squash", "Table Tennis"],
      correctAnswerIndex: 1,
      subject: "Sports",
      difficulty: QuestionDifficulty.easy,
    ),
    Question(
      id: generateId("What does CPU stand for?"),
      text: "What does CPU stand for?",
      options: [
        "Central Processing Unit",
        "Central Process Unit",
        "Computer Personal Unit",
        "Central Processor Utility"
      ],
      correctAnswerIndex: 0,
      subject: "Computers",
      difficulty: QuestionDifficulty.medium,
    ),
    Question(
      id: generateId("Who wrote 'Romeo and Juliet'?"),
      text: "Who wrote 'Romeo and Juliet'?",
      options: [
        "William Shakespeare",
        "Charles Dickens",
        "Jane Austen",
        "Mark Twain"
      ],
      correctAnswerIndex: 0,
      subject: "History",
      difficulty: QuestionDifficulty.easy,
    ),
    Question(
      id: generateId("What is the square root of 144?"),
      text: "What is the square root of 144?",
      options: ["10", "11", "12", "14"],
      correctAnswerIndex: 2,
      subject: "Mathematics",
      difficulty: QuestionDifficulty.easy,
    ),
  ];

  static Map<String, int> categories = {
    "Sports": 21,
    "Science & Nature": 17,
    "Computers": 18,
    "Mathematics": 19,
    "Gadgets": 30,
    "Geography": 22,
    "History": 23,
    "Animals": 27,
    "Film": 11,
    "Board Games": 16,
    "Music": 12,
    "Vehicles": 28,
  };

  static Future<void> _initSession() async {
    if (_sessionToken != null) return;
    try {
      final response = await http
          .get(Uri.parse('https://opentdb.com/api_token.php?command=request'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _sessionToken = data['token'];
      }
    } catch (e) {
      debugPrint("Trivia API Token Error: $e");
    }
  }

  static Future<Question?> fetchRemoteQuestion(QuestionDifficulty diff, {String? subject, Set<String>? excludeIds}) async {
    await _initSession();
    
    if (subject != null && !categories.containsKey(subject)) {
      return null;
    }

    String diffStr = diff.name;
    String baseUrl = 'https://opentdb.com/api.php?amount=1&type=multiple&difficulty=$diffStr';
    if (_sessionToken != null) baseUrl += '&token=$_sessionToken';
    
    if (subject != null && categories.containsKey(subject)) {
      baseUrl += '&category=${categories[subject]}';
    } else {
      var randomKey = (categories.keys.toList()..shuffle()).first;
      baseUrl += '&category=${categories[randomKey]}';
    }

    for (int i = 0; i < 3; i++) {
      try {
        final response = await http
            .get(Uri.parse(baseUrl))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          if (data['response_code'] == 4) {
             _sessionToken = null;
             await _initSession();
             continue;
          }

          if (data['results'] != null && data['results'].isNotEmpty) {
            final result = data['results'][0];
            String rawText = unescape.convert(result['question']);
            String id = generateId(rawText);

            if (excludeIds != null && excludeIds.contains(id)) {
              continue;
            }

            List<String> options = List<String>.from(result['incorrect_answers']);
            options.add(result['correct_answer']);
            options.shuffle();
            int correctIndex = options.indexOf(result['correct_answer']);

            return Question(
              id: id,
              text: rawText,
              options: options.map((e) => unescape.convert(e)).toList(),
              correctAnswerIndex: correctIndex,
              subject: unescape.convert(result['category']),
              difficulty: diff,
            );
          }
        }
      } catch (e) {
        debugPrint("Trivia API Fetch Error: $e");
        break;
      }
    }
    return null;
  }

  static Question? getLocalQuestion(QuestionDifficulty diff, {String? subject, Set<String>? excludeIds}) {
    var pool = localQuestions.where((q) {
      bool diffMatch = q.difficulty == diff;
      bool subjectMatch = subject == null || q.subject.contains(subject);
      bool notExcluded = excludeIds == null || !excludeIds.contains(q.id);
      return diffMatch && subjectMatch && notExcluded;
    }).toList();

    if (pool.isEmpty) return null;
    pool.shuffle();
    return pool.first;
  }
}
