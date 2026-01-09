import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GoldEmbossedSvg extends StatelessWidget {
  final String assetName;
  final double width;
  final double height;
  /// 凸起深度：数值越大，浮雕感越强 (建议 3.0 ~ 6.0)
  final double depth;

  const GoldEmbossedSvg({
    super.key,
    required this.assetName,
    required this.width,
    required this.height,
    this.depth = 4.0, // 默认加大深度
  });

  @override
  Widget build(BuildContext context) {
    // 黄金渐变 (与卡片背景一致)
    const goldGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFE6C15D),
        Color(0xFFD4AF37),
        Color(0xFFB8860B),
        Color(0xFFD4AF37),
        Color(0xFFE6C15D),
      ],
      stops: [0.0, 0.3, 0.6, 0.8, 1.0],
    );

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // 1. 深色阴影层 (Shadow) - 模拟右下投影
          // 偏移量 = depth
          Positioned.fill(
            left: depth,
            top: depth,
            child: SvgPicture.asset(
              assetName,
              colorFilter: ColorFilter.mode(
                // 加深阴影浓度，从 0.3 -> 0.6
                Colors.black.withOpacity(0.6),
                BlendMode.srcIn,
              ),
            ),
          ),

          // 2. 亮色高光层 (Highlight) - 模拟左上受光面
          // 偏移量 = depth / 2 (高光通常比阴影短一点会更自然，也可以设为 depth)
          Positioned.fill(
            right: depth / 1.5,
            bottom: depth / 1.5,
            child: SvgPicture.asset(
              assetName,
              colorFilter: ColorFilter.mode(
                // 提亮高光浓度，从 0.5 -> 0.8
                Colors.white.withOpacity(0.8),
                BlendMode.srcIn,
              ),
            ),
          ),

          // 3. 本体层 (Main) - 黄金材质
          Positioned.fill(
            child: ShaderMask(
              shaderCallback: (Rect bounds) {
                return goldGradient.createShader(bounds);
              },
              blendMode: BlendMode.srcIn,
              child: SvgPicture.asset(
                assetName,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
          ),
        ],
      ),
    );
  }
}