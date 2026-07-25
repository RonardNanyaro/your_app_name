import 'package:flutter/material.dart';
import '../../core/config/env.dart';

class InjectionConfig {
  static void configureForEnvironment() {
    final env = Env.current;
    
    switch (env) {
      case Environment.dev:
        _configureDev();
        break;
      case Environment.staging:
        _configureStaging();
        break;
      case Environment.prod:
        _configureProd();
        break;
    }
  }
  
  static void _configureDev() {
    debugPrint('Configuring DEV environment dependencies');
    // Use mock APIs, debug settings
  }
  
  static void _configureStaging() {
    debugPrint('Configuring STAGING environment dependencies');
    // Use staging APIs
  }
  
  static void _configureProd() {
    debugPrint('Configuring PRODUCTION environment dependencies');
    // Use production APIs
  }
}
