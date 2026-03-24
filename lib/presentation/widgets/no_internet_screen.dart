import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connectivity_provider.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the primary color from theme or default to a "modern" deep blue
    final primaryColor = Theme.of(context).primaryColor ?? Colors.indigo;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              primaryColor.withOpacity(0.05),
              primaryColor.withOpacity(0.1),
            ],
          ),
        ),
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Header with some visual interest
            Hero(
              tag: 'offlineIcon',
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 64,
                    color: Colors.redAccent,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            // Text Content
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'No Internet Connection',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Check your connection and try again. The app will automatically refresh once you are back online.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
            ),
            const Spacer(flex: 1),
            // Retry Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: ElevatedButton(
                onPressed: () {
                  context.read<ConnectivityProvider>().checkConnectivity();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  shadowColor: primaryColor.withOpacity(0.3),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}
