import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/dashboard_constants.dart';
import '../../../core/utils/helper_functions.dart';
import '../../../domain/entities/chat_count_per_page_per_day.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/chat_subscription_provider.dart';
import '../../widgets/layout/bottom_nav_bar.dart';
import '../../widgets/premium_loading_overlay.dart';
import '../../../core/services/notification_service.dart';
import '../../providers/connectivity_provider.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? agentId;
  String? _panelType;
  int? _mainSuperAdminId;
  String? _userPicture;
  String _userName = "..."; // Loading state
  
  // Individual timeFrame for each metric card
  String _totalSalesTimeFrame = DashboardConstants.defaultSalesTimeFrame;
  String _activeChatsTimeFrame = DashboardConstants.defaultActiveChatsTimeFrame;
  String _closedChatsTimeFrame = DashboardConstants.defaultClosedChatsTimeFrame;
  String _totalChatsTimeFrame = DashboardConstants.defaultTotalChatsTimeFrame;
  String _chatVolumeTimeFrame = DashboardConstants.defaultChatVolumeTimeFrame;


  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Register for auto-refresh when connection is restored
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ConnectivityProvider>().registerReconnectCallback(_refreshDashboardData);
      }
    });
    // Ensure FCM token is registered correctly on app startup/screen load
    NotificationService().registerTokenOnServer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Removed context.watch from here to optimize performance.
    // Dashboard data already refreshes via _loadUserData in initState.
  }

  @override
  void dispose() {
    // Unregister auto-refresh callback to prevent memory leaks
    if (mounted) {
      context.read<ConnectivityProvider>().unregisterReconnectCallback(_refreshDashboardData);
    }
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      final loadedAgentId = userData['id']?.toString() ?? userData['agentId']?.toString() ?? "163";
      final loadedPanelType = userData['designation']?['paneltype'] ?? 'SUPERADMIN';
      final loadedMainSuperAdminId = int.tryParse(userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString() ?? '163') ?? 163;
      
      if (mounted) {
        // Initialize chat subscriptions
        context.read<ChatSubscriptionProvider>().setAvailable(true);
        setState(() {
          agentId = loadedAgentId;
          _panelType = loadedPanelType;
          _mainSuperAdminId = loadedMainSuperAdminId;
          _userPicture = userData['picture']?.toString();
          // Prioritize 'name' over 'username' to match user expectation
          _userName = userData['name']?.toString() ?? userData['username']?.toString() ?? "User";
        });
        
        // Parallelized loading for better performance
        _refreshDashboardData();
      }
    }
  }

  Future<void> _refreshDashboardData() async {
    if (agentId == null || _mainSuperAdminId == null) return;
    
    final provider = context.read<DashboardProvider>();
    final agentIdInt = int.tryParse(agentId ?? '0') ?? 0;
    
    if (agentIdInt > 0) {
      // Use both agentId and mainSuperAdminId for broader data visibility if superadmin
      final List<int> idsToFetch = (_panelType == 'SUPERADMIN') 
          ? [agentIdInt, _mainSuperAdminId!] 
          : [agentIdInt];

      await provider.loadDashboardData(
        agentId: idsToFetch,
        timeFrame: 'week', // Default to week for more data on first load
      );

      // Load dashboard users for detailed lists
      await provider.loadDashboardUsers(
        paneltype: _panelType,
        mainSuperAdminId: _mainSuperAdminId,
        agentId: agentIdInt,
        cursor: 0,
        limit: 100,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: CustomBottomNavBar(selectedIndex: 0),
      body: SafeArea(
        child: Consumer<DashboardProvider>(
          builder: (context, provider, _) {
            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: _refreshDashboardData,
                  color: const Color(0xFF4D1277),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 32),
                        // Quick Stats Metrics
                        _buildMetricCardsGrid(provider),
                        const SizedBox(height: 32),
                        // Redesigned Pending Chats section
                        _buildPendingActionsSection(provider),
                        const SizedBox(height: 32),
                        // Activity Trends (Line Chart)
                        _buildChartSection(provider),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                // Premium Overlay Loader
                PremiumLoadingOverlay(
                  isVisible: provider.isLoading,
                  message: "Freshening your data...",
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF4D1277),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4D1277),
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[200],
          backgroundImage: _userPicture != null && _userPicture!.isNotEmpty
              ? NetworkImage(_userPicture!)
              : null,
          child: _userPicture == null || _userPicture!.isEmpty
              ? Text(
                  _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                    color: Color(0xFF4D1277),
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
      ],
    );
  }



  Widget _buildMetricCardsGrid(DashboardProvider provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                provider: provider,
                icon: Icons.trending_up,
                iconColor: const Color(0xFF10B981),
                value: provider.salesDoneCount?.count.toString() ?? "0",
                label: "Total Sales",
                timeFrame: _totalSalesTimeFrame,
                onTimeFrameChanged: (value) {
                  setState(() => _totalSalesTimeFrame = value);
                  _updateMetric(provider, 'sales', value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                provider: provider,
                icon: Icons.check_circle_outline,
                iconColor: const Color(0xFFFFB84D),
                value: provider.activeChatCount?.count.toString() ?? "0",
                label: "Active Chats",
                timeFrame: _activeChatsTimeFrame,
                onTimeFrameChanged: (value) {
                  setState(() => _activeChatsTimeFrame = value);
                  _updateMetric(provider, 'active', value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                provider: provider,
                icon: Icons.close_rounded,
                iconColor: const Color(0xFFEF4444),
                value: provider.closedChats?.count.toString() ?? "0",
                label: "Closed Chats",
                timeFrame: _closedChatsTimeFrame,
                onTimeFrameChanged: (value) {
                  setState(() => _closedChatsTimeFrame = value);
                  _updateMetric(provider, 'closed', value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                provider: provider,
                icon: Icons.chat_bubble_outline,
                iconColor: const Color(0xFF8B5CF6),
                value: provider.totalChatCount?.count.toString() ?? "0",
                label: "Total Chats",
                timeFrame: _totalChatsTimeFrame,
                onTimeFrameChanged: (value) {
                  setState(() => _totalChatsTimeFrame = value);
                  _updateMetric(provider, 'total', value);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _updateMetric(DashboardProvider provider, String metricType, String timeFrame) {
    if (agentId == null) return;
    final agentIdInt = int.tryParse(agentId ?? '0') ?? 0;
    if (agentIdInt > 0) {
      switch (metricType) {
        case DashboardConstants.metricTypeSales:
          provider.loadSalesDoneCount(agentId: [agentIdInt], timeFrame: timeFrame);
          break;
        case DashboardConstants.metricTypeActive:
          provider.loadActiveChatCount(agentId: [agentIdInt], timeFrame: timeFrame);
          break;
        case DashboardConstants.metricTypeClosed:
          provider.loadClosedChats(agentId: [agentIdInt], timeFrame: timeFrame);
          break;
        case DashboardConstants.metricTypeTotal:
          provider.loadTotalChatCount(agentId: [agentIdInt], timeFrame: timeFrame);
          break;
      }
    }
  }

  Widget _buildMetricCard({
    required DashboardProvider provider,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String timeFrame,
    required Function(String) onTimeFrameChanged,
  }) {
    // Trend data simulation based on label
    final double trendValue = label == "Closed Chats" ? -2.0 : (label == "Total Sales" ? 12.0 : (label == "Active Chats" ? 5.0 : 8.0));
    final bool isPositive = trendValue >= 0;
    final String trendText = "${isPositive ? '+' : ''}${trendValue.toInt()}%";
    final Color trendBg = isPositive ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);
    final Color trendColor = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.borderLight.withOpacity(0.2),
        borderRadius: BorderRadius.circular(24),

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
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: trendBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  trendText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: trendColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF838383),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _calculateTrend(String label, String value) {
    // Placeholder trend calculation - replace with actual API data if available
    final trendData = DashboardConstants.getTrendData();
    return trendData[label] ?? DashboardConstants.getDefaultTrend();
  }

  Widget _buildTimeFrameDropdown(String currentValue, Function(String) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 14,
            color: Color(0xFF64748B),
          ),
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.w500,
          ),
          items: DashboardConstants.timeFrameDropdownItems.map((item) {
            return DropdownMenuItem(
              value: item['value'],
              child: Text(item['label']!),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildPendingActionsSection(DashboardProvider provider) {
    final pendingChats = provider.pendingChats;
    final int facebookCount = pendingChats?.facebook ?? 0;
    final int whatsappCount = pendingChats?.whatsapp ?? 0;
    final int instagramCount = pendingChats?.instagram ?? 0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pending Chats',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: Color(0xFF4D1277),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPlatformCard(
            platform: "WhatsApp",
            subtext: "$whatsappCount new messages",
            icon: Icons.chat_bubble_rounded,
            color: const Color(0xFF4D1277),
            onTap: () => _showPendingDialog(context, "WhatsApp"),
          ),
          const SizedBox(height: 12),
          _buildPlatformCard(
            platform: "Instagram",
            subtext: "$instagramCount new inquiries",
            icon: Icons.camera_alt_rounded,
            color: const Color(0xFF10B981),
            onTap: () => _showPendingDialog(context, "Instagram"),
          ),
          const SizedBox(height: 12),
          _buildPlatformCard(
            platform: "Facebook",
            subtext: "$facebookCount direct messages",
            icon: Icons.facebook_rounded,
            color: const Color(0xFF94A3B8),
            onTap: () => _showPendingDialog(context, "Facebook"),
          ),
          const SizedBox(height: 12),
          _buildPlatformCard(
            platform: "Facebook Comments",
            subtext: "12 recent comments", // Placeholder as per mockup
            icon: Icons.comment_rounded,
            color: const Color(0xFF8B5CF6),
            onTap: () => _showPendingDialog(context, "Facebook Comments"),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformCard({
    required String platform,
    required String subtext,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  platform,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                Text(
                  subtext,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF838383),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4D1277),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "View",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showPendingDialog(BuildContext context, String platform) {
    showDialog(
      context: context,
      builder: (context) => _PendingChatsDialog(platform: platform),
    );
  }







  Widget _buildChartSection(DashboardProvider provider) {
    if (provider.isLoading && provider.chatCountPerPagePerDay.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const Text(
                    'Graph',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildLegendDot(const Color(0xFF4D1277), "WhatsApp"),
                  const SizedBox(width: 12),
                  _buildLegendDot(const Color(0xFF10B981), "Instagram"),
                  const SizedBox(width: 12),
                  _buildLegendDot(const Color(0xFF94A3B8), "Facebook"),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildLineChart(provider.chatCountPerPagePerDay),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeFrameToggle(String label, String value, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4D1277) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE5E9F0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }

  void _updateChatVolume(DashboardProvider provider, String timeFrame) {
    if (agentId == null) return;
    final agentIdInt = int.tryParse(agentId ?? AppStrings.zero) ?? 0;
    if (agentIdInt > 0) {
      provider.loadChatCountPerPagePerDay(
        agentId: [agentIdInt],
        source: 'all',
        timeFrame: timeFrame,
      );
    }
  }

  Widget _buildLineChart(List<ChatCountPerPagePerDay> chatData) {
    final now = DateTime.now();
    final last7Days = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return DateFormat('yyyy-MM-dd').format(date);
    });

    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final last7DaysNames = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return weekdays[date.weekday - 1];
    });

    // Group data by date and source
    final Map<String, Map<String, int>> groupedData = {};
    for (var item in chatData) {
      // Normalize date: handles "2026-03-07T00:00:00.000Z" -> "2026-03-07"
      String itemDate = item.date;
      if (itemDate.contains('T')) {
        itemDate = itemDate.split('T')[0];
      }
      
      if (!groupedData.containsKey(itemDate)) {
        groupedData[itemDate] = {};
      }
      
      // Case-insensitive source matching
      final String sourceKey = item.source.toLowerCase();
      groupedData[itemDate]![sourceKey] = 
          (groupedData[itemDate]![sourceKey] ?? 0) + item.count;
    }

    final fbSpots = <FlSpot>[];
    final waSpots = <FlSpot>[];
    final igSpots = <FlSpot>[];

    for (int i = 0; i < last7Days.length; i++) {
      final date = last7Days[i];
      final dayData = groupedData[date] ?? {};
      fbSpots.add(FlSpot(i.toDouble(), (dayData['facebook'] ?? 0).toDouble()));
      waSpots.add(FlSpot(i.toDouble(), (dayData['whatsapp'] ?? 0).toDouble()));
      igSpots.add(FlSpot(i.toDouble(), (dayData['instagram'] ?? 0).toDouble()));
    }

    final maxY = [
      ...fbSpots.map((s) => s.y),
      ...waSpots.map((s) => s.y),
      ...igSpots.map((s) => s.y),
    ].fold(0.0, (a, b) => a > b ? a : b);

    // Using abbreviated weekday names for 7-day graph
    final List<String> xAxisLabels = last7DaysNames.map((n) => n.substring(0, 3).toUpperCase()).toList();

    return Column(
      children: [
        const SizedBox(height: 24),
        SizedBox(
          height: 240,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY > 0 ? (maxY / 4).ceil().toDouble() : 1,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey[100]!,
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 && value.toInt() < xAxisLabels.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Text(
                            xAxisLabels[value.toInt()],
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }
                      return const Text('');
                    },
                    reservedSize: 30,
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                _buildLineChartBarData(waSpots, const Color(0xFF4D1277)),
                _buildLineChartBarData(igSpots, const Color(0xFF10B981)),
                _buildLineChartBarData(fbSpots, const Color(0xFF94A3B8)),
              ],
              minX: 0,
              maxX: 6,
              minY: 0,
              maxY: maxY > 0 ? maxY * 1.2 : 5,
            ),
          ),
        ),
      ],
    );
  }

  LineChartBarData _buildLineChartBarData(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );
  }

  Widget _buildChartLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
      ],
    );
  }



  Widget _buildPlatformDistributionSection(DashboardProvider provider) {
    final pendingChats = provider.pendingChats;
    int facebookCount = pendingChats?.facebook ?? 0;
    int whatsappCount = pendingChats?.whatsapp ?? 0;
    int instagramCount = pendingChats?.instagram ?? 0;
    final total = facebookCount + whatsappCount + instagramCount;
    
    // Percentages
    final facebookPercent = total > 0 ? (facebookCount / total * 100).round() : 0;
    final whatsappPercent = total > 0 ? (whatsappCount / total * 100).round() : 0;
    final instagramPercent = total > 0 ? (instagramCount / total * 100).round() : 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chat Statistics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    _buildStyledPlatformItem(
                      color: const Color(0xFF1877F2),
                      platform: "Facebook",
                      count: facebookCount,
                      percent: facebookPercent,
                      icon: Icons.facebook_rounded,
                    ),
                    const SizedBox(height: 12),
                    _buildStyledPlatformItem(
                      color: const Color(0xFF25D366),
                      platform: "WhatsApp",
                      count: whatsappCount,
                      percent: whatsappPercent,
                      icon: Icons.chat_bubble_rounded,
                    ),
                    const SizedBox(height: 12),
                    _buildStyledPlatformItem(
                      color: const Color(0xFFE4405F),
                      platform: "Instagram",
                      count: instagramCount,
                      percent: instagramPercent,
                      icon: Icons.camera_alt_rounded,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 160,
                  child: _buildEnhancedDonutChart(
                    facebookPercent: facebookPercent,
                    whatsappPercent: whatsappPercent,
                    instagramPercent: instagramPercent,
                    total: total,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStyledPlatformItem({
    required Color color,
    required String platform,
    required int count,
    required int percent,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.1), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              platform,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey[800]),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                count.toString(),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
              ),
              Text(
                "$percent%",
                style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedDonutChart({
    required int facebookPercent,
    required int whatsappPercent,
    required int instagramPercent,
    required int total,
  }) {
    // If all are zero, show a placeholder grey ring
    final bool isEmpty = facebookPercent == 0 && whatsappPercent == 0 && instagramPercent == 0;
    
    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: 4,
            centerSpaceRadius: 45,
            sections: isEmpty 
              ? [
                  PieChartSectionData(
                    value: 100,
                    color: Colors.grey[200],
                    title: '',
                    radius: 12,
                  ),
                ]
              : [
                  if (facebookPercent > 0)
                    PieChartSectionData(
                      value: facebookPercent.toDouble(),
                      color: const Color(0xFF1877F2),
                      title: '',
                      radius: 12,
                    ),
                  if (whatsappPercent > 0)
                    PieChartSectionData(
                      value: whatsappPercent.toDouble(),
                      color: const Color(0xFF25D366),
                      title: '',
                      radius: 12,
                    ),
                  if (instagramPercent > 0)
                    PieChartSectionData(
                      value: instagramPercent.toDouble(),
                      color: const Color(0xFFE4405F),
                      title: '',
                      radius: 12,
                    ),
                ],
          ),
          swapAnimationDuration: const Duration(milliseconds: 600),
          swapAnimationCurve: Curves.decelerate,
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatTotal(total),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
                letterSpacing: -0.5,
              ),
            ),
            Text(
              "TOTAL",
              style: TextStyle(
                fontSize: 9, 
                fontWeight: FontWeight.w800, 
                color: Colors.grey[400],
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ],
    );
  }




  String _formatTotal(int total) {
    if (total >= 1000) {
      return '${(total / 1000).toStringAsFixed(1)}k';
    }
    return total.toString();
  }
}

class _PendingChatsDialog extends StatelessWidget {
  final String platform;

  const _PendingChatsDialog({required this.platform});

  @override
  Widget build(BuildContext context) {
    // Mock data based on mockup image 2
    final List<Map<String, dynamic>> items = [
      {'name': 'Internet Deals', 'count': 1, 'initials': 'In', 'color': const Color(0xFF4D1277), 'verified': true},
      {'name': 'Cable TV Pro', 'count': 402, 'initials': 'Ca', 'color': const Color(0xFF4F46E5), 'verified': false},
      {'name': 'Best Wireless', 'count': 15, 'initials': 'Be', 'color': const Color(0xFFD92AD0), 'verified': false},
      {'name': 'Smart Home Hub', 'count': 0, 'initials': 'Sm', 'color': const Color(0xFF1F2937), 'verified': false},
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF9F7FF),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Color(0xFF838383)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '$platform Pending Comments',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E1F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "418", // Mock total
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4D1277),
                          ),
                        ),
                        Text(
                          "TOTAL",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4D1277).withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: item['color'],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  item['initials'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            if (item['verified'])
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_circle,
                                    color: Color(0xFF3B82F6),
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              Text(
                                '${item['count']} pending comment${item['count'] != 1 ? 's' : ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: item['count'] > 0 ? const Color(0xFF4D1277) : const Color(0xFF838383),
                                  fontWeight: item['count'] > 0 ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFE5E9F0), size: 16),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

