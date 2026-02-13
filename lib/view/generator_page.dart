import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class GeneratorPage extends StatefulWidget {
  const GeneratorPage({super.key});

  @override
  State<GeneratorPage> createState() => _GeneratorPageState();
}

class _GeneratorPageState extends State<GeneratorPage> {
  final TextEditingController _controller = TextEditingController();

  // Custom Colors
  final Color primaryColor = const Color(0xFF6366F1);
  final Color secondaryColor = const Color(0xFFA855F7);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = _controller.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'QR GENERATOR',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
      ),
      body: Stack(
        children: [
          /// --- BACKGROUND GLOW EFFECT ---
          Positioned(
            top: -50,
            right: -50,
            child: _buildGlowCircle(primaryColor.withOpacity(0.4), 300),
          ),
          Positioned(
            bottom: 100,
            left: -100,
            child: _buildGlowCircle(secondaryColor.withOpacity(0.3), 400),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Column(
                children: [
                  /// --- INPUT FIELD BOX (FIXED ROUNDED) ---
                  _buildGlassCard(
                    padding: 4, // Padding kecil biar border luar kelihatan rapi
                    child: TextField(
                      controller: _controller,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: Colors.white),
                      maxLines: 1,
                      decoration: InputDecoration(
                        labelText: 'Enter text to generate QR',
                        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                        hintText: 'Type something...',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                        prefixIcon: Icon(Icons.bolt_rounded, color: primaryColor),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        
                        // --- FIX: BIAR GAK LANCIP ---
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  /// --- QR PREVIEW BOX ---
                  _buildGlassCard(
                    padding: 24,
                    borderColor: hasValue ? primaryColor : Colors.white10,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                      height: 260,
                      width: double.infinity,
                      child: hasValue
                          ? Center(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryColor.withOpacity(0.5),
                                      blurRadius: 20,
                                    )
                                  ],
                                ),
                                child: QrImageView(
                                  data: _controller.text.trim(),
                                  version: QrVersions.auto,
                                  size: 200,
                                  eyeStyle: QrEyeStyle(
                                    eyeShape: QrEyeShape.square,
                                    color: Colors.indigo[900],
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.qr_code_scanner_rounded,
                                    size: 80, color: Colors.white24),
                                const SizedBox(height: 16),
                                const Text(
                                  'Waiting for input...',
                                  style: TextStyle(color: Colors.white38),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: hasValue
          ? _CustomDoneButton(
              onTap: () {
                // Logic simpan atau navigasi
                Navigator.pop(context);
              },
              colors: [primaryColor, secondaryColor],
            )
          : null,
    );
  }

  Widget _buildGlowCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildGlassCard({
    required Widget child,
    double padding = 12,
    Color borderColor = Colors.white10,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _CustomDoneButton extends StatelessWidget {
  final VoidCallback onTap;
  final List<Color> colors;

  const _CustomDoneButton({required this.onTap, required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        width: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(colors: colors),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'GENERATE NOW',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}