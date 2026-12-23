import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_api.dart';
import '../models/challenge.dart';

enum Stage { splash, language, intro, phone, code, home }

class Auth extends ChangeNotifier {
  final api = AuthApi();
  final vault = const FlutterSecureStorage();
  Stage stage = Stage.splash;
  bool busy = false;
  String? error, language;
  int errorVersion = 0;
  bool get ar => language == 'ar';
  Challenge? challenge;
  String tr(String en, String arabic) => ar ? arabic : en;

  // One guard covers loading, repeated taps and failures for every action.
  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } on ApiError catch (e) {
      error = e.message;
    } on TimeoutException {
      error = 'The request timed out. Please try again.';
    } on SocketException {
      error = 'No internet connection. Check your connection and try again.';
    } on http.ClientException {
      error =
          'Could not connect. Check your internet connection and try again.';
    } on FormatException {
      error = 'The server returned an unexpected response. Please try again.';
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    } finally {
      if (error != null) errorVersion++;
      busy = false;
      notifyListeners();
    }
  }

  Future<void> start() => run(() async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    language = (await SharedPreferences.getInstance()).getString('language');
    final token = await vault.read(key: 'access');
    stage = (token ?? '').isEmpty ? Stage.language : Stage.home;
  });
  void select(String value) {
    language = value;
    notifyListeners();
  }

  Future<void> continueLanguage() => run(() async {
    await (await SharedPreferences.getInstance()).setString(
      'language',
      language!,
    );
    stage = Stage.intro;
  });
  void phone() {
    if (busy) return;
    error = null;
    challenge = null;
    stage = Stage.phone;
    notifyListeners();
  }

  Future<void> send(String number) => run(() async {
    final json = await api.post('request', {'mobileNumber': number}, ar);
    challenge = Challenge.parse(json, DateTime.now());
    stage = Stage.code;
  });
  Future<void> verify(String code) => run(() async {
    final prefs = await SharedPreferences.getInstance();
    // Generate an installation ID once. No hardware identifiers needed.
    var id = prefs.getString('device');
    if (id == null) {
      final random = Random.secure();
      id = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      await prefs.setString('device', id);
    }
    final token = await api.verify(challenge!.phone, code, id, ar);
    await vault.write(key: 'access', value: token);
    challenge = null;
    stage = Stage.home;
  });
  Future<void> logout() => run(() async {
    await vault.delete(key: 'access');
    stage = Stage.phone;
  });
}
