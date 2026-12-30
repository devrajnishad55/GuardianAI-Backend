
import 'package:flutter/material.dart';

import '../../core/services/monitoring_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/user_service.dart';
import '../../models/user_model.dart';

import '../auth/login_screen.dart';
import '../intruder/intruder_gallery_screen.dart';
import '../owners/owner_management_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();

  UserModel? user;

  bool loading = true;
  bool monitoring = false;
  bool monitoringLoading = false;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    loadUser();
    checkMonitoringStatus();
  }

  // =========================================================
  // LOAD USER
  // =========================================================

  Future<void> loadUser() async {
    try {
      final userId = await StorageService.getUserId();

      if (userId == null) {
        if (!mounted) return;

        setState(() {
          loading = false;
        });

        return;
      }

      final response = await _userService.getProfile(userId);

      if (!mounted) return;

      setState(() {
        user = UserModel.fromJson(response.data);
        loading = false;
      });
    } catch (e) {
      debugPrint("Dashboard user error: $e");

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  // =========================================================
  // CHECK MONITORING STATUS
  // =========================================================

  Future<void> checkMonitoringStatus() async {
    try {
      final bool running =
          await MonitoringService.isMonitoringRunning();

      if (!mounted) return;

      setState(() {
        monitoring = running;
      });

      if (running) {
        _animationController.repeat();
      } else {
        _animationController.stop();
        _animationController.reset();
      }
    } catch (e) {
      debugPrint(
        "Monitoring status error: $e",
      );
    }
  }

  // =========================================================
  // REFRESH DASHBOARD
  // =========================================================

  Future<void> refreshDashboard() async {
    await Future.wait([
      loadUser(),
      checkMonitoringStatus(),
    ]);
  }

  // =========================================================
  // TOGGLE MONITORING
  // =========================================================

  Future<void> toggleMonitoring(bool value) async {
    if (monitoringLoading) return;

    setState(() {
      monitoringLoading = true;
    });

    try {
      if (value) {
        debugPrint(
          "Starting Guardian AI monitoring...",
        );

        await MonitoringService.startMonitoring();

        final bool running =
            await MonitoringService.isMonitoringRunning();

        if (!mounted) return;

        setState(() {
          monitoring = running;
        });

        if (running) {
          _animationController.repeat();
        }

        _showMessage(
          running
              ? "Guardian AI monitoring is now active"
              : "Unable to start background monitoring",
          success: running,
        );
      } else {
        debugPrint(
          "Stopping Guardian AI monitoring...",
        );

        await MonitoringService.stopMonitoring();

        final bool running =
            await MonitoringService.isMonitoringRunning();

        if (!mounted) return;

        setState(() {
          monitoring = running;
        });

        if (!running) {
          _animationController.stop();
          _animationController.reset();
        }

        _showMessage(
          running
              ? "Background monitoring is still running"
              : "Guardian AI monitoring stopped",
          success: !running,
        );
      }
    } catch (e) {
      debugPrint(
        "Monitoring service error: $e",
      );

      if (!mounted) return;

      setState(() {
        monitoring = false;
      });

      _animationController.stop();
      _animationController.reset();

      _showMessage(
        "Monitoring Error: $e",
        success: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          monitoringLoading = false;
        });
      }
    }
  }

  // =========================================================
  // SHOW MESSAGE
  // =========================================================

  void _showMessage(
    String message, {
    required bool success,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              Icon(
                success
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message),
              ),
            ],
          ),
        ),
      );
  }

  // =========================================================
  // LOGOUT CONFIRMATION
  // =========================================================

  Future<void> confirmLogout() async {
    final bool? shouldLogout =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Logout?",
          ),
          content: Text(
            monitoring
                ? "Background monitoring will also be stopped. Are you sure you want to logout?"
                : "Are you sure you want to logout from Guardian AI?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                "Cancel",
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                "Logout",
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await logout();
    }
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> logout() async {
    try {
      await MonitoringService.stopMonitoring();
    } catch (e) {
      debugPrint(
        "Monitoring stop error during logout: $e",
      );
    }

    await StorageService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // =========================================================
  // OPEN SCREEN
  // =========================================================

  void _openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : user == null
                ? _buildErrorState()
                : RefreshIndicator(
                    onRefresh: refreshDashboard,
                    child: CustomScrollView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Container(
                            padding:
                                const EdgeInsets.fromLTRB(
                              20,
                              20,
                              20,
                              30,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.primary
                                      .withOpacity(0.75),
                                ],
                              ),
                              borderRadius:
                                  const BorderRadius.only(
                                bottomLeft:
                                    Radius.circular(32),
                                bottomRight:
                                    Radius.circular(32),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                // =========================================
                                // TOP BAR
                                // =========================================

                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                        children: [
                                          Text(
                                            _getGreeting(),
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            user!.fullName,
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 26,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Material(
                                      color: Colors.white
                                          .withOpacity(0.15),
                                      borderRadius:
                                          BorderRadius.circular(
                                        16,
                                      ),
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius.circular(
                                          16,
                                        ),
                                        onTap: refreshDashboard,
                                        child: const Padding(
                                          padding: EdgeInsets.all(
                                            12,
                                          ),
                                          child: Icon(
                                            Icons.refresh,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 28),

                                // =========================================
                                // SECURITY STATUS
                                // =========================================

                                Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withOpacity(0.14),
                                    borderRadius:
                                        BorderRadius.circular(24),
                                    border: Border.all(
                                      color: Colors.white
                                          .withOpacity(0.18),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedBuilder(
                                        animation:
                                            _animationController,
                                        builder:
                                            (
                                          context,
                                          child,
                                        ) {
                                          final scale =
                                              monitoring
                                                  ? 1 +
                                                      (_animationController
                                                                  .value *
                                                              0.12)
                                                  : 1.0;

                                          return Transform.scale(
                                            scale: scale,
                                            child: Container(
                                              width: 62,
                                              height: 62,
                                              decoration:
                                                  BoxDecoration(
                                                shape:
                                                    BoxShape.circle,
                                                color: Colors.white
                                                    .withOpacity(
                                                  0.18,
                                                ),
                                              ),
                                              child: Icon(
                                                monitoring
                                                    ? Icons
                                                        .shield
                                                    : Icons
                                                        .shield_outlined,
                                                color: Colors.white,
                                                size: 32,
                                              ),
                                            ),
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 16),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                          children: [
                                            Text(
                                              monitoring
                                                  ? "Device Protected"
                                                  : "Protection Inactive",
                                              style:
                                                  const TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 5,
                                            ),
                                            Text(
                                              monitoring
                                                  ? "Guardian AI is actively monitoring your device."
                                                  : "Turn on monitoring to protect your device.",
                                              style:
                                                  const TextStyle(
                                                color:
                                                    Colors.white70,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SliverPadding(
                          padding: const EdgeInsets.all(20),
                          sliver: SliverList(
                            delegate:
                                SliverChildListDelegate(
                              [
                                // =========================================
                                // MONITORING CARD
                                // =========================================

                                _buildMonitoringSection(
                                  theme,
                                ),

                                const SizedBox(height: 28),

                                // =========================================
                                // QUICK ACTIONS TITLE
                                // =========================================

                                const Text(
                                  "Quick Actions",
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  "Manage your Guardian AI security",
                                  style: TextStyle(
                                    color:
                                        Colors.grey.shade600,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // =========================================
                                // ACTION GRID
                                // =========================================

                                GridView.count(
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 1.05,
                                  children: [
                                    _buildActionCard(
                                      icon:
                                          Icons.photo_library_outlined,
                                      title:
                                          "Intruder Gallery",
                                      subtitle:
                                          "View captures",
                                      onTap: () {
                                        _openScreen(
                                          const IntruderGalleryScreen(),
                                        );
                                      },
                                    ),

                                    _buildActionCard(
                                      icon:
                                          Icons.group_outlined,
                                      title:
                                          "Owner Management",
                                      subtitle:
                                          "Manage owners",
                                      onTap: () {
                                        _openScreen(
                                          const OwnerManagementScreen(),
                                        );
                                      },
                                    ),

                                    _buildActionCard(
                                      icon:
                                          Icons.person_outline,
                                      title: "Profile",
                                      subtitle:
                                          "Your account",
                                      onTap: () {
                                        _openScreen(
                                          const ProfileScreen(),
                                        );
                                      },
                                    ),

                                    _buildActionCard(
                                      icon:
                                          Icons.settings_outlined,
                                      title: "Settings",
                                      subtitle:
                                          "App preferences",
                                      onTap: () {
                                        _openScreen(
                                          const SettingsScreen(),
                                        );
                                      },
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 30),

                                // =========================================
                                // LOGOUT
                                // =========================================

                                OutlinedButton.icon(
                                  onPressed: confirmLogout,
                                  icon: const Icon(
                                    Icons.logout,
                                  ),
                                  label: const Text(
                                    "Logout",
                                  ),
                                  style:
                                      OutlinedButton.styleFrom(
                                    minimumSize:
                                        const Size.fromHeight(
                                      55,
                                    ),
                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(
                                        16,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 15),

                                Center(
                                  child: Text(
                                    "Guardian AI • Your personal security companion",
                                    textAlign:
                                        TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          Colors.grey.shade500,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  // =========================================================
  // MONITORING SECTION
  // =========================================================

  Widget _buildMonitoringSection(
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: theme.colorScheme.surface,
        border: Border.all(
          color: monitoring
              ? theme.colorScheme.primary.withOpacity(
                  0.35,
                )
              : Colors.grey.withOpacity(
                  0.18,
                ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              0.05,
            ),
            blurRadius: 18,
            offset: const Offset(
              0,
              8,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(16),
                  color: monitoring
                      ? theme.colorScheme.primary
                          .withOpacity(0.12)
                      : Colors.grey.withOpacity(
                          0.12,
                        ),
                ),
                child: Icon(
                  Icons.security,
                  color: monitoring
                      ? theme.colorScheme.primary
                      : Colors.grey,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Background Monitoring",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      monitoring
                          ? "Active and protecting your device"
                          : "Currently turned off",
                      style: TextStyle(
                        color: monitoring
                            ? theme.colorScheme.primary
                            : Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              monitoringLoading
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2.5,
                      ),
                    )
                  : Switch(
                      value: monitoring,
                      onChanged: toggleMonitoring,
                    ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(14),
              color: monitoring
                  ? theme.colorScheme.primary
                      .withOpacity(0.08)
                  : Colors.grey.withOpacity(0.08),
            ),
            child: Row(
              children: [
                Icon(
                  monitoring
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                  size: 20,
                  color: monitoring
                      ? theme.colorScheme.primary
                      : Colors.grey,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    monitoring
                        ? "Unknown person detection is enabled."
                        : "Enable monitoring to start device protection.",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ACTION CARD
  // =========================================================

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.grey.withOpacity(0.12),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(15),
                  color: theme.colorScheme.primary
                      .withOpacity(0.10),
                ),
                child: Icon(
                  icon,
                  color: theme.colorScheme.primary,
                ),
              ),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_off_outlined,
              size: 70,
            ),
            const SizedBox(height: 18),
            const Text(
              "Unable to load your profile",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Please check your connection and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  loading = true;
                });

                loadUser();
              },
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                "Retry",
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // GREETING
  // =========================================================

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return "Good Morning 👋";
    }

    if (hour < 17) {
      return "Good Afternoon 👋";
    }

    return "Good Evening 👋";
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}





