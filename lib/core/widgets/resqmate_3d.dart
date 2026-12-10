import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class ResQMate3DShield extends StatefulWidget {
  final double size;
  const ResQMate3DShield({super.key, this.size = 148});

  @override
  State<ResQMate3DShield> createState() => _ResQMate3DShieldState();
}

class _ResQMate3DShieldState extends State<ResQMate3DShield>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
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
      builder: (_, _) {
        final angle = _controller.value * 2 * math.pi;
        final rotY = math.sin(angle) * 0.36;
        final rotX = math.cos(angle) * 0.14;
        final floatY = math.sin(angle * 2) * 5;
        final pulse = (math.sin(angle * 2) + 1) / 2;

        return SizedBox(
          width: widget.size * 1.45,
          height: widget.size * 1.25,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 3D Orbital Radar Rings
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0016)
                  ..rotateX(1.18)
                  ..rotateZ(angle),
                child: Container(
                  width: widget.size * (1.05 + pulse * 0.25),
                  height: widget.size * (1.05 + pulse * 0.25),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.red.withValues(alpha: 0.42 - pulse * 0.28),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.red.withValues(alpha: 0.15),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                ),
              ),
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0016)
                  ..rotateX(1.18)
                  ..rotateZ(-angle * 0.7),
                child: Container(
                  width: widget.size * 0.92,
                  height: widget.size * 0.92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.green.withValues(alpha: 0.45),
                      width: 2,
                    ),
                  ),
                ),
              ),
              // Floating 3D Extruded Shield Body
              Transform.translate(
                offset: Offset(0, floatY),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0018)
                    ..rotateX(rotX)
                    ..rotateY(rotY),
                  child: Container(
                    width: widget.size * 0.78,
                    height: widget.size * 0.86,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(widget.size * 0.16),
                        topRight: Radius.circular(widget.size * 0.16),
                        bottomLeft: Radius.circular(widget.size * 0.44),
                        bottomRight: Radius.circular(widget.size * 0.44),
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1A3C7E),
                          AppColors.navy,
                          AppColors.navyDark,
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.48),
                          blurRadius: 24,
                          offset: Offset(-rotY * 22, 16),
                        ),
                        BoxShadow(
                          color: AppColors.green.withValues(alpha: 0.3),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 3D Glossy Specular Highlight
                        Positioned(
                          top: 8,
                          left: 10,
                          right: 24,
                          height: widget.size * 0.25,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(alpha: 0.32),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Raised Red 3D Med Cross Emblem
                        Container(
                          width: widget.size * 0.42,
                          height: widget.size * 0.42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFF4D55), AppColors.red, Color(0xFF990F14)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: widget.size * 0.29,
                          ),
                        ),
                        Positioned(
                          bottom: widget.size * 0.1,
                          child: Container(
                            width: widget.size * 0.46,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.green.withValues(alpha: 0.6),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
}

class Volumetric3DSosButton extends StatefulWidget {
  final VoidCallback onInstantSos;
  final VoidCallback onChooseCategory;
  final bool isDispatching;

  const Volumetric3DSosButton({
    super.key,
    required this.onInstantSos,
    required this.onChooseCategory,
    this.isDispatching = false,
  });

  @override
  State<Volumetric3DSosButton> createState() => _Volumetric3DSosButtonState();
}

class _Volumetric3DSosButtonState extends State<Volumetric3DSosButton>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _holdController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _holdController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          HapticFeedback.heavyImpact();
          widget.onInstantSos();
          _holdController.reset();
        }
      });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _holdController.dispose();
    super.dispose();
  }

  void _startHold() {
    HapticFeedback.mediumImpact();
    setState(() => _pressed = true);
    _holdController.forward(from: 0);
  }

  void _cancelHold() {
    setState(() => _pressed = false);
    if (_holdController.status != AnimationStatus.completed) {
      _holdController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTapDown: (_) => _startHold(),
          onTapUp: (_) => _cancelHold(),
          onTapCancel: _cancelHold,
          child: SizedBox(
            width: 220,
            height: 200,
            child: AnimatedBuilder(
              animation: Listenable.merge([_pulseController, _holdController]),
              builder: (_, _) {
                final wave = _pulseController.value;
                final depthOffset = _pressed ? 7.0 : 0.0;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // 3D Perspective Shockwave Ring
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0014)
                        ..rotateX(0.95),
                      child: Container(
                        width: 145 + wave * 72,
                        height: 145 + wave * 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.red.withValues(alpha: (1 - wave) * 0.55),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                    // 3D Extruded Base Pedestal
                    Transform.translate(
                      offset: const Offset(0, 12),
                      child: Container(
                        width: 148,
                        height: 148,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF7D0D12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.red.withValues(alpha: 0.45),
                              blurRadius: 28,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Pressable 3D Dome Surface
                    Transform.translate(
                      offset: Offset(0, depthOffset),
                      child: Container(
                        width: 146,
                        height: 146,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            center: Alignment(-0.28, -0.35),
                            radius: 0.9,
                            colors: [
                              Color(0xFFFF6B70),
                              AppColors.red,
                              Color(0xFFA61217),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 2.5,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_holdController.value > 0)
                              SizedBox(
                                width: 132,
                                height: 132,
                                child: CircularProgressIndicator(
                                  value: _holdController.value,
                                  strokeWidth: 5,
                                  color: Colors.white,
                                ),
                              ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  widget.isDispatching
                                      ? Icons.radar_rounded
                                      : Icons.sos_rounded,
                                  color: Colors.white,
                                  size: 46,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.isDispatching
                                      ? 'SENDING...'
                                      : (_pressed ? 'HOLDING...' : 'HOLD 1.5s'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextButton.icon(
          onPressed: widget.onChooseCategory,
          icon: const Icon(Icons.tune_rounded, size: 18, color: AppColors.navy),
          label: const Text(
            'Or select specific emergency category',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

class Tilt3DCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final Color borderColor;

  const Tilt3DCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.gradient,
    this.borderColor = AppColors.cardBorder,
  });

  @override
  State<Tilt3DCard> createState() => _Tilt3DCardState();
}

class _Tilt3DCardState extends State<Tilt3DCard> {
  double _rotX = 0;
  double _rotY = 0;
  bool _active = false;

  void _updateTilt(Offset localPos, Size size) {
    final dx = (localPos.dx - size.width / 2) / (size.width / 2);
    final dy = (localPos.dy - size.height / 2) / (size.height / 2);
    setState(() {
      _active = true;
      _rotY = (dx.clamp(-1.0, 1.0)) * 0.14;
      _rotX = -(dy.clamp(-1.0, 1.0)) * 0.14;
    });
  }

  void _reset() {
    setState(() {
      _active = false;
      _rotX = 0;
      _rotY = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 180,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 110,
        );
        return GestureDetector(
          onTapDown: (d) => _updateTilt(d.localPosition, size),
          onPanUpdate: (d) => _updateTilt(d.localPosition, size),
          onTapUp: (_) {
            _reset();
            widget.onTap?.call();
          },
          onTapCancel: _reset,
          onPanEnd: (_) => _reset(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            transformAlignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0014)
              ..rotateX(_rotX)
              ..rotateY(_rotY),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: widget.gradient == null ? widget.color : null,
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: widget.borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: _active ? 0.22 : 0.09),
                  blurRadius: _active ? 18 : 10,
                  offset: Offset(-_rotY * 24, _active ? 10 : 5),
                ),
              ],
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

