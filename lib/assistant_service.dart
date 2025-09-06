// lib/assistant_service.dart
// No changes are needed in this file. You can keep it as it was.
// The logic for when to speak is now controlled from the UI side.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AssistantService {
  // --- API KEYS ---
  static const _geminiApiKey = "YOUR_GEMINI_API_KEY_HERE";
  static const _weatherApiKey = "YOUR_OPENWEATHER_API_KEY_HERE";

  final FlutterTts _flutterTts = FlutterTts();
  GenerativeModel? _geminiModel;

  AssistantService() {
    _initialize();
  }

  void _initialize() {
    if (_geminiApiKey != "AIzaSyAFzJPBVRjMkTt2ItcmWy6vK3U_fKUl-2Y") {
      _geminiModel = GenerativeModel(
        model: 'gemini-1.5-flash-latest',
        apiKey: _geminiApiKey,
      );
    }
    _flutterTts.setSpeechRate(0.5);
    _flutterTts.setPitch(1.0);
  }

  Future<void> speak(String text) async {
    await _flutterTts.stop(); // Stop any previous speech
    await _flutterTts.speak(text);
  }

  Future<String> processCommand(String query) async {
    final lowerCaseQuery = query.toLowerCase();

    if (lowerCaseQuery.contains('open youtube')) {
      await _launchURL('https://youtube.com');
      return "Opening YouTube for you.";
    } else if (lowerCaseQuery.contains('open google')) {
      await _launchURL('https://google.com');
      return "Opening Google for you.";
    } else if (lowerCaseQuery.contains('search for')) {
      final searchTerm = lowerCaseQuery.split('search for ')[1];
      await _launchURL(
          'https://www.google.com/search?q=${Uri.encodeComponent(searchTerm)}');
      return 'Searching Google for $searchTerm...';
    } else if (lowerCaseQuery.contains('weather in')) {
      final city = lowerCaseQuery.split('weather in ')[1].trim();
      return _getWeather(city);
    } else if (lowerCaseQuery.contains('the time')) {
      final String currentTime = DateFormat('h:mm a').format(DateTime.now());
      return "The current time is $currentTime";
    } else {
      return _getGeminiResponse(query);
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<String> _getWeather(String city) async {
    if (_weatherApiKey == "YOUR_OPENWEATHER_API_KEY_HERE") {
      return "Please set your OpenWeatherMap API key in the code to use the weather feature.";
    }
    final url =
        'http://api.openweathermap.org/data/2.5/weather?q=$city&appid=$_weatherApiKey&units=metric';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final temp = data['main']['temp'];
        final description = data['weather'][0]['description'];
        return "The temperature in $city is ${temp.toStringAsFixed(1)}°C with $description.";
      } else {
        return "Sorry, I couldn't find the weather for $city. Please check the spelling.";
      }
    } catch (e) {
      return "Sorry, I'm having trouble connecting to the weather service right now.";
    }
  }

  Future<String> _getGeminiResponse(String query) async {
    if (_geminiModel == null) {
      return "Please set your Gemini API key in the code to use the AI knowledge base.";
    }
    try {
      final content = [Content.text(query)];
      final response = await _geminiModel!.generateContent(content);
      final cleanedResponse =
          response.text?.replaceAll('*', '').replaceAll('`', '') ??
              "I couldn't find an answer for that.";
      return cleanedResponse;
    } catch (e) {
      debugPrint("Gemini API Error: $e");
      return "Sorry, I'm having trouble connecting to my knowledge base right now.";
    }
  }
}
