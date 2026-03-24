import 'dart:async';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../core/utils/helper_functions.dart';
import '../../../domain/entities/report_graphical_data.dart';
import '../../providers/report_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/premium_loading_overlay.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final String _selectedChannel = 'All';
  String _selectedChatType = 'My Chats';
  DateTime? _startDate;
  DateTime? _endDate;
  final int _currentPage = 1;
  int _cursor = 1;
  final int _limit = 10;
  
  String? _agentId;
  int? _mainSuperAdminId;

  // Auto refresh
  Timer? _refreshTimer;
  bool _isAutoRefreshEnabled = false;
  static const Duration _refreshInterval = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Default to one month data as requested
    _endDate = DateTime.now();
    _startDate = DateTime.now().subtract(const Duration(days: 30));
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      setState(() {
        _agentId = userData['id']?.toString() ?? "163";
        _mainSuperAdminId = int.tryParse(userData['mainSuperAdminId']?.toString() ?? userData['id']?.toString() ?? '163') ?? 163;
      });
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (_agentId == null || _mainSuperAdminId == null || _startDate == null || _endDate == null) return;

    final provider = context.read<ReportProvider>();
    
    final startISO = _startDate!.toUtc().toIso8601String();
    final endISO = _endDate!.toUtc().toIso8601String();
    
    final source = _selectedChannel == 'All' ? 'all' : _selectedChannel.toLowerCase();
    const type = 'mychat'; // Default to mychat as tabs are removed

    await Future.wait([
      provider.loadTabularData(
        agentId: _agentId!,
        mainSuperAdminId: _mainSuperAdminId!,
        start: startISO,
        end: endISO,
        source: source,
        type: type,
        cursor: _cursor,
        limit: _limit,
      ),
      provider.loadGraphicalData(
        agentId: _agentId!,
        mainSuperAdminId: _mainSuperAdminId!,
        start: _startDate!.toIso8601String(),
        end: _endDate!.toIso8601String(),
        type: type,
      ),
    ]);
  }

  void _toggleAutoRefresh() {
    setState(() {
      _isAutoRefreshEnabled = !_isAutoRefreshEnabled;
      if (_isAutoRefreshEnabled) {
        _startAutoRefresh();
      } else {
        _stopAutoRefresh();
      }
    });
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (timer) {
      if (mounted) {
        _loadData();
      }
    });
  }

  void _stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadData();
    }
  }

  String _formatDateRange() {
    if (_startDate == null || _endDate == null) {
      return 'Select Date Range';
    }
    final startStr = DateFormat('MMM dd').format(_startDate!);
    final endStr = DateFormat('MMM dd').format(_endDate!);
    return '$startStr - $endStr';
  }

  Future<void> _exportToCSV() async {
    final provider = context.read<ReportProvider>();
    final tabularData = provider.tabularData;
    
    if (tabularData == null || tabularData.chatData.isEmpty) {
      Fluttertoast.showToast(
        msg: 'No data to export',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    try {
      final List<List<dynamic>> csvData = [];
      csvData.add(['SR.NO', 'CUSTOMER', 'TIMESTAMP', 'CHANNEL', 'PAGE NAME', 'AGENT NAME', 'LABELS']);
      
      for (int i = 0; i < tabularData.chatData.length; i++) {
        final item = tabularData.chatData[i];
        final timestamp = int.tryParse(item.date) ?? 0;
        final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final formattedDate = DateFormat('MM/dd/yyyy, hh:mm:ss a').format(date);
        
        // Format channel name
        String channelName = item.source;
        if (channelName.isNotEmpty) {
          channelName = channelName[0].toUpperCase() + channelName.substring(1);
        }
        
        csvData.add([
          i + 1,
          item.customerName,
          formattedDate,
          channelName,
          item.pageName,
          item.agentName,
          item.labels ?? 'N/A',
        ]);
      }

      const converter = ListToCsvConverter();
      final csvString = converter.convert(csvData);
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvString);
      final xFile = XFile(file.path);
      await Share.shareXFiles([xFile], text: 'Report Data');
      
      Fluttertoast.showToast(
        msg: 'CSV exported successfully',
        toastLength: Toast.LENGTH_SHORT,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to export CSV: $e',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          CustomAppBar(
            title: 'Reports',
            subtitle: 'Access reports and performance metrics to analyze progress.',
            onBackPressed: () => Navigator.pop(context),
            showBackButton: false,
            rightWidget: IconButton(
              icon: Icon(
                _isAutoRefreshEnabled ? Icons.refresh : Icons.refresh_outlined,
                color: _isAutoRefreshEnabled 
                    ? const Color(0xFF4D1277) 
                    : const Color(0xFF64748B),
              ),
              onPressed: _toggleAutoRefresh,
              tooltip: _isAutoRefreshEnabled 
                  ? 'Auto refresh enabled (30s)' 
                  : 'Enable auto refresh',
            ),
          ),
          Expanded(
            child: Consumer<ReportProvider>(
              builder: (context, provider, _) {
                return Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          // Channel Filters
                          _buildChannelFilters(provider),
                          const SizedBox(height: 20),
                          // Date Range and Page Filters
                          _buildFiltersRow(),
                          const SizedBox(height: 24),
                          // All Chats Chart
                          _buildAllChatsCard(provider),
                          const SizedBox(height: 24),
                          // Customers Received Card
                          _buildCustomersReceivedCard(provider),
                          const SizedBox(height: 24),
                          // Pages Breakdown Card
                          _buildPagesBreakdownCard(provider),
                          const SizedBox(height: 24),
                          // Detailed Report Table
                          _buildDetailedReportTable(provider),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                    PremiumLoadingOverlay(
                      isVisible: provider.isLoading,
                      message: "Generative insightful reports...",
                    ),
                  ],
                );
              },
            ),
          ),
],
        ),
    );
  }


  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[200] : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE5E9F0),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? const Color(0xFF1A1A1A) : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChannelFilters(ReportProvider provider) {
    final graphicalData = provider.graphicalData;
    int facebookCount = 0;
    int instagramCount = 0;
    int whatsappCount = 0;
    
    for (var item in graphicalData) {
      if (item.source == 'facebook') facebookCount += item.count;
      if (item.source == 'instagram') instagramCount += item.count;
      if (item.source == 'whatsapp') whatsappCount += item.count;
    }

    return Row(
      children: [
        _buildChannelPill('Facebook', facebookCount, const Color(0xFF1877F2)),
        const SizedBox(width: 8),
        _buildChannelPill('Instagram', instagramCount, const Color(0xFFE4405F)),
        const SizedBox(width: 8),
        Expanded(
          child: _buildChannelPill('Whatsapp', whatsappCount, const Color(0xFF25D366)),
        ),
      ],
    );
  }

  Widget _buildChannelPill(String platform, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            platform,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatTypeToggles() {
    return Row(
      children: [
        Expanded(
          child: _buildChatTypeButton(
            'My Chats',
            _selectedChatType == 'My Chats',
            () {
              setState(() {
                _selectedChatType = 'My Chats';
                _cursor = 1;
              });
              _loadData();
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildChatTypeButton(
            'Agents Chats',
            _selectedChatType == 'Agents Chats',
            () {
              setState(() {
                _selectedChatType = 'Agents Chats';
                _cursor = 1;
              });
              _loadData();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChatTypeButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4D1277) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE5E9F0),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersRow() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _selectDateRange,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical:8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E9F0), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDateRange(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

      ],
    );
  }

  Widget _buildAllChatsCard(ReportProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'All Chats',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, color: Color(0xFF64748B)),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _buildBarChart(provider),
          ),
          const SizedBox(height: 16),
          _buildChartLegend(),
        ],
      ),
    );
  }

  Widget _buildBarChart(ReportProvider provider) {
    final graphicalData = provider.graphicalData;
    
    if (graphicalData.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final Map<String, Map<String, int>> groupedData = {};
    for (var item in graphicalData) {
      if (!groupedData.containsKey(item.date)) {
        groupedData[item.date] = {};
      }
      groupedData[item.date]![item.source] = 
          (groupedData[item.date]![item.source] ?? 0) + item.count;
    }

    final dates = groupedData.keys.toList()..sort();
    if (dates.isEmpty) return const SizedBox();

    final barGroups = <BarChartGroupData>[];
    final maxY = graphicalData.fold(0, (max, item) => item.count > max ? item.count : max).toDouble();

    for (int i = 0; i < dates.length; i++) {
      final date = dates[i];
      final dateData = groupedData[date] ?? {};
      
      final bars = <BarChartRodData>[];
      if (dateData.containsKey('facebook')) {
        bars.add(BarChartRodData(
          toY: dateData['facebook']!.toDouble(),
          color: const Color(0xFF1877F2),
          width: 20,
        ));
      }
      if (dateData.containsKey('whatsapp')) {
        bars.add(BarChartRodData(
          toY: dateData['whatsapp']!.toDouble(),
          color: const Color(0xFF25D366),
          width: 20,
        ));
      }
      if (dateData.containsKey('instagram')) {
        bars.add(BarChartRodData(
          toY: dateData['instagram']!.toDouble(),
          color: const Color(0xFFE4405F),
          width: 20,
        ));
      }

      barGroups.add(BarChartGroupData(
        x: i,
        barRods: bars,
        barsSpace: 4,
      ));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate chart width based on number of dates (at least 80px per date group)
        final double chartWidth = (dates.length * 70.0).clamp(constraints.maxWidth, double.infinity);
        
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: chartWidth,
            child: Padding(
              padding: const EdgeInsets.only(right: 20), // Add padding for the last date
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY > 0 ? (maxY * 1.25).ceilToDouble() : 5.0, // Add 25% buffer
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                     // tooltipBgColor: Colors.white,
                      tooltipBorder: const BorderSide(color: Color(0xFFE5E9F0), width: 1),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        String platform = '';
                        switch (rodIndex) {
                          case 0: platform = 'FB'; break;
                          case 1: platform = 'WA'; break;
                          case 2: platform = 'IG'; break;
                        }
                        return BarTooltipItem(
                          '$platform: ${rod.toY.toInt()}',
                          const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < dates.length) {
                            String dateStr = dates[value.toInt()];
                            // Shorten date if it's too long
                            if (dateStr.contains('-')) {
                              final parts = dateStr.split('-');
                              if (parts.length >= 3) {
                                dateStr = '${parts[1]}/${parts[2]}';
                              }
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                dateStr,
                                style: const TextStyle(
                                  color: Color(0xFF838383),
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 40,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          // Show integers only
                          if (value % 1 == 0) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(
                                color: Color(0xFF838383),
                                fontSize: 10,
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                        reservedSize: 35,
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY > 5 ? (maxY / 5) : 1.0,
                    getDrawingHorizontalLine: (value) {
                      return const FlLine(
                        color: Color(0xFFE5E9F0),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(const Color(0xFF1877F2), 'Facebook'),
        const SizedBox(width: 16),
        _buildLegendItem(const Color(0xFF25D366), 'Whatsapp'),
        const SizedBox(width: 16),
        _buildLegendItem(const Color(0xFFE4405F), 'Instagram'),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF838383),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomersReceivedCard(ReportProvider provider) {
    final tabularData = provider.tabularData;
    final customersReceived = tabularData?.dataCounts ?? 0;
    const previousCount = 1; // This would come from previous period data
    final percentageChange = previousCount > 0 
        ? ((customersReceived - previousCount) / previousCount * 100).round()
        : 100;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CUSTOMERS RECEIVED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$customersReceived',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                  letterSpacing: -1,
                ),
              ),

            ],
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF4D1277).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.people,
              color: Color(0xFF4D1277),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagesBreakdownCard(ReportProvider provider) {
    final graphicalData = provider.graphicalData;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Pages Breakdown',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    'i',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildDonutChart(graphicalData),
        ],
      ),
    );
  }

  Widget _buildDonutChart(List<ReportGraphicalData> data) {
    if (data.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final Map<String, int> pageCounts = {};
    for (var item in data) {
      pageCounts[item.pageName] = (pageCounts[item.pageName] ?? 0) + item.count;
    }

    final pages = pageCounts.entries.toList();
    final total = pages.fold(0, (sum, entry) => sum + entry.value);

    if (total == 0) {
      return const Center(child: Text('No data available'));
    }

    final sections = <PieChartSectionData>[];
    final colors = [
      const Color(0xFF4D1277),
      Colors.purple.shade300,
    ];

    for (int i = 0; i < pages.length; i++) {
      final page = pages[i];
      final percentage = (page.value / total * 100).round();
      sections.add(
        PieChartSectionData(
          value: page.value.toDouble(),
          color: colors[i % colors.length],
          radius: 25,
          showTitle: false,
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 60,
                  sectionsSpace: 2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ...pages.asMap().entries.map((entry) {
          final index = entry.key;
          final page = entry.value;
          final percentage = (page.value / total * 100).round();
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors[index % colors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    page.key,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                Text(
                  '$percentage% • ${page.value} Chat${page.value != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDetailedReportTable(ReportProvider provider) {
    final tabularData = provider.tabularData;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detailed Report',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _exportToCSV,
                icon: const Icon(Icons.arrow_upward, size: 12),
                label: const Text('Export', style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4D1277),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (provider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (tabularData == null || tabularData.chatData.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'No data available',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(
                        color: Colors.grey[200]!,
                        width: 1,
                      ),
                    ),
                    columnWidths: const {
                      0: FixedColumnWidth(60),  // SR.NO
                      1: FixedColumnWidth(120), // CUSTOMER
                      2: FixedColumnWidth(100), // TIMESTAMP
                      3: FixedColumnWidth(100), // CHANNEL
                      4: FixedColumnWidth(150), // PAGE NAME
                      5: FixedColumnWidth(120), // AGENT NAME
                      6: FixedColumnWidth(150), // LABELS
                    },
                    children: [
                      // Header
                      TableRow(
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                        ),
                        children: [
                          _buildTableCell('SR.NO', isHeader: true),
                          _buildTableCell('CUSTOMER', isHeader: true),
                          _buildTableCell('TIMESTAMP', isHeader: true),
                          _buildTableCell('CHANNEL', isHeader: true),
                          _buildTableCell('PAGE NAME', isHeader: true),
                          _buildTableCell('AGENT NAME', isHeader: true),
                          _buildTableCell('LABELS', isHeader: true),
                        ],
                      ),
                      // Data rows
                      ...tabularData.chatData.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        final timestamp = int.tryParse(item.date) ?? 0;
                        final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
                        final formattedDate = DateFormat('MM-dd-yyyy').format(date);
                        
                        // Format channel name
                        String channelName = item.source;
                        if (channelName.isNotEmpty) {
                          channelName = channelName[0].toUpperCase() + channelName.substring(1);
                        }
                        
                        // Format labels (handle null)
                        String labelsText = item.labels ?? 'N/A';
                        
                        return TableRow(
                          children: [
                            _buildTableCell('${((_cursor - 1) * _limit) + index + 1}'),
                            _buildTableCell(item.customerName),
                            _buildTableCell(formattedDate),
                            _buildTableCell(channelName),
                            _buildTableCell(item.pageName),
                            _buildTableCell(item.agentName),
                            _buildTableCell(labelsText),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Pagination Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _cursor > 1 ? () {
                        setState(() {
                          _cursor--;
                        });
                        _loadData();
                      } : null,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4D1277).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Page $_cursor',
                        style: const TextStyle(
                          color: Color(0xFF4D1277),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: tabularData.hasNextPage ? () {
                        setState(() {
                          _cursor++;
                        });
                        _loadData();
                      } : null,
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? FontWeight.w600 : FontWeight.w400,
          color: isHeader ? const Color(0xFF64748B) : const Color(0xFF1A1A1A),
        ),
      ),
    );
  }
}
