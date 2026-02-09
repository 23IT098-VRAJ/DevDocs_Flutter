import 'dart:io';
import 'package:flutter/foundation.dart';

/// API Configuration
/// Centralizes API URL management based on platform and environment
class ApiConfig {
  // ⚠️ UPDATE THIS IP ADDRESS WHEN IT CHANGES ⚠️
  // Run 'ipconfig' in PowerShell to find your current IP address
  // Look for "IPv4 Address" under your active network adapter
  static const String _localIpAddress = '192.168.185.243';  // ← CHANGE THIS WHEN YOUR IP CHANGES
  
  // Backend URLs
  static const String prodUrl = 'https://your-backend-domain.com/api';
  static String get localUrl => 'http://$_localIpAddress:8000/api';
  
  /// Get the appropriate base URL for the current platform and environment
  static String get baseUrl {
    if (kDebugMode) {
      // Development mode
      if (kIsWeb) {
        return 'http://localhost:8000/api';  // Web
      } else if (Platform.isAndroid) {
        // Check if it's emulator or physical device
        // For physical devices, use your computer's local IP
        // For Android emulator, use 10.0.2.2
        return localUrl;  // Physical device
        // return 'http://10.0.2.2:8000/api';  // Emulator
      } else if (Platform.isIOS) {
        return 'http://localhost:8000/api';  // iOS Simulator
      } else {
        return localUrl;  // Desktop or other platforms
      }
    } else {
      // Production mode
      return prodUrl;
    }
  }
  
  /// Request timeout duration
  static const Duration requestTimeout = Duration(seconds: 30);
  
  /// Update the local URL (useful for development when IP changes)
  static String? _overrideBaseUrl;
  
  /// Override the base URL temporarily (for testing different servers)
  static void setBaseUrl(String url) {
    _overrideBaseUrl = url;
  }
  
  /// Clear the override and use default URL
  static void clearOverride() {
    _overrideBaseUrl = null;
  }
  
  /// Get the active base URL (respects override if set)
  static String get activeBaseUrl => _overrideBaseUrl ?? baseUrl;
}
