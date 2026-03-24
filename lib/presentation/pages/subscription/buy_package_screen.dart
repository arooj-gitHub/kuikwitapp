import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/package.dart';
import '../../providers/subscription_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart' as custom_error_widget;
import 'package:kuikwit/core/di/injection_container.dart' as di;
import 'checkout_bottom_sheet.dart';

import '../auth/sign_in_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../../../core/utils/helper_functions.dart';

class BuyPackageScreen extends StatefulWidget {
  const BuyPackageScreen({super.key});

  @override
  State<BuyPackageScreen> createState() => _BuyPackageScreenState();
}

class _BuyPackageScreenState extends State<BuyPackageScreen> {
  bool _isMonthly = false; // Default to yearly
  bool _showTrialExpiredBanner = false;

  late final SubscriptionProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = di.sl<SubscriptionProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.loadPackages();
      _checkTrialStatus();
    });
  }

  Future<void> _handleLogout() async {
    await HelperFunctions.clearUserData();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _checkTrialStatus() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      final hasTrial = userData['hasTrial']?.toString();
      final plans = userData['plans']?.toString();
      final noPlan = plans == null || plans == 'null' || plans.isEmpty || plans == 'undefined';
      
      if (hasTrial == "1" && noPlan) {
        if (mounted) {
          setState(() {
            _showTrialExpiredBanner = true;
          });
        }
      }
    }
  }

  PackagePrice? _getPriceForInterval(Package package, String interval) {
    try {
      final exactMatch = package.prices.where((price) {
        final priceInterval = price.interval.toLowerCase();
        return priceInterval == interval.toLowerCase() || 
               priceInterval == '${interval.toLowerCase()}ly';
      }).firstOrNull;
      
      if (exactMatch != null) {
        return exactMatch;
      }
      
      return package.prices.isNotEmpty ? package.prices.first : null;
    } catch (e) {
      return package.prices.isNotEmpty ? package.prices.first : null;
    }
  }

  String _formatPrice(String priceStr) {
    try {
      final price = double.tryParse(priceStr);
      if (price != null) {
        final formatted = price.toStringAsFixed(2);
        return formatted.replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      }
      return priceStr;
    } catch (e) {
      return priceStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<SubscriptionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.packages.isEmpty) {
            return const Scaffold(
              backgroundColor: Color(0xFFF8F9FA),
              body: LoadingWidget(),
            );
          }

          if (provider.error != null && provider.packages.isEmpty) {
            return Scaffold(
              backgroundColor: const Color(0xFFF8F9FA),
              body: custom_error_widget.AppErrorWidget(
                message: provider.error!,
                onRetry: () => provider.loadPackages(),
              ),
            );
          }

          // Get all packages and filter/sort them: Basic, Standard, Business, Enterprise
          final allPackages = provider.packages.where((p) {
            final name = p.name.toLowerCase();
            return !name.contains('free');
          }).toList();
          
          allPackages.sort((a, b) {
            final aName = a.name.toLowerCase();
            final bName = b.name.toLowerCase();
            
            // Order: Basic -> Standard -> Business -> Enterprise
            int getOrder(String name) {
              if (name.contains('basic')) return 0;
              if (name.contains('standard')) return 1;
              if (name.contains('business')) return 2;
              if (name.contains('enterprise')) return 3;
              return 4;
            }
            
            return getOrder(aName).compareTo(getOrder(bName));
          });

          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            body: Column(
              children: [
                CustomAppBar(
                  title: 'Choose Your Plan',
                  onBackPressed: () => Navigator.pop(context),
                  rightWidget: IconButton(
                    icon: const Icon(Icons.logout, color: Color(0xFF4D1277)),
                    onPressed: _handleLogout,
                    tooltip: 'Logout',
                  ),
                ),
                  
                Expanded(
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_showTrialExpiredBanner)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFCA5A5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Color(0xFFEF4444),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Your trial has expired. To restore your account, subscribe now.',
                                      style: TextStyle(
                                        color: const Color(0xFF991B1B),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          // Hero Section
                       /*   const Text(
                            'Unlock Full Potential',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),*/
                          Text(
                            'Upgrade your workspace to manage more chats and track deeper insights.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Billing Toggle
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildToggleSegment(
                                    'Monthly',
                                    _isMonthly,
                                    () => setState(() => _isMonthly = true),
                                  ),
                                ),
                                Expanded(
                                  child: _buildToggleSegment(
                                    'Yearly -20%',
                                    !_isMonthly,
                                    () => setState(() => _isMonthly = false),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Package Cards
                          ...allPackages.map((package) {
                            final interval = _isMonthly ? 'month' : 'year';
                            final price = _getPriceForInterval(package, interval);
                            final isBasic = package.name.toLowerCase().contains('basic');
                            final isPremium = package.name.toLowerCase().contains('premium') || 
                                            package.name.toLowerCase().contains('standard');
                            final isEnterprise = package.name.toLowerCase().contains('enterprise');
                            
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildPackageCard(
                                package,
                                price,
                                isBasic,
                                isPremium,
                                isEnterprise,
                              ),
                            );
                          }),
                          
                          const SizedBox(height: 24),
                          
                          // Compare Features Link
                          Center(
                            child: TextButton(
                              onPressed: () {
                                // TODO: Navigate to compare features screen
                              },
                              child: const Text(
                                'Compare all features',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF4D1277),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          );
        },
      ),
    );
  }

  Widget _buildToggleSegment(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4D1277) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPackageCard(
    Package package,
    PackagePrice? price,
    bool isBasic,
    bool isPremium,
    bool isEnterprise,
  ) {
    // All non-enterprise plans go to checkout
    final buttonText = isEnterprise ? 'Contact Sales' : 'Get Started';
    final buttonColor = isEnterprise ? Colors.grey[200]! : const Color(0xFF4D1277);
    final isEnterprisePlan = isEnterprise;

    return Stack(
      children: [
        Container(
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
              // Recommended Badge (only for Premium)
              if (isPremium) const SizedBox(height: 20),
              
              // Package Name
              Text(
                package.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),
              
              // Price
              if (isEnterprise)
                const Text(
                  'Custom Pricing',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${_formatPrice(price?.price ?? '0')}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '/mo',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              
              const SizedBox(height: 24),
              
              // Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (isEnterprisePlan) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enterprise plan – Please contact our sales team.'),
                        ),
                      );
                    } else {
                      _showPlanDetailsDialog(context, package);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: isEnterprisePlan ? const Color(0xFF1A1A1A) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    buttonText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isEnterprisePlan ? const Color(0xFF1A1A1A) : Colors.white,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Features
              ...package.features.map((feature) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 20,
                        color: Color(0xFF4D1277),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          feature,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF1A1A1A),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        // Recommended Badge
        if (isPremium)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4D1277),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'RECOMMENDED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
  void _showPlanDetailsDialog(BuildContext context, Package package) {
    showDialog(
      context: context,
      builder: (context) => _PlanDetailsDialog(
        package: package,
        isMonthlyInitial: _isMonthly,
      ),
    );
  }
}

class _PlanDetailsDialog extends StatefulWidget {
  final Package package;
  final bool isMonthlyInitial;

  const _PlanDetailsDialog({
    required this.package,
    required this.isMonthlyInitial,
  });

  @override
  State<_PlanDetailsDialog> createState() => _PlanDetailsDialogState();
}

class _PlanDetailsDialogState extends State<_PlanDetailsDialog> {
  late bool _isMonthly;
  int _agentCount = 1;
  late TextEditingController _agentController;

  @override
  void initState() {
    super.initState();
    _isMonthly = widget.isMonthlyInitial;
    _agentController = TextEditingController(text: _agentCount.toString());
  }

  @override
  void dispose() {
    _agentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final interval = _isMonthly ? 'month' : 'year';
    final priceObj = widget.package.prices.where(
      (p) => p.interval.toLowerCase().contains(interval),
    ).firstOrNull ?? widget.package.prices.first;

    final double basePrice = double.tryParse(priceObj.price) ?? 0;
    
    // Calculate potential savings (simplified for basic UI parity)
    final monthlyPriceObj = widget.package.prices.where(
      (p) => p.interval.toLowerCase().contains('month'),
    ).firstOrNull ?? priceObj;
    final double monthlyPrice = double.tryParse(monthlyPriceObj.price) ?? basePrice;
    
    // Total cost for one year
    final double potentialYearlyCost = monthlyPrice * 12 * _agentCount;
    final double actualYearlyCost = _isMonthly 
        ? (monthlyPrice * 12 * _agentCount) // Just for comparison
        : (basePrice * _agentCount); // Yearly price is usually for the whole year
        
    final double displayTotal = _isMonthly ? (basePrice * _agentCount) : (basePrice * _agentCount);
    // Actually, "Annual total" in the screenshot usually means the cost for the year.
    // Prorated charge due today is the same if it's a new subscription.
    
    final double savingPercent = _isMonthly ? 0 : ((potentialYearlyCost - actualYearlyCost) / potentialYearlyCost * 100);

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.package.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                   Text(
                    '\$${_formatPrice(priceObj.price)} / ${priceObj.interval.toLowerCase()}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'per agent',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'SELECT BILL',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<bool>(
                    value: _isMonthly,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Billed Monthly')),
                      DropdownMenuItem(value: false, child: Text('Billed Annually')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _isMonthly = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'SELECT AGENT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              onChanged: (val) {
                                final count = int.tryParse(val) ?? 0;
                                if (count > 0) {
                                  setState(() => _agentCount = count);
                                }
                              },
                              controller: _agentController,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Change\nPlan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF4D1277),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      widget.package.name,
                      '\$${(monthlyPrice * (_isMonthly ? 1 : 12)).toStringAsFixed(0)}',
                      actualPrice: '\$${basePrice.toStringAsFixed(0)} / ${_isMonthly ? 'mo' : 'yr'}',
                      showStrike: _isMonthly ? false : true,
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryRow(
                      'Agents: $_agentCount',
                      _isMonthly ? null : 'SAVING ${savingPercent.toStringAsFixed(2)}%',
                      isSaving: true,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    _buildTotalRow('${_isMonthly ? 'Monthly' : 'Annual'} total', '\$${(basePrice * _agentCount).toStringAsFixed(0)}'),
                    const SizedBox(height: 12),
                    _buildTotalRow('Prorated charge due today', '\$${(basePrice * _agentCount).toStringAsFixed(0)}'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 16, color: Colors.black),
                        children: [
                          const TextSpan(text: 'Billed now: '),
                          TextSpan(
                            text: '\$${(basePrice * _agentCount).toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final priceId = priceObj.priceId;
                          final planName = widget.package.name;
                          Navigator.pop(context);
                          CheckoutBottomSheet.show(
                            context,
                            planName: planName,
                            priceId: priceId,
                            planPrice: basePrice,
                            interval: _isMonthly ? 'month' : 'year',
                            agentCount: _agentCount,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4D1277),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Go To Checkout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your subscription will automatically renew. You can cancel at any time from your settings. Tax may apply based on your location.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPrice(String priceStr) {
    try {
      final price = double.tryParse(priceStr);
      if (price != null) {
        final formatted = price.toStringAsFixed(0);
        return formatted;
      }
      return priceStr;
    } catch (e) {
      return priceStr;
    }
  }

  Widget _buildSummaryRow(String label, String? originalPrice, {String? actualPrice, bool showStrike = false, bool isSaving = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
        Row(
          children: [
            if (originalPrice != null && showStrike)
              Text(
                originalPrice,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            if (actualPrice != null) ...[
              const SizedBox(width: 8),
              Text(actualPrice, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
            if (isSaving && originalPrice != null)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  originalPrice,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTotalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(width: 4),
            const Icon(Icons.info_outline, size: 14, color: Colors.grey),
          ],
        ),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
