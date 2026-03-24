import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/helper_functions.dart';
import '../../../../data/datasources/user_status_remote_datasource.dart';
import '../../../../presentation/providers/chat_subscription_provider.dart';

class GetUserStatusDialog extends StatefulWidget {
  const GetUserStatusDialog({super.key});

  @override
  State<GetUserStatusDialog> createState() => _GetUserStatusDialogState();
}

class _GetUserStatusDialogState extends State<GetUserStatusDialog> {
  bool _isLoading = false;
  bool? _currentStatus;

  @override
  void initState() {
    super.initState();
    _loadCurrentStatus();
  }

  Future<void> _loadCurrentStatus() async {
    final userData = await HelperFunctions.getUserData();
    if (userData != null) {
      // Check if user has onlineStatus field
      final onlineStatus = userData['onlineStatus'];
      setState(() {
        _currentStatus = onlineStatus == true || onlineStatus == 'true';
      });
    }
  }

  Future<void> _updateStatus(bool status) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final client = GraphQLProvider.of(context).value;
      final dataSource = UserStatusRemoteDataSourceImpl(
        clientFactory: () => client,
      );

      final result = await dataSource.getUserOnline(status: status);

      if (mounted) {
        if (result['success'] == 1) {
          setState(() {
            _currentStatus = status;
          });

          // Update subscription provider
          final subscriptionProvider = context.read<ChatSubscriptionProvider>();
          // Provider now handles staying connected even if status is false (Away)
          await subscriptionProvider.setAvailable(status);

          Navigator.pop(context);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                status ? 'You are now available' : 'You are now away',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['error']?.toString() ?? 'Failed to update status',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 60,
            height: 4,
            color: const Color(0xffD9D9D9),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              "Status",
              style: TextStyle(
                color: Color(0xff272525),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildStatusTile('Available', Colors.green, true),
          const Divider(
            color: Color(0xffEFF2F6),
            thickness: 0.5,
          ),
          _buildStatusTile('Away', Colors.orange, false),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusTile(String title, Color color, bool status) {
    final isSelected = _currentStatus == status;
    
    return ListTile(
      leading: Icon(Icons.circle, color: color, size: 16),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xff777777),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check,
              color: Color(0xFF4D1277),
              size: 20,
            )
          : null,
      onTap: _isLoading ? null : () => _updateStatus(status),
    );
  }
}
