// API Testing Script for DevDocs Backend
// Run with: dart test_api.dart

import 'dart:io';
import 'dart:convert';
import 'dart:async';

// ANSI color codes for terminal output
const String green = '\x1B[32m';
const String red = '\x1B[31m';
const String yellow = '\x1B[33m';
const String blue = '\x1B[34m';
const String reset = '\x1B[0m';

// Configuration
const String baseUrl = 'http://localhost:8000/api'; // For desktop/terminal
// const String baseUrl = 'http://10.0.2.2:8000/api'; // For Android Emulator

class ApiTester {
  final HttpClient client = HttpClient();
  int passCount = 0;
  int failCount = 0;
  
  Future<void> runAllTests() async {
    print('\n$blue╔════════════════════════════════════════════╗$reset');
    print('$blue║     DevDocs Backend API Test Suite       ║$reset');
    print('$blue╚════════════════════════════════════════════╝$reset\n');
    print('Testing API at: $yellow$baseUrl$reset\n');
    
    // 1. Basic connectivity test
    await testConnectivity();
    
    // 2. Health check (if available)
    await testHealthCheck();
    
    // 3. Test public endpoints (no auth)
    await testPublicEndpoints();
    
    // 4. Summary
    printSummary();
  }
  
  Future<void> testConnectivity() async {
    print('\n$blue━━━ 1. CONNECTIVITY TEST ━━━$reset\n');
    
    try {
      final uri = Uri.parse(baseUrl.replaceAll('/api', ''));
      final request = await client.getUrl(uri);
      request.headers.set('User-Agent', 'DevDocs-API-Tester');
      
      final response = await request.close().timeout(
        Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Server not responding');
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 404) {
        printSuccess('✓ Server is reachable at ${uri.host}:${uri.port}');
        passCount++;
      } else {
        printWarning('⚠ Server responded with status: ${response.statusCode}');
      }
      
      response.drain();
    } catch (e) {
      printError('✗ Cannot connect to server: $e');
      printWarning('\n  Possible issues:');
      printWarning('  1. Backend server is not running');
      printWarning('  2. Wrong URL/port (check if backend is on port 8000)');
      printWarning('  3. Firewall blocking connection');
      printWarning('\n  Solutions:');
      printWarning('  - Start backend: uvicorn main:app --reload');
      printWarning('  - Check backend URL in lib/services/devdocs_api_service.dart');
      failCount++;
    }
  }
  
  Future<void> testHealthCheck() async {
    print('\n$blue━━━ 2. HEALTH CHECK ━━━$reset\n');
    
    // Test root endpoint
    await testEndpoint('GET', '/', expectSuccess: false, description: 'Root endpoint');
    
    // Test docs endpoint
    await testEndpoint('GET', '/docs', expectSuccess: false, description: 'API documentation');
  }
  
  Future<void> testPublicEndpoints() async {
    print('\n$blue━━━ 3. PUBLIC ENDPOINTS TEST ━━━$reset\n');
    
    // Test solutions endpoint (might require auth)
    await testEndpoint(
      'GET', 
      '/solutions',
      description: 'Get solutions list',
      expectSuccess: false, // May require auth
    );
    
    // Test with query parameters
    await testEndpoint(
      'GET',
      '/solutions?limit=5',
      description: 'Get solutions with limit',
      expectSuccess: false,
    );
  }
  
  Future<void> testEndpoint(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool expectSuccess = true,
    String? description,
  }) async {
    final url = path.startsWith('http') ? path : '$baseUrl$path';
    final uri = Uri.parse(url);
    
    try {
      HttpClientRequest request;
      
      switch (method.toUpperCase()) {
        case 'GET':
          request = await client.getUrl(uri);
          break;
        case 'POST':
          request = await client.postUrl(uri);
          break;
        case 'PUT':
          request = await client.putUrl(uri);
          break;
        case 'DELETE':
          request = await client.deleteUrl(uri);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }
      
      // Set headers
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('User-Agent', 'DevDocs-API-Tester');
      headers?.forEach((key, value) {
        request.headers.set(key, value);
      });
      
      // Add body if present
      if (body != null) {
        request.write(jsonEncode(body));
      }
      
      final response = await request.close().timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout');
        },
      );
      
      final responseBody = await response.transform(utf8.decoder).join();
      
      // Print result
      final testName = description ?? '$method $path';
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        printSuccess('✓ $testName');
        print('  Status: ${response.statusCode}');
        
        // Try to parse and pretty print JSON response
        try {
          final json = jsonDecode(responseBody);
          final prettyJson = JsonEncoder.withIndent('  ').convert(json);
          if (prettyJson.length < 500) {
            print('  Response: $yellow${prettyJson.split('\n').join('\n            ')}$reset');
          } else {
            print('  Response: $yellow(${prettyJson.length} characters)$reset');
          }
        } catch (e) {
          if (responseBody.length < 200) {
            print('  Response: $yellow$responseBody$reset');
          } else {
            print('  Response: $yellow(${responseBody.length} characters)$reset');
          }
        }
        passCount++;
      } else if (response.statusCode == 401) {
        printWarning('⚠ $testName - Authentication required');
        print('  Status: ${response.statusCode}');
        print('  Message: Endpoint requires authentication token');
      } else if (response.statusCode == 404) {
        printError('✗ $testName - Not found');
        print('  Status: ${response.statusCode}');
        print('  URL: $url');
        failCount++;
      } else {
        printError('✗ $testName');
        print('  Status: ${response.statusCode}');
        if (responseBody.isNotEmpty && responseBody.length < 500) {
          print('  Response: $yellow$responseBody$reset');
        }
        failCount++;
      }
      
      response.drain();
    } catch (e) {
      printError('✗ ${description ?? '$method $path'} - Exception');
      print('  Error: $e');
      
      if (e is SocketException) {
        printWarning('  Hint: Check if backend server is running on port 8000');
      } else if (e is TimeoutException) {
        printWarning('  Hint: Server is not responding. Check if it\'s running.');
      }
      
      failCount++;
    }
    
    print(''); // Empty line between tests
  }
  
  void printSuccess(String message) {
    print('$green$message$reset');
  }
  
  void printError(String message) {
    print('$red$message$reset');
  }
  
  void printWarning(String message) {
    print('$yellow$message$reset');
  }
  
  void printSummary() {
    print('\n$blue╔════════════════════════════════════════════╗$reset');
    print('$blue║              TEST SUMMARY                 ║$reset');
    print('$blue╚════════════════════════════════════════════╝$reset\n');
    
    final total = passCount + failCount;
    final passRate = total > 0 ? (passCount / total * 100).toStringAsFixed(1) : '0.0';
    
    print('Total Tests: $total');
    print('${green}Passed: $passCount$reset');
    print('${red}Failed: $failCount$reset');
    print('Pass Rate: $passRate%\n');
    
    if (failCount == 0) {
      printSuccess('✓ All tests passed! API is working correctly.');
    } else if (passCount == 0) {
      printError('✗ All tests failed. Backend may not be running.');
      print('\n${yellow}Quick Fix Steps:$reset');
      print('1. Navigate to backend directory');
      print('2. Start server: ${blue}uvicorn main:app --reload$reset');
      print('3. Verify it runs on http://localhost:8000');
      print('4. Run this script again\n');
    } else {
      printWarning('⚠ Some tests failed. Check individual results above.');
    }
  }
  
  void cleanup() {
    client.close();
  }
}

// Additional utility: Test specific solution creation
Future<void> testSolutionCreation(String? authToken) async {
  print('\n$blue━━━ BONUS: TEST SOLUTION CREATION ━━━$reset\n');
  
  if (authToken == null || authToken.isEmpty) {
    print('${yellow}Skipped: No auth token provided$reset');
    print('To test: Provide token as argument: ${blue}dart test_api.dart YOUR_TOKEN$reset\n');
    return;
  }
  
  final tester = ApiTester();
  
  final testSolution = {
    'title': 'API Test Solution',
    'description': 'This is a test solution created by the API tester script to verify endpoint functionality.',
    'code': 'function test() {\n  console.log("Hello from API test!");\n}',
    'language': 'javascript',
    'tags': ['test', 'api', 'automated'],
  };
  
  await tester.testEndpoint(
    'POST',
    '/solutions',
    body: testSolution,
    headers: {'Authorization': 'Bearer $authToken'},
    description: 'Create test solution',
  );
  
  tester.cleanup();
}

void main(List<String> args) async {
  print('\n${blue}Starting API tests...$reset');
  
  final tester = ApiTester();
  
  try {
    await tester.runAllTests();
    
    // If auth token provided, test solution creation
    if (args.isNotEmpty) {
      await testSolutionCreation(args[0]);
    }
  } finally {
    tester.cleanup();
  }
  
  print('${blue}Tests complete!$reset\n');
  
  // Exit with appropriate code
  exit(tester.failCount > 0 ? 1 : 0);
}
