import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kuikwit/core/utils/helper_functions.dart';
import 'package:kuikwit/presentation/pages/auth/sign_in_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final ValueNotifier<double> _pageNotifier = ValueNotifier<double>(0.0);

  final List<OnboardingData> _pages = [
    OnboardingData(
      titleSegments: [
        TextSegment("Simplify\n", isBold: true),
        TextSegment("Your Client\n"),
        TextSegment("Interactions\n", isBold: true),
        TextSegment("With Kuikwit"),
      ],
      description: "",
      imagePath: "assets/images/girl.png", // Or Kuikwit logo substitute
    ),
    OnboardingData(
      titleSegments: [
        TextSegment("Professional\n", isBold: true),
        TextSegment("Unified Inbox\n"),
        TextSegment("For Your Team", isBold: true),
      ],
      description: "Get instant message summaries, unlock key chat insights, and reply smarter in minutes.",
      imagePath: "assets/images/graph-image.png",
    ),
    OnboardingData(
      titleSegments: [
        TextSegment("Stay "),
        TextSegment("Motivated ", isBold: true),
        TextSegment("And \nAchieve "),
        TextSegment("Goals", isBold: true),
      ],
      description: "Experience the power of our enterprise intelligence to consistently reach your goals.",
      imagePath: "assets/images/gpt-image.png",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.hasClients) {
        _pageNotifier.value = _pageController.page ?? 0.0;
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageNotifier.dispose();
    super.dispose();
  }

  void _nextPage() async {
    int currentPage = _pageNotifier.value.round();
    if (currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      await HelperFunctions.setHasSeenOnboarding();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SignInScreen()),
        );
      }
    }
  }

  void _previousPage() {
    if (_pageController.hasClients && _pageNotifier.value > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _skip() async {
    await HelperFunctions.setHasSeenOnboarding();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignInScreen()),
      );
    }
  }

  Widget _buildRichText(List<TextSegment> segments, {required bool isLarge}) {
    return RichText(
      textAlign: isLarge ? TextAlign.left : TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          fontSize: isLarge ? 36 : 28,
          color: const Color(0xFF1E1E1E),
          height: 1.05,
          fontFamily: 'Roboto',
        ),
        children: segments.map((seg) => TextSpan(
          text: seg.text,
          style: TextStyle(
            fontWeight: seg.isBold ? FontWeight.w900 : FontWeight.w400,
            letterSpacing: seg.isBold ? -0.5 : 0,
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildCircularButton(double pageOffset) {
    return GestureDetector(
      onTap: _nextPage,
      child: SizedBox(
        width: 76,
        height: 76,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 76,
              height: 76,
              child: CircularProgressIndicator(
                value: (pageOffset + 1) / _pages.length,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8A2BE2)),
                backgroundColor: const Color(0xFFE8D5FA),
                strokeWidth: 2,
              ),
            ),
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: Color(0xFF8A2BE2),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x668A2BE2),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  )
                ],
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFFCF4FF),
              Color(0xFFF3E5FF),
            ],
          ),
        ),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                bool isFirst = index == 0;
                final data = _pages[index];

                if (isFirst) {
                  return Stack(
                    children: [
                      // Massive abstract background icon (similar to the 'm' in mockup)
                      Positioned(
                        bottom: -40,
                        right: -80,
                        child: Transform.rotate(
                          angle: -0.2,
                          child: const Icon(
                            Icons.forum_rounded, // Chat bubble abstract blob
                            size: 450,
                            color: Color(0xFFE8D5FA),
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.12),
                              _buildRichText(data.titleSegments, isLarge: true),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  return SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                          Expanded(
                            flex: 6, // Increased to make image bigger
                            child: FloatingImage(imagePath: data.imagePath),
                          ),

                          Expanded(
                            flex: 4, // Decreased to balance
                            child: Column(
                              children: [
                                _buildRichText(data.titleSegments, isLarge: false),
                                const SizedBox(height: 12),
                                Text(
                                  data.description,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF6B6B6B),
                                    height: 1.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),

            // Animated Floating Action Button
            ValueListenableBuilder<double>(
              valueListenable: _pageNotifier,
              builder: (context, page, _) {
                double progress = page.clamp(0.0, 1.0);
                double curve = Curves.easeInOutCubic.transform(progress);

                double screenWidth = MediaQuery.of(context).size.width;
                double screenHeight = MediaQuery.of(context).size.height;
                double bottomSafeArea = MediaQuery.of(context).padding.bottom;

                // Button positions
                double startLeft = 32;
                double endLeft = screenWidth - 32 - 76;

                // Start under the text block on page 1, end at bottom corner
                double startTop = (screenHeight * 0.12) + 260; // Safely below Title
                double endTop = screenHeight - 48 - 76 - bottomSafeArea;

                double curLeft = lerpDouble(startLeft, endLeft, curve)!;
                double curTop = lerpDouble(startTop, endTop, curve)!;

                return Positioned(
                  left: curLeft,
                  top: curTop,
                  child: _buildCircularButton(page),
                );
              },
            ),

            // Back Button (Top Left)
            ValueListenableBuilder<double>(
              valueListenable: _pageNotifier,
              builder: (context, page, _) {
                // Show after the first page (as user swipes)
                double opacity = page.clamp(0.0, 1.0);
                
                return Positioned(
                  left: 20,
                  top: 16 + MediaQuery.of(context).padding.top,
                  child: IgnorePointer(
                    ignoring: opacity < 0.1,
                    child: Opacity(
                      opacity: opacity,
                      child: GestureDetector(
                        onTap: _previousPage,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(200),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE8D5FA)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 20,
                            color: Color(0xFF8A2BE2),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Skip Button (fades out on the last page)
            ValueListenableBuilder<double>(
              valueListenable: _pageNotifier,
              builder: (context, page, _) {
                double opacity = (1.0 - (page - 1).clamp(0.0, 1.0));
                double bottomSafeArea = MediaQuery.of(context).padding.bottom;
                
                return Positioned(
                  left: 32,
                  bottom: 48 + 26 + bottomSafeArea, // Align vertically with bottom FAB center
                  child: IgnorePointer(
                    ignoring: opacity == 0,
                    child: Opacity(
                      opacity: opacity,
                      child: GestureDetector(
                        onTap: _skip,
                        child: const Text(
                          "Skip",
                          style: TextStyle(
                            color: Color(0xFF6B6B6B),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class TextSegment {
  final String text;
  final bool isBold;

  TextSegment(this.text, {this.isBold = false});
}

class OnboardingData {
  final List<TextSegment> titleSegments;
  final String description;
  final String imagePath;

  OnboardingData({
    required this.titleSegments,
    required this.description,
    required this.imagePath,
  });
}

class FloatingImage extends StatefulWidget {
  final String imagePath;

  const FloatingImage({required this.imagePath, super.key});

  @override
  State<FloatingImage> createState() => _FloatingImageState();
}

class _FloatingImageState extends State<FloatingImage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 12 * Curves.easeInOut.transform(_controller.value)),
          child: child,
        );
      },
      child: ShaderMask(
        shaderCallback: (rect) {
          return const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Colors.black, Colors.transparent],
            stops: [0.0, 0.75, 1.0],
          ).createShader(rect);
        },
        blendMode: BlendMode.dstIn,
        child: Image.asset(
          widget.imagePath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.image, color: Color(0xFFE8D5FA)),
            );
          },
        ),
      ),
    );
  }
}
