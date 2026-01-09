import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../card.dart';

class GoldCard extends StatelessWidget {
  const GoldCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const cardWidth = 320.0;
    const cardHeight = 460.0;
    const borderRadius = BorderRadius.all(Radius.circular(24));
    return Tilt3DContainer(
      builder: (BuildContext context, TiltData tiltData) {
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
              _buildMetallicBorder(borderRadius, tiltData),

              Padding(
                padding: const EdgeInsets.all(10.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: LayoutBuilder(
                      builder: (context, size) {
                        return Stack(
                          children: [
                            // 黑色遮罩，增加层次感
                            Positioned.fill(
                              child: CustomPaint(
                                painter: GoldTexturePainter(),
                                size: Size.infinite,
                              ),
                            ),

                            // 叠加一层微弱的黑色渐变，增加四周的暗角，使中间更有质感
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment.center,
                                    radius: 0.8,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.2),
                                    ],
                                    stops: const [0.6, 1.0],
                                  ),
                                ),
                              ),
                            ),

                            Center(child: child),

                            // Layer 4: 全息高光层 (叠加在最上方)
                            HolographicGlare(
                              data: tiltData,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ],
                        );
                      }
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

Widget _buildMetallicBorder(BorderRadius borderRadius, TiltData data) {
  final alignX = data.rotationY * 4;
  final alignY = -data.rotationX * 4;
  return Container(
    decoration: BoxDecoration(
      borderRadius: borderRadius,
      gradient: LinearGradient(
        begin: Alignment(-1 + alignX, -1 + alignY),
        end: Alignment(1 + alignX, 1 + alignY),
        colors: [
          Colors.yellow[700]!,
          Colors.yellow[300]!,
          Colors.yellow,
          Colors.yellow[300]!,
          Colors.yellow[800]!,
        ],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
        tileMode: TileMode.mirror,
      ),
    ),
  );
}


/// 黄金纹理绘制器
/// 模拟金箔/磨砂金的质感
class GoldTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint();

    // 1. 绘制金色底色渐变 (模拟金属光泽的基础走向)
    // 使用线性渐变模拟光线从左上角射入
    paint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFE6C15D), // 亮金色
        Color(0xFFD4AF37), // 标准金
        Color(0xFFB8860B), // 暗金/古铜
        Color(0xFFD4AF37), // 标准金
        Color(0xFFE6C15D), // 亮金色
      ],
      stops: [0.0, 0.3, 0.6, 0.8, 1.0],
    ).createShader(rect);

    canvas.drawRect(rect, paint);
    paint.shader = null; // 清除 shader，准备画噪点

    // 2. 绘制高频噪点 (模拟磨砂/金箔颗粒感)
    // 使用固定种子的随机数，确保每次重绘噪点位置不变，避免闪烁
    final random = math.Random(42);

    // 噪点数量：根据面积动态计算，保证密度一致
    // 这里的密度系数可以调整，数值越大颗粒越密
    final int noiseCount = (size.width * size.height * 0.4).toInt();

    // 批量绘制点比循环 drawRect 性能更好
    final List<Offset> lightPoints = [];
    final List<Offset> darkPoints = [];

    for (int i = 0; i < noiseCount; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;

      // 随机生成亮斑或暗斑
      if (random.nextBool()) {
        lightPoints.add(Offset(x, y));
      } else {
        darkPoints.add(Offset(x, y));
      }
    }

    // 绘制暗色颗粒 (增加深度)
    paint.color = Colors.black.withOpacity(0.08); // 透明度很低，不仅是黑色，而是加深底色
    paint.strokeWidth = 1.0;
    paint.strokeCap = StrokeCap.round;
    canvas.drawPoints(ui.PointMode.points, darkPoints, paint);

    // 绘制亮色颗粒 (模拟微弱反光)
    paint.color = Colors.white.withOpacity(0.15);
    canvas.drawPoints(ui.PointMode.points, lightPoints, paint);

    // 3. 绘制细微划痕 (可选，模拟拉丝金属感)
    // 如果想要纯磨砂，可以注释掉这一段
    paint.color = Colors.white.withOpacity(0.05);
    paint.strokeWidth = 0.5;
    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final length = random.nextDouble() * 20 + 5;
      // 随机角度的小划痕
      final angle = random.nextDouble() * math.pi;
      canvas.drawLine(
          Offset(x, y),
          Offset(x + math.cos(angle) * length, y + math.sin(angle) * length),
          paint
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    // 纹理是静态的，不需要重绘
    return false;
  }
}
