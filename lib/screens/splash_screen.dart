import 'package:flutter/material.dart';
import 'dart:async';
import 'package:trip/screens/trip_list_screen.dart';
import 'package:trip/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Animation controller for 1.5 seconds
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Animate scale from 0 to enough to cover the screen
    _animation = Tween<double>(
      begin: 0.0,
      end: 2.5, // adjust based on screen size
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Start the animation after a short delay
    Timer(const Duration(seconds: 1), () {
      _controller.forward().whenComplete(() {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const TripListScreen()),
        );
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          Container(color: AppTheme.backgroundGreen),
          // Center logo
          Stack(children: [              
            ],
          ),
          // Expanding circular overlay
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Transform.scale(
                scale: _animation.value,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.darkGreen,
                  ),
                ),
              );
            },
          ),
          Center(
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.jpg',
                width: 150,
                height: 150,
                fit: BoxFit.cover, // ensures the image fills the circle
              ),
            ),
          ),
        ],
      ),
    );
  }
}
