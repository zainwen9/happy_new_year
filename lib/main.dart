import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(NewYearTransitionApp());

class NewYearTransitionApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NewYearTransitionScreen(),
    );
  }
}

class NewYearTransitionScreen extends StatefulWidget {
  @override
  _NewYearTransitionScreenState createState() =>
      _NewYearTransitionScreenState();
}

class _NewYearTransitionScreenState extends State<NewYearTransitionScreen>
    with TickerProviderStateMixin {
  late AnimationController _balloonController5;
  late AnimationController _balloonController6;
  late AnimationController _spinController;
  late AnimationController _celebrationController;
  late AnimationController _glowController;
  late AnimationController _colorTransitionController;
  late ConfettiController _confettiController;

  bool isFiveGone = false;
  bool isSixInPlace = false;
  bool isAnimationStarted = false;
  bool showUnifiedColors = false;

  List<Firework> fireworks = [];
  List<Rocket> rockets = [];

  // Individual colors for digits before unification
  final Color color2 = Color(0xFFFF6B35); // Vibrant Orange
  final Color color0_1 = Color(0xFFFFC947); // Golden Yellow
  final Color color0_2 = Color(0xFFFF1744); // Bright Red
  final Color color5 = Color(0xFF7C4DFF); // Purple
  final Color color6 = Color(0xFF00E676); // Bright Green

  // Unified gradient colors after 6 lands
  final List<Color> unifiedColors = [
    Color(0xFFFF6B35), // Orange
    Color(0xFFFFC947), // Yellow
    Color(0xFFFF1744), // Red
    Color(0xFF7C4DFF), // Purple
  ];

  @override
  void initState() {
    super.initState();

    _balloonController5 = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),
    );

    _balloonController6 = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 3500),
    );

    _spinController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    _celebrationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2200),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _colorTransitionController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    );

    _confettiController = ConfettiController(duration: Duration(seconds: 8));

    _balloonController5.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          isFiveGone = true;
        });
        Future.delayed(Duration(milliseconds: 200), () {
          _balloonController6.forward();
        });
      }
    });

    _balloonController6.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          isSixInPlace = true;
        });
        // Start spin animation
        _spinController.forward();
      }
    });

    _spinController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Start color transition
        _colorTransitionController.forward();
      }
    });

    _colorTransitionController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          showUnifiedColors = true;
        });
        // After color transition, start celebration
        _celebrationController.forward();
        _confettiController.play();
        _startFireworks();
      }
    });
  }

  void _startFireworks() {
    // Launch 8 rockets in first wave - more spectacular
    for (int i = 0; i < 8; i++) {
      Future.delayed(Duration(milliseconds: i * 120), () {
        if (mounted) _launchRocket();
      });
    }

    // Launch second wave after explosions
    Future.delayed(Duration(milliseconds: 2200), () {
      for (int i = 0; i < 6; i++) {
        Future.delayed(Duration(milliseconds: i * 180), () {
          if (mounted) _launchRocket();
        });
      }
    });

    // Third wave for grand finale
    Future.delayed(Duration(milliseconds: 4000), () {
      for (int i = 0; i < 4; i++) {
        Future.delayed(Duration(milliseconds: i * 150), () {
          if (mounted) _launchRocket();
        });
      }
    });
  }

  void _launchRocket() {
    // Vary the explosion heights and horizontal positions more
    final xPosition = (Random().nextDouble() * 2 - 1) * 220; // Wider spread
    final yPosition = -180 - Random().nextDouble() * 150; // Various heights in sky

    final targetPosition = Offset(xPosition, yPosition);

    final color = [
      Colors.red.shade400,
      Colors.blue.shade400,
      Colors.amber.shade400,
      Colors.green.shade400,
      Colors.purple.shade400,
      Colors.pink.shade400,
      Colors.orange.shade400,
      Colors.cyan.shade400,
      Colors.lime.shade400,
      Colors.teal.shade400,
    ][Random().nextInt(10)];

    setState(() {
      rockets.add(Rocket(
        targetPosition: targetPosition,
        color: color,
      ));
    });

    // Rocket reaches top and explodes (synced with confetti falling)
    Future.delayed(Duration(milliseconds: 1400), () {
      if (mounted && rockets.isNotEmpty) {
        setState(() {
          rockets.removeAt(0);
          _addFirework(targetPosition, color);
        });
      }
    });
  }

  void _addFirework(Offset position, Color color) {
    setState(() {
      fireworks.add(Firework(
        position: position,
        color: color,
      ));
    });
    Future.delayed(Duration(milliseconds: 2000), () {
      if (mounted && fireworks.isNotEmpty) {
        setState(() {
          fireworks.removeAt(0);
        });
      }
    });
  }

  void startAnimation() {
    setState(() {
      isAnimationStarted = true;
    });
    _balloonController5.forward();
  }

  @override
  void dispose() {
    _balloonController5.dispose();
    _balloonController6.dispose();
    _spinController.dispose();
    _celebrationController.dispose();
    _glowController.dispose();
    _colorTransitionController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0f0c29),
              Color(0xFF302b63),
              Color(0xFF24243e),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Subtle starry background
            CustomPaint(
              painter: StarryBackgroundPainter(
                animationValue: _glowController.value,
              ),
              size: Size.infinite,
            ),
            // Fireworks and Rockets
            ...rockets.map((rocket) => AnimatedRocket(rocket: rocket)),
            ...fireworks.map((fw) => AnimatedFirework(firework: fw)),
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Happy New Year message
                  if (showUnifiedColors)
                    AnimatedBuilder(
                      animation: _celebrationController,
                      builder: (context, child) {
                        final curve = Curves.easeOutBack;
                        final value = curve.transform(_celebrationController.value);
                        return Transform.scale(
                          scale: value,
                          child: Opacity(
                            opacity: _celebrationController.value,
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Transform.rotate(
                                      angle: sin(_celebrationController.value * pi * 2) * 0.3,
                                      child: Text("🎉", style: TextStyle(fontSize: 38)),
                                    ),
                                    SizedBox(width: 10),
                                    Transform.scale(
                                      scale: 1 + sin(_celebrationController.value * pi * 2) * 0.2,
                                      child: Text("✨", style: TextStyle(fontSize: 38)),
                                    ),
                                    SizedBox(width: 10),
                                    Transform.rotate(
                                      angle: -sin(_celebrationController.value * pi * 2) * 0.3,
                                      child: Text("🎊", style: TextStyle(fontSize: 38)),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      Colors.amber,
                                      Colors.orange,
                                      Colors.pink,
                                      Colors.purple,
                                      Colors.blue,
                                    ],
                                    stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                                  ).createShader(bounds),
                                  child: Text(
                                    "Happy New Year!",
                                    style: GoogleFonts.lobster(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 8),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [Colors.amber, Colors.orange],
                                  ).createShader(bounds),
                                  child: Text(
                                    "✨ 2026 ✨",
                                    style: GoogleFonts.dancingScript(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  SizedBox(height: 30),
                  // Year with balloon transition
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Static "202" and space for last digit
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildColoredDigit("2", 0),
                          SizedBox(width: 5),
                          _buildColoredDigit("0", 1),
                          SizedBox(width: 5),
                          _buildColoredDigit("2", 2),
                          SizedBox(width: 5),
                          // Space for transitioning digit - same width as other digits
                          SizedBox(
                            width: 85,
                            height: 160,
                          ),
                        ],
                      ),
                      // Balloon with "5" going up
                      if (!isFiveGone)
                        Positioned(
                          right: 0,
                          child: AnimatedBuilder(
                            animation: _balloonController5,
                            builder: (context, child) {
                              final curve = Curves.easeInCubic;
                              final value = curve.transform(_balloonController5.value);
                              return Transform.translate(
                                offset: Offset(0, -value * 450),
                                child: Transform.rotate(
                                  angle: sin(value * pi * 2) * 0.08,
                                  child: Opacity(
                                    opacity: 1.0 - (value * 0.4),
                                    child: _buildBalloon(
                                      "5",
                                      color5,
                                      value,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      // Balloon with "6" coming from bottom
                      if (isFiveGone && !isSixInPlace)
                        Positioned(
                          right: 0,
                          child: AnimatedBuilder(
                            animation: _balloonController6,
                            builder: (context, child) {
                              final curve = Curves.easeOutBack;
                              final value = curve.transform(_balloonController6.value);
                              return Transform.translate(
                                offset: Offset(0, 500 - (value * 500)),
                                child: Transform.rotate(
                                  angle: sin(value * pi * 3) * 0.1,
                                  child: _buildBalloon(
                                    "6",
                                    color6,
                                    1.0,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      // Static "6" after landing with spin and color transition
                      if (isSixInPlace)
                        Positioned(
                          right: 0,
                          child: AnimatedBuilder(
                            animation: Listenable.merge([
                              _spinController,
                              _colorTransitionController,
                              _celebrationController
                            ]),
                            builder: (context, child) {
                              double rotation = 0;
                              double scale = 1.0;

                              if (_spinController.value < 1.0) {
                                // Spin animation
                                final spinCurve = Curves.easeInOutBack;
                                final spinValue = spinCurve.transform(_spinController.value);
                                rotation = spinValue * pi * 2; // Full 360 spin
                                scale = 1.0 + sin(spinValue * pi) * 0.15;
                              } else if (_celebrationController.value > 0) {
                                // Celebration pulse
                                final pulse = sin(_celebrationController.value * pi * 4) * 0.05;
                                scale = 1.0 + pulse;
                              }

                              return Transform.rotate(
                                angle: rotation,
                                child: Transform.scale(
                                  scale: scale,
                                  child: _buildColoredDigit("6", 3),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 180,
                shouldLoop: false,
                maxBlastForce: 20,
                minBlastForce: 10,
                colors: [
                  Colors.red.shade300,
                  Colors.blue.shade300,
                  Colors.amber.shade300,
                  Colors.green.shade300,
                  Colors.purple.shade300,
                  Colors.pink.shade300,
                ],
                emissionFrequency: 0.02,
                gravity: 0.15,
              ),
            ),
            // Play button / Author credit
            if (!isAnimationStarted)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: 0.7 + _glowController.value * 0.3,
                            child: Text(
                              "Tap to begin",
                              style: GoogleFonts.lato(
                                fontSize: 18,
                                color: Colors.white70,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 20),
                      GestureDetector(
                        onTap: startAnimation,
                        child: AnimatedBuilder(
                          animation: _glowController,
                          builder: (context, child) {
                            return Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF667eea),
                                    Color(0xFF764ba2),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFF667eea)
                                        .withOpacity(0.4 + _glowController.value * 0.3),
                                    blurRadius: 20 + _glowController.value * 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              padding: EdgeInsets.all(20),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                size: 45,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (isAnimationStarted && showUnifiedColors)
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedBuilder(
                  animation: _celebrationController,
                  builder: (context, child) {
                    final curve = Curves.easeOut;
                    final value = curve.transform(_celebrationController.value);
                    return Transform.translate(
                      offset: Offset(0, (1 - value) * 50),
                      child: Opacity(
                        opacity: value,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 40),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF667eea),
                                      Color(0xFF764ba2),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF667eea).withOpacity(0.4),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.all(4),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: AssetImage('assets/za.jpg'),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),
                              Text(
                                "@zain_dev_",
                                style: GoogleFonts.lato(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                "Made with Flutter",
                                style: GoogleFonts.lato(
                                  fontSize: 13,
                                  color: Colors.white60,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalloon(String digit, Color balloonColor, double sway) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Balloon
        Stack(
          alignment: Alignment.center,
          children: [
            // Main balloon
            Container(
              width: 85,
              height: 100,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    balloonColor.withOpacity(0.8),
                    balloonColor,
                    balloonColor.withOpacity(0.7),
                  ],
                  stops: [0.0, 0.5, 1.0],
                  center: Alignment(-0.3, -0.4),
                ),
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: balloonColor.withOpacity(0.4),
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
            ),
            // Highlight
            Positioned(
              top: 15,
              left: 20,
              child: Container(
                width: 22,
                height: 28,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.8),
                      Colors.white.withOpacity(0.0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            // Balloon tie
            Positioned(
              bottom: -8,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: balloonColor.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
        // String with curve
        CustomPaint(
          painter: BalloonStringPainter(sway: sway),
          size: Size(2, 120),
        ),
        SizedBox(height: 5),
        // Digit in balloon color
        _buildBalloonDigit(digit, balloonColor),
      ],
    );
  }

  Widget _buildBalloonDigit(String digit, Color color) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: [
          color,
          color.withOpacity(0.8),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: Text(
        digit,
        style: GoogleFonts.roboto(
          fontSize: 130,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1.0,
          shadows: [
            Shadow(
              blurRadius: 25,
              color: Colors.black.withOpacity(0.3),
              offset: Offset(0, 8),
            ),
            Shadow(
              blurRadius: 40,
              color: color.withOpacity(0.5),
              offset: Offset(0, 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColoredDigit(String digit, int index) {
    // Get individual color or unified gradient color
    Color getDigitColor() {
      if (showUnifiedColors) {
        return Colors.white; // Will be overridden by gradient
      } else {
        switch (index) {
          case 0:
            return color2;
          case 1:
            return color0_1;
          case 2:
            return color0_2;
          case 3:
            return color6;
          default:
            return Colors.white;
        }
      }
    }

    return AnimatedBuilder(
      animation: _colorTransitionController,
      builder: (context, child) {
        if (showUnifiedColors) {
          // Show unified gradient
          return ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: unifiedColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Text(
              digit,
              style: GoogleFonts.roboto(
                fontSize: 130,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.0,
                shadows: [
                  Shadow(
                    blurRadius: 25,
                    color: Colors.black.withOpacity(0.3),
                    offset: Offset(0, 8),
                  ),
                  Shadow(
                    blurRadius: 40,
                    color: unifiedColors[0].withOpacity(0.4),
                    offset: Offset(0, 0),
                  ),
                ],
              ),
            ),
          );
        } else {
          // Show individual colors with transition
          final digitColor = getDigitColor();
          final transitionValue = _colorTransitionController.value;

          // Interpolate between individual color and unified gradient
          return ShaderMask(
            shaderCallback: (bounds) {
              if (transitionValue > 0) {
                // Transitioning to unified colors
                return LinearGradient(
                  colors: [
                    Color.lerp(digitColor, unifiedColors[0], transitionValue)!,
                    Color.lerp(digitColor, unifiedColors[1], transitionValue)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds);
              } else {
                // Individual color
                return LinearGradient(
                  colors: [
                    digitColor,
                    digitColor.withOpacity(0.8),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds);
              }
            },
            child: Text(
              digit,
              style: GoogleFonts.roboto(
                fontSize: 130,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.0,
                shadows: [
                  Shadow(
                    blurRadius: 25,
                    color: Colors.black.withOpacity(0.3),
                    offset: Offset(0, 8),
                  ),
                  Shadow(
                    blurRadius: 40,
                    color: digitColor.withOpacity(0.4),
                    offset: Offset(0, 0),
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}

class BalloonStringPainter extends CustomPainter {
  final double sway;

  BalloonStringPainter({required this.sway});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(size.width / 2, 0);

    for (double i = 0; i <= size.height; i += 5) {
      final x = size.width / 2 + sin(i * 0.1 + sway * pi) * 8;
      path.lineTo(x, i);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(BalloonStringPainter oldDelegate) => sway != oldDelegate.sway;
}

class StarryBackgroundPainter extends CustomPainter {
  final double animationValue;

  StarryBackgroundPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final random = Random(42);

    for (int i = 0; i < 120; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;

      final twinkle = (sin((animationValue * pi * 2) + (i * 0.15)) + 1) / 2;
      paint.color = Colors.white.withOpacity(0.3 + twinkle * 0.5);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(StarryBackgroundPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}

class Firework {
  final Offset position;
  final Color color;

  Firework({required this.position, required this.color});
}

class Rocket {
  final Offset targetPosition;
  final Color color;

  Rocket({required this.targetPosition, required this.color});
}

class AnimatedRocket extends StatefulWidget {
  final Rocket rocket;

  const AnimatedRocket({Key? key, required this.rocket}) : super(key: key);

  @override
  _AnimatedRocketState createState() => _AnimatedRocketState();
}

class _AnimatedRocketState extends State<AnimatedRocket>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1400),
    )..forward();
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
        return CustomPaint(
          painter: RocketPainter(
            targetPosition: widget.rocket.targetPosition,
            color: widget.rocket.color,
            animationValue: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class RocketPainter extends CustomPainter {
  final Offset targetPosition;
  final Color color;
  final double animationValue;

  RocketPainter({
    required this.targetPosition,
    required this.color,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Calculate rocket position
    final startX = size.width / 2 + targetPosition.dx;
    final startY = size.height + 50; // Start below screen
    final endY = size.height / 2 + targetPosition.dy;

    // Use easing for rocket movement
    final curve = Curves.easeInQuad;
    final curvedValue = curve.transform(animationValue);
    final currentY = startY - ((startY - endY) * curvedValue);

    // Draw thick rocket trail
    if (animationValue < 0.95) {
      final trailPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < 16; i++) {
        final trailY = currentY + (i * 12);
        if (trailY > size.height) break; // Don't draw off screen

        final trailProgress = 1 - (i / 16.0);
        final trailOpacity = trailProgress * (1 - animationValue * 0.5) * 0.8;

        // Colored trail - thicker
        trailPaint.color = color.withOpacity(trailOpacity);
        canvas.drawCircle(
          Offset(startX, trailY),
          5 * trailProgress,
          trailPaint..style = PaintingStyle.fill,
        );

        // Outer glow
        trailPaint.color = color.withOpacity(trailOpacity * 0.4);
        canvas.drawCircle(
          Offset(startX, trailY),
          8 * trailProgress,
          trailPaint..style = PaintingStyle.fill,
        );

        // White hot center of trail
        if (i < 6) {
          trailPaint.color = Colors.white.withOpacity(trailOpacity * 0.7);
          canvas.drawCircle(
            Offset(startX, trailY),
            2.5 * trailProgress,
            trailPaint..style = PaintingStyle.fill,
          );
        }
      }
    }

    // Draw rocket body - bigger
    final rocketPaint = Paint()..style = PaintingStyle.fill;

    // Outer glow - larger
    rocketPaint.color = color.withOpacity(0.7);
    canvas.drawCircle(
      Offset(startX, currentY),
      12,
      rocketPaint,
    );

    // Main body
    rocketPaint.color = color.withOpacity(0.95);
    canvas.drawCircle(
      Offset(startX, currentY),
      7,
      rocketPaint,
    );

    // Bright white head
    rocketPaint.color = Colors.white.withOpacity(0.95);
    canvas.drawCircle(
      Offset(startX, currentY),
      3.5,
      rocketPaint,
    );

    // Add sparkle effect - more visible
    if (animationValue > 0.2 && animationValue < 0.9) {
      final sparkleAngle = animationValue * pi * 10;
      for (int i = 0; i < 6; i++) {
        final angle = sparkleAngle + (i * pi / 3);
        final sparkleX = startX + cos(angle) * 14;
        final sparkleY = currentY + sin(angle) * 14;
        rocketPaint.color = Colors.white.withOpacity(0.6);
        canvas.drawCircle(
          Offset(sparkleX, sparkleY),
          2,
          rocketPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(RocketPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}

class AnimatedFirework extends StatefulWidget {
  final Firework firework;

  const AnimatedFirework({Key? key, required this.firework}) : super(key: key);

  @override
  _AnimatedFireworkState createState() => _AnimatedFireworkState();
}

class _AnimatedFireworkState extends State<AnimatedFirework>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000), // Longer explosions
    )..forward();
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
        return CustomPaint(
          painter: FireworkPainter(
            position: widget.firework.position,
            color: widget.firework.color,
            animationValue: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class FireworkPainter extends CustomPainter {
  final Offset position;
  final Color color;
  final double animationValue;

  FireworkPainter({
    required this.position,
    required this.color,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(
      size.width / 2 + position.dx,
      size.height / 2 + position.dy,
    );

    final particleCount = 40; // More particles
    final maxRadius = 150.0; // MUCH bigger explosion

    // Create explosive expansion curve
    final explosionCurve = Curves.easeOutCubic;
    final curvedValue = explosionCurve.transform(animationValue);
    final currentRadius = maxRadius * curvedValue;

    // Draw all particles with trails
    for (int i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * pi * 2;
      final x = center.dx + cos(angle) * currentRadius;
      final y = center.dy + sin(angle) * currentRadius;

      // Main particle - bigger and brighter
      final particleSize = 6 * (1 - animationValue) + 2;
      paint.color = color.withOpacity((1 - animationValue) * 0.95);
      canvas.drawCircle(
        Offset(x, y),
        particleSize,
        paint,
      );

      // Outer glow around particle - larger
      paint.color = color.withOpacity((1 - animationValue) * 0.5);
      canvas.drawCircle(
        Offset(x, y),
        particleSize * 2.5,
        paint,
      );

      // Additional soft glow
      paint.color = color.withOpacity((1 - animationValue) * 0.25);
      canvas.drawCircle(
        Offset(x, y),
        particleSize * 4,
        paint,
      );

      // Trailing effect - longer trails
      if (animationValue < 0.75) {
        for (int j = 1; j <= 3; j++) {
          final trailProgress = j / 3.0;
          final trailRadius = currentRadius * (1 - trailProgress * 0.4);
          final trailX = center.dx + cos(angle) * trailRadius;
          final trailY = center.dy + sin(angle) * trailRadius;

          paint.color = color.withOpacity(
              (1 - animationValue) * (1 - trailProgress * 0.7) * 0.6);
          canvas.drawCircle(
            Offset(trailX, trailY),
            particleSize * (1 - trailProgress * 0.5) * 0.7,
            paint,
          );
        }
      }

      // Add sparkles between main rays
      if (i % 2 == 0 && animationValue < 0.8) {
        final sparkleAngle = angle + (pi / particleCount);
        final sparkleRadius = currentRadius * 0.7;
        final sparkleX = center.dx + cos(sparkleAngle) * sparkleRadius;
        final sparkleY = center.dy + sin(sparkleAngle) * sparkleRadius;

        paint.color = Colors.white.withOpacity((1 - animationValue) * 0.7);
        canvas.drawCircle(
          Offset(sparkleX, sparkleY),
          2.5 * (1 - animationValue),
          paint,
        );
      }
    }

    // Central flash at start of explosion - BIGGER
    if (animationValue < 0.35) {
      final flashProgress = animationValue / 0.35;
      final flashSize = 35 * (1 - flashProgress);

      // White core
      paint.color = Colors.white.withOpacity((1 - flashProgress) * 0.9);
      canvas.drawCircle(center, flashSize, paint);

      // Colored outer flash
      paint.color = color.withOpacity((1 - flashProgress) * 0.7);
      canvas.drawCircle(center, flashSize * 1.5, paint);

      // Soft outer glow
      paint.color = color.withOpacity((1 - flashProgress) * 0.4);
      canvas.drawCircle(center, flashSize * 2.5, paint);
    }

    // Add ring wave effect
    if (animationValue < 0.5) {
      final ringProgress = animationValue / 0.5;
      final ringRadius = currentRadius * 1.2;
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - ringProgress)
        ..color = Colors.white.withOpacity((1 - ringProgress) * 0.6);

      canvas.drawCircle(center, ringRadius, ringPaint);
    }
  }

  @override
  bool shouldRepaint(FireworkPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}