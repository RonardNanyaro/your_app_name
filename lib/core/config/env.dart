import 'dart:io';
import 'package:flutter/foundation.dart';

enum Environment { dev, staging, prod }

class Env {
  static Environment _current = Environment.dev;
  
  static Environment get current => _current;
  
  static Future<void> init() async {
    const env = String.fromEnvironment('ENV', defaultValue: 'dev');
    
    switch (env.toLowerCase()) {
      case 'staging':
        _current = Environment.staging;
        break;
      case 'prod':
      case 'production':
        _current = Environment.prod;
        break;
      default:
        _current = Environment.dev;
    }
  }
  
  static bool get isDev => _current == Environment.dev;
  static bool get isStaging => _current == Environment.staging;
  static bool get isProd => _current == Environment.prod;
  
  static String get baseUrl {
    // Web
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }
    
    // Android (Phone)
    if (Platform.isAndroid) {
      final isEmulator = Platform.environment.containsKey('EMULATOR') ||
                         Platform.environment.containsKey('ANDROID_EMULATOR');
      
      if (isEmulator) {
        return 'http://10.0.2.2:8000';
      } else {
        // ✅ NGROK URL (Mobile Data / Different WiFi)
        return 'https://scribing-repave-pentagon.ngrok-free.dev';
      }
    }
    
    // iOS
    if (Platform.isIOS) {
      return 'http://127.0.0.1:8000';
    }
    
    return 'http://127.0.0.1:8000';
  }
  
  // ✅ Remove apiBaseUrl - we'll construct it in ApiEndpoints
  // static String get apiBaseUrl => '$baseUrl/api';
  
  static int get imageCompressionQuality {
    switch (_current) {
      case Environment.dev:
        return 70;
      case Environment.staging:
        return 80;
      case Environment.prod:
        return 85;
    }
  }
  
  static int get maxImageWidth {
    switch (_current) {
      case Environment.dev:
        return 600;
      case Environment.staging:
        return 700;
      case Environment.prod:
        return 800;
    }
  }
}