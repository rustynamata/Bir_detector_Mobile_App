import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // First background image (e.g. rice field)
          Positioned.fill(
            child: Image.asset('lib/assets/bg1.jpg', fit: BoxFit.cover),
          ),
          // Second background image (e.g. farmer)
          Positioned.fill(
            child: Image.asset(
              'lib/assets/bg2.png',
              fit: BoxFit.cover,
              color: Colors.white.withAlpha(
                (0.6 * 255).toInt(),
              ), // Replaced deprecated withOpacity
              colorBlendMode: BlendMode.modulate,
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 30),
                // Text at the top
                const Text(
                  'AGRICULTURE INNOVATION\nRedefining Agriculture\nShaping Tomorrow',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                // Logo in the center
                Center(child: Image.asset('lib/assets/ambot.png', height: 200)),
                const Spacer(),
                // Get Started Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/mainpage',
                      ); // Navigates to main page
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'GET STARTED',
                      style: TextStyle(fontSize: 18),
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
}
