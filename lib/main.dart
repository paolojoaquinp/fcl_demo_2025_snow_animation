import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snowflake Animation Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SnowflakeAnimationScreen(),
    );
  }
}

class SnowflakeAnimationScreen extends StatelessWidget {
  const SnowflakeAnimationScreen({super.key});

  Widget _buildListView() {
    final entries = <String>['❄️ Copos de Nieve', '🌨️ Animación', '⚡ Rendimiento', '🎮 Motor Gráfico', '🔥 Saturación', '💫 Partículas'];
    final colorCodes = <int>[600, 500, 400, 300, 200, 100];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, index) {
        return Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.blue[colorCodes[index]],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              entries[index],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: entries.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌨️ Demo de Saturación con Copos de Nieve'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E3A8A), // Azul oscuro
              Color(0xFF3B82F6), // Azul medio
              Color(0xFF93C5FD), // Azul claro
            ],
          ),
        ),
        child: Stack(
          children: [
            _buildListView(),
            const SnowflakeAnimationWidget(),
          ],
        ),
      ),
    );
  }
}

class SnowflakeAnimationWidget extends StatefulWidget {
  const SnowflakeAnimationWidget({super.key});

  @override
  State<SnowflakeAnimationWidget> createState() => _SnowflakeAnimationWidgetState();
}

class _SnowflakeAnimationWidgetState extends State<SnowflakeAnimationWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _windController;
  
  List<Snowflake> snowflakes = [];
  double _particleCount = 100;
  double _fallSpeed = 1.0;
  double _windStrength = 0.5;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 16), // ~60 FPS
      vsync: this,
    );
    
    _windController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    
    _initializeSnowflakes();
    _animationController.repeat();
    _windController.repeat();
  }

  void _initializeSnowflakes() {
    snowflakes.clear();
    for (int i = 0; i < _particleCount.round(); i++) {
      snowflakes.add(Snowflake());
    }
  }

  void _updateParticleCount() {
    final currentCount = snowflakes.length;
    final targetCount = _particleCount.round();
    
    if (targetCount > currentCount) {
      // Añadir más copos
      for (int i = currentCount; i < targetCount; i++) {
        snowflakes.add(Snowflake());
      }
    } else if (targetCount < currentCount) {
      // Remover copos
      snowflakes.removeRange(targetCount, currentCount);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _windController.dispose();
    super.dispose();
  }

  Widget _buildControls() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '🎛️ Controles de Saturación',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSlider(
                '❄️ Cantidad de Copos: ${_particleCount.round()}',
                _particleCount,
                10,
                2000,
                (value) {
                  setState(() {
                    _particleCount = value;
                    _updateParticleCount();
                  });
                },
              ),
              const SizedBox(height: 12),
              _buildSlider(
                '🏃‍♂️ Velocidad de Caída: ${_fallSpeed.toStringAsFixed(1)}x',
                _fallSpeed,
                0.1,
                5.0,
                (value) {
                  setState(() {
                    _fallSpeed = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              _buildSlider(
                '💨 Fuerza del Viento: ${_windStrength.toStringAsFixed(1)}x',
                _windStrength,
                0.0,
                3.0,
                (value) {
                  setState(() {
                    _windStrength = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.cyanAccent,
            inactiveTrackColor: Colors.white.withOpacity(0.3),
            thumbColor: Colors.white,
            overlayColor: Colors.cyanAccent.withOpacity(0.3),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IgnorePointer(
          ignoring: true,
          child: AnimatedBuilder(
            animation: Listenable.merge([_animationController, _windController]),
            builder: (context, child) {
              return CustomPaint(
                painter: SnowflakePainter(
                  snowflakes: snowflakes,
                  fallSpeed: _fallSpeed,
                  windStrength: _windStrength,
                  windAnimation: _windController.value,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
        _buildControls(),
        Positioned(
          top: 20,
          right: 20,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: Colors.white.withOpacity(0.9),
            onPressed: () {
              setState(() {
                _showControls = !_showControls;
              });
            },
            child: Icon(
              _showControls ? Icons.visibility_off : Icons.visibility,
              color: Colors.blue[800],
            ),
          ),
        ),
      ],
    );
  }
}

class SnowflakePainter extends CustomPainter {
  final List<Snowflake> snowflakes;
  final double fallSpeed;
  final double windStrength;
  final double windAnimation;

  SnowflakePainter({
    required this.snowflakes,
    required this.fallSpeed,
    required this.windStrength,
    required this.windAnimation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final windOffset = sin(windAnimation * 2 * pi) * windStrength * 20;
    
    for (var snowflake in snowflakes) {
      // Actualizar posición
      snowflake.y += snowflake.fallSpeed * fallSpeed;
      snowflake.x += windOffset * 0.1 + snowflake.driftSpeed;
      
      // Rotación del copo
      snowflake.rotation += snowflake.rotationSpeed;
      
      // Resetear posición si sale de la pantalla
      if (snowflake.y > size.height + 50) {
        snowflake.y = -50;
        snowflake.x = Utils.range(0, size.width);
      }
      
      if (snowflake.x > size.width + 50) {
        snowflake.x = -50;
      } else if (snowflake.x < -50) {
        snowflake.x = size.width + 50;
      }
      
      // Dibujar el copo de nieve
      canvas.save();
      canvas.translate(snowflake.x, snowflake.y);
      canvas.rotate(snowflake.rotation);
      
      final paint = Paint()
        ..color = snowflake.color
        ..style = PaintingStyle.fill;
      
      // Dibujar copo de nieve con forma de estrella
      _drawSnowflake(canvas, snowflake.size, paint);
      
      canvas.restore();
    }
  }

  void _drawSnowflake(Canvas canvas, double size, Paint paint) {
    final path = Path();
    const spikes = 6;
    const outerRadius = 1.0;
    const innerRadius = 0.4;
    
    for (int i = 0; i < spikes * 2; i++) {
      final angle = (i * pi) / spikes;
      final radius = (i % 2 == 0) ? outerRadius : innerRadius;
      final x = cos(angle) * radius * size;
      final y = sin(angle) * radius * size;
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    
    canvas.drawPath(path, paint);
    
    // Añadir un círculo central
    canvas.drawCircle(Offset.zero, size * 0.2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class Snowflake {
  late double x;
  late double y;
  late double size;
  late double fallSpeed;
  late double driftSpeed;
  late double rotation;
  late double rotationSpeed;
  late Color color;

  Snowflake() {
    x = Utils.range(0, 400);
    y = Utils.range(-500, 0);
    size = Utils.range(3, 12);
    fallSpeed = Utils.range(0.5, 2.0);
    driftSpeed = Utils.range(-0.5, 0.5);
    rotation = Utils.range(0, 2 * pi);
    rotationSpeed = Utils.range(-0.02, 0.02);
    
    // Diferentes tonos de blanco y azul claro
    final opacity = Utils.range(0.6, 1.0);
    final colorChoices = [
      Colors.white.withOpacity(opacity),
      Colors.cyanAccent.withOpacity(opacity * 0.8),
      Colors.lightBlueAccent.withOpacity(opacity * 0.9),
      const Color(0xFFE1F5FE).withOpacity(opacity),
    ];
    color = colorChoices[Random().nextInt(colorChoices.length)];
  }
}

final rng = Random();

class Utils {
  static double range(double min, double max) =>
      rng.nextDouble() * (max - min) + min;
}