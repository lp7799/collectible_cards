import 'package:flutter/material.dart';
import 'dart:math' as math;

// 引入我们抽离出的模型和组件
import '../model/TiltData.dart';
import '../widgets/tilt_3D_container.dart';

/// 高级宝可梦卡片组件
/// 这是一个纯 UI 组件 (Stateless)，内部状态由 Tilt3DContainer 接管
class PremiumPokemonCard extends StatelessWidget {
  const PremiumPokemonCard({
    super.key,
    required this.child,
    this.borderColors,
    this.backgroundLinearGradient, this.bgText,
  });

  final Widget child;
  final Widget? bgText;
  /// 自定义边框金属渐变色
  final List<Color>? borderColors;
  /// 自定义背景渐变
  final LinearGradient? backgroundLinearGradient;

  @override
  Widget build(BuildContext context) {
    const cardWidth = 320.0;
    const cardHeight = 460.0;
    const borderRadius = BorderRadius.all(Radius.circular(24));

    // 1. 使用 Tilt3DContainer 包裹，获取倾斜数据 (tiltData)
    return Tilt3DContainer(
      builder: (context, tiltData) {
        return Container(
          width: cardWidth,
          height: cardHeight,
          // 2. 卡片的基础容器与阴影
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 30,
                // 阴影反向移动，增强悬浮感
                offset: Offset(
                  -tiltData.rotationY * 30,
                  20 - tiltData.rotationX * 20,
                ),
                spreadRadius: -10,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Layer 0: 动态金属边框 (传入 tiltData 实现反光移动)
              _buildMetallicBorder(borderRadius, tiltData),

              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      // Layer 1: 自绘几何背景 (应用视差效果)
                      Transform.translate(
                        // 背景移动速度较快 (* 0.8)
                        offset: Offset(
                          -tiltData.parallaxOffset.dx * 0.8,
                          -tiltData.parallaxOffset.dy * 0.8,
                        ),
                        child: Transform.scale(
                          scale: 1.6, // 放大背景，防止移动时露出边缘
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: GeometricSpacePainter(
                              linearGradient: backgroundLinearGradient,
                            ),
                          ),
                        ),
                      ),

                      // 黑色遮罩，增加层次感
                      Container(color: Colors.black.withOpacity(0.3)),

                      // Layer 2: 主图层 (应用较小的视差，形成前后景深差)
                      if(bgText!=null)
                      Positioned.fill(
                        child: Transform.translate(
                          offset: Offset(
                            -tiltData.parallaxOffset.dx * 0.3,
                            -tiltData.parallaxOffset.dy * 0.3,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: 60.0,
                              bottom: 100,
                            ),
                            child: _buildMainCharacterImage(),
                          ),
                        ),
                      ),

                      // Layer 3: UI前景层 (通常不移动，或者最后移动)
                      child,

                      // Layer 4: 全息高光层 (叠加在最上方)
                      HolographicGlare(
                        data: tiltData,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 构建金属光泽边框
  /// 通过调整 LinearGradient 的 Alignment 来模拟光照变化
  Widget _buildMetallicBorder(BorderRadius borderRadius, TiltData data) {
    // 边框的反光移动系数
    final alignX = data.rotationY * 4;
    final alignY = -data.rotationX * 4;

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment(-1 + alignX, -1 + alignY),
          end: Alignment(1 + alignX, 1 + alignY),
          colors:
          borderColors ??
              [
                Colors.grey[700]!,
                Colors.grey[300]!,
                Colors.white,
                Colors.grey[300]!,
                Colors.grey[800]!,
              ],
          stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
          tileMode: TileMode.mirror,
        ),
      ),
    );
  }

  /// 构建主图占位符 (示例)
  Widget _buildMainCharacterImage() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withOpacity(0.4),
            blurRadius: 60,
            spreadRadius: -20,
          ),
        ],
      ),
      child:bgText,
    );
  }
}

/// 几何背景绘制器
/// 用于绘制卡片底部的星空/几何图案
class GeometricSpacePainter extends CustomPainter {
  final LinearGradient? linearGradient;

  GeometricSpacePainter({this.linearGradient});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final random = math.Random(100); // 固定种子，保证每次绘制一致

    final rect = Offset.zero & size;
    // 绘制背景渐变
    paint.shader =
        (linearGradient ??
            const LinearGradient(
              colors: [
                Color(0xFF0F0C29),
                Color(0xFF302B63),
                Color(0xFF24243E),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ))
            .createShader(rect);
    canvas.drawRect(rect, paint);

    paint.shader = null;

    // 绘制随机方块
    paint.color = Colors.cyanAccent.withOpacity(0.15);
    paint.style = PaintingStyle.fill;
    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final side = random.nextDouble() * 25 + 5;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.pi / 4); // 旋转45度
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        paint,
      );
      canvas.restore();
    }

    // 绘制十字星光
    paint.color = Colors.white.withOpacity(0.6);
    paint.strokeWidth = 1.5;
    paint.style = PaintingStyle.stroke;
    for (int i = 0; i < 60; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final armLength = random.nextDouble() * 4 + 2;
      canvas.drawLine(
        Offset(x - armLength, y),
        Offset(x + armLength, y),
        paint,
      );
      canvas.drawLine(
        Offset(x, y - armLength),
        Offset(x, y + armLength),
        paint,
      );
      // 绘制中心亮点
      canvas.drawCircle(
        Offset(x, y),
        1,
        paint
          ..style = PaintingStyle.fill
          ..color = Colors.white,
      );
      // 还原画笔状态
      paint.style = PaintingStyle.stroke;
      paint.color = Colors.white.withOpacity(0.6);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}