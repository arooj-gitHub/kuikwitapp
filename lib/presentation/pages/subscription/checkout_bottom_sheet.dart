// lib/presentation/pages/subscription/checkout_bottom_sheet.dart
//
// Mirrors the React Pricing flow:
//   Step 2: "Go to checkout" → calls createSubscriptionIntent(customerId)
//   Step 3: Fills card → stripe.confirmSetup → completeSubscriptionSetup(...)
//
// GraphQL mutations used (from React frontend):
//   createSubscriptionIntent($customerId)
//   completeSubscriptionSetup($customerId, $setupIntentId, $priceId, $noOfAgents, $planName)

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/helper_functions.dart';
import '../dashboard/dashboard_screen.dart';

// ─── GraphQL Mutations ────────────────────────────────────────────────────────

const String _createSubscriptionIntentMutation = r'''
  mutation CreateSubscriptionIntent($customerId: String!) {
    createSubscriptionIntent(customerId: $customerId) {
      success
      error
      result
    }
  }
''';

const String _completeSubscriptionSetupMutation = r'''
  mutation completeSubscriptionSetup(
    $customerId: String!
    $setupIntentId: String!
    $priceId: String!
    $noOfAgents: Int!
    $planName: String!
  ) {
    completeSubscriptionSetup(
      customerId: $customerId
      setupIntentId: $setupIntentId
      priceId: $priceId
      noOfAgents: $noOfAgents
      planName: $planName
    ) {
      success
      error
      result
    }
  }
''';

// ─── Public Entry Point ───────────────────────────────────────────────────────

class CheckoutBottomSheet extends StatefulWidget {
  final String planName;
  final String priceId;
  final double planPrice;
  final String interval; // 'month' or 'year'
  final int agentCount;

  const CheckoutBottomSheet({
    super.key,
    required this.planName,
    required this.priceId,
    required this.planPrice,
    required this.interval,
    required this.agentCount,
  });

  static Future<void> show(
    BuildContext context, {
    required String planName,
    required String priceId,
    required double planPrice,
    required String interval,
    required int agentCount,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CheckoutBottomSheet(
        planName: planName,
        priceId: priceId,
        planPrice: planPrice,
        interval: interval,
        agentCount: agentCount,
      ),
    );
  }

  @override
  State<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends State<CheckoutBottomSheet> {
  bool _isLoading = false;
  String? _clientSecret;
  String? _setupIntentId;
  CardFieldInputDetails? _cardDetails;
  String _email = '';

  @override
  void initState() {
    super.initState();
    Stripe.publishableKey = AppConstants.stripePubKey;
    _createIntent();
  }

  // ─── Step 2: Create Setup Intent ─────────────────────────────────────────
  Future<void> _createIntent() async {
    setState(() => _isLoading = true);
    try {
      final userData = await HelperFunctions.getUserData();
      final customerId = userData?['stripe_id']?.toString() ?? '';
      if (customerId.isEmpty) {
        _showError('No Stripe customer ID found. Please contact support.');
        return;
      }
      _email = userData?['email']?.toString() ?? '';

      final client = GraphQLProvider.of(context).value;
      final result = await client.mutate(
        MutationOptions(
          document: gql(_createSubscriptionIntentMutation),
          variables: {'customerId': customerId},
        ),
      );

      final res = result.data?['createSubscriptionIntent'];
      if (res == null || result.hasException) {
        throw Exception(result.exception?.toString() ?? 'No response');
      }

      if (res['success'] == 1) {
        final parsed = jsonDecode(res['result'] as String) as Map<String, dynamic>;
        setState(() {
          _clientSecret = parsed['clientSecret'] as String?;
          _setupIntentId = parsed['id'] as String?;
        });
      } else {
        throw Exception(res['error'] ?? 'Failed to create setup intent');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Step 3: Confirm Setup + Complete Subscription ───────────────────────
  Future<void> _handleSubscribeNow() async {
    if (_clientSecret == null) {
      _showError('Payment not ready. Please wait.');
      return;
    }
    if (_cardDetails == null || !(_cardDetails!.complete)) {
      _showError('Please fill in your complete card details.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Confirm the setup intent with Stripe
      final setupIntent = await Stripe.instance.confirmSetupIntent(
        paymentIntentClientSecret: _clientSecret!,
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(email: _email),
          ),
        ),
      );

      if (setupIntent.status == PaymentIntentsStatus.Succeeded) {
        // Call backend to finalise subscription
        final userData = await HelperFunctions.getUserData();
        final customerId = userData?['stripe_id']?.toString() ?? '';

        final client = GraphQLProvider.of(context).value;
        final result = await client.mutate(
          MutationOptions(
            document: gql(_completeSubscriptionSetupMutation),
            variables: {
              'customerId': customerId,
              'setupIntentId': setupIntent.id,
              'priceId': widget.priceId,
              'noOfAgents': widget.agentCount,
              'planName': widget.planName,
            },
          ),
        );

        final res = result.data?['completeSubscriptionSetup'];
        if (res?['success'] == 1) {
          Fluttertoast.showToast(
            msg: '🎉 Subscribed to ${widget.planName} successfully!',
            backgroundColor: const Color(0xFF01C25F),
            textColor: Colors.white,
          );
          if (mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DashboardScreen()),
            );
          }
        } else {
          throw Exception(res?['error'] ?? 'Subscription finalisation failed');
        }
      } else {
        throw Exception('Card setup did not complete. Status: ${setupIntent.status}');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      toastLength: Toast.LENGTH_LONG,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double total = widget.planPrice * widget.agentCount;
    final String perLabel = widget.interval == 'month' ? '/mo' : '/yr';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Stack(
            children: [
              Column(
                children: [
                  // ── Handle Bar ──────────────────────────────────────────
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 4),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // ── Header ──────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Checkout',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4D1277),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'STEP 2 OF 2',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Secure badge ────────────────────────────────
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F0FF),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE0D0FF)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.lock_outline, color: Color(0xFF4D1277), size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Secure, fast checkout with Link',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4D1277),
                                  ),
                                ),
                                Spacer(),
                                Icon(Icons.security, color: Color(0xFF4D1277), size: 18),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // ── Email ────────────────────────────────────────
                          _sectionLabel('EMAIL ADDRESS'),
                          const SizedBox(height: 6),
                          TextFormField(
                            initialValue: _email,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (val) => _email = val,
                            decoration: _inputDecoration('curator@editorial.com'),
                          ),
                          const SizedBox(height: 16),

                          // ── Stripe Card Field ────────────────────────────
                          _sectionLabel('CARD INFORMATION'),
                          const SizedBox(height: 6),
                          if (_clientSecret == null && _isLoading)
                            Container(
                              height: 60,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[200]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF4D1277)),
                              ),
                            )
                          else
                            CardField(
                              onCardChanged: (details) {
                                setState(() => _cardDetails = details);
                              },
                              style: const TextStyle(fontSize: 15),
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                  borderSide: BorderSide(color: Color(0xFF4D1277), width: 1.5),
                                ),
                              ),
                            ),
                          const SizedBox(height: 24),

                          // ── Plan Summary ─────────────────────────────────
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F5FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE8DCFF)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${widget.planName} Plan',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                    Text(
                                      '\$${widget.planPrice.toStringAsFixed(0)}$perLabel',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${widget.agentCount} Agent${widget.agentCount > 1 ? 's' : ''} included',
                                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(height: 1),
                                ),
                                _summaryRow('${widget.interval == 'month' ? 'Monthly' : 'Annual'} total', '\$${total.toStringAsFixed(0)}'),
                                const SizedBox(height: 8),
                                _summaryRow('Prorated charge due today', '\$${total.toStringAsFixed(0)}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ── Sticky Subscribe Button ─────────────────────────────────
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    20, 16, 20, MediaQuery.of(context).padding.bottom + 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSubscribeNow,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4D1277),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        disabledBackgroundColor: const Color(0xFF4D1277).withOpacity(0.6),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Subscribe Now',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4D1277), width: 1.5),
        ),
      );

  Widget _summaryRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
              const SizedBox(width: 4),
              Icon(Icons.info_outline, size: 13, color: Colors.grey[400]),
            ],
          ),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      );
}
