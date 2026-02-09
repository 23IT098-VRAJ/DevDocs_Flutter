import 'package:flutter/material.dart';
import 'save_solution_screen.dart';
import '../widgets/widgets.dart';
import '../constants/app_theme.dart';
import '../utils/app_navigator.dart';
import '../services/devdocs_api_service.dart';
import '../services/auth_service.dart';
import '../models/dashboard_stats.dart';
import '../models/user.dart';
import '../models/solution.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _apiService = DevDocsApiService();
  final _authService = AuthService();
  
  DashboardStats? _stats;
  User? _currentUser;
  List<Solution> _recentSolutions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    print('\n═══════════════════════════════════════');
    print('📊 DASHBOARD LOAD START');
    print('═══════════════════════════════════════');
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load dashboard stats and recent solutions
      print('🔄 Fetching dashboard stats...');
      final stats = await _apiService.getDashboardStats();
      print('✅ Dashboard stats loaded successfully!');
      
      print('🔄 Fetching recent solutions...');
      final solutions = await _apiService.getSolutions(limit: 5);
      print('✅ Recent solutions loaded: ${solutions.length} items');
      
      setState(() {
        _stats = stats;
        _recentSolutions = solutions;
      });
      
      // Try to load user profile (non-critical)
      try {
        print('🔄 Fetching user profile...');
        final user = await _apiService.getUserProfile();
        print('✅ User profile loaded successfully!');
        
        setState(() {
          _currentUser = user;
        });
      } catch (userError) {
        print('⚠️  User profile failed (non-critical): $userError');
        // Continue anyway - dashboard can work without user profile
      }
      
      setState(() {
        _isLoading = false;
      });
      
      print('✅ Dashboard UI updated');
      print('═══════════════════════════════════════\n');
    } catch (e) {
      print('❌ Dashboard load FAILED!');
      print('   Error: $e');
      print('═══════════════════════════════════════\n');
      
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _getNameFromEmail() {
    final email = _currentUser?.email ?? _authService.currentUser?.email ?? 'User';
    if (email == 'User') return 'User';
    
    final username = email.split('@')[0];
    final parts = username.replaceAll('.', ' ').split(' ');
    return parts
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? _buildErrorView()
              : _buildDashboardContent(),
      floatingActionButton: _isLoading || _error != null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SaveSolutionScreen(),
                    ),
                  );
                },
                backgroundColor: const Color(0xFF25d1f4),
                elevation: 4,
                icon: const Icon(Icons.add, color: Color(0xFF101f22), size: 24),
                label: const Text(
                  'Save Solution',
                  style: TextStyle(
                    color: Color(0xFF101f22),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              'Failed to load dashboard',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadDashboardData,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent() {
    return Column(
      children: [
        // Main scrollable content
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16).copyWith(top: MediaQuery.of(context).padding.top + 16, bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundDark.withValues(alpha: 0.9),
                  ),
                  child: Row(
                    children: [
                      // Profile Picture - Dynamic
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            width: 2,
                          ),
                          image: _currentUser?.avatarUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(_currentUser!.avatarUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          color: _currentUser?.avatarUrl == null 
                              ? AppColors.primary.withValues(alpha: 0.2)
                              : null,
                        ),
                        child: _currentUser?.avatarUrl == null
                            ? Center(
                                child: Text(
                                  (_currentUser?.fullName?.isNotEmpty == true)
                                      ? _currentUser!.fullName![0].toUpperCase()
                                      : (_currentUser?.email.isNotEmpty == true)
                                          ? _currentUser!.email[0].toUpperCase()
                                          : 'U',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Welcome Text - Dynamic
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DASHBOARD',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Welcome back, ${_currentUser?.fullName ?? _getNameFromEmail()}',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.27,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Stats Grid
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 165,
                        child: Row(
                          children: [
                            Expanded(child: _buildSolutionsCard()),
                            const SizedBox(width: 12),
                            Expanded(child: _buildLanguagesCard()),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Recent Solutions Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Recent Solutions',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              AppNavigator.navigateToIndex(context, 0); // Navigate to Library
                            },
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                color: Color(0xFF25d1f4),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _recentSolutions.isNotEmpty
                          ? _buildRecentSolutionCard(_recentSolutions.first)
                          : _buildEmptyRecentSolutions(),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        
        // Bottom Navigation - Fixed at bottom
        AppBottomNavigationBar(
          currentIndex: 2, // Dashboard is at index 2
          onTap: (index) {
            if (index != 2) {
              AppNavigator.navigateToIndex(context, index);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSolutionsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18282b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF25d1f4).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.code_outlined, color: Color(0xFF25d1f4), size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF10b981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up, size: 14, color: Color(0xFF10b981)),
                    SizedBox(width: 2),
                    Text(
                      '12%',
                      style: TextStyle(
                        color: Color(0xFF10b981),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text(
            'SOLUTIONS',
            style: TextStyle(
              color: Color(0xFF9cb5ba),
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_stats?.totalSolutions ?? 0}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18282b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF3b82f6).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.language, color: Color(0xFF3b82f6), size: 20),
          ),
          const Spacer(),
          const Text(
            'LANGUAGES',
            style: TextStyle(
              color: Color(0xFF9cb5ba),
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_stats?.totalLanguages ?? 0}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildLanguageBadge('JS', const Color(0xFF1e293b)),
              Transform.translate(
                offset: const Offset(-8, 0),
                child: _buildLanguageBadge('PY', const Color(0xFF334155)),
              ),
              Transform.translate(
                offset: const Offset(-16, 0),
                child: _buildLanguageBadge('RS', const Color(0xFF475569)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageBadge(String text, Color backgroundColor) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF18282b), width: 1.5),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSolutionCard(Solution solution) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18282b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF3b82f6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  solution.language.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF3b82f6),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _formatDate(solution.createdAt),
                style: const TextStyle(
                  color: Color(0xFF64748b),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            solution.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (solution.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              solution.description,
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyRecentSolutions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF18282b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF334155).withValues(alpha: 0.5),
        ),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.code_off,
              size: 48,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            const Text(
              'No solutions yet',
              style: TextStyle(
                color: Color(0xFF64748b),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Save your first solution to see it here',
              style: TextStyle(
                color: Color(0xFF475569),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

}
