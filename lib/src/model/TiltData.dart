import 'package:flutter/cupertino.dart';

/// 倾斜状态数据模型
/// 用于在交互组件(Tilt3DContainer)和视觉组件(Card/Glare)之间传递状态
class TiltData {
  /// X轴旋转角度 (控制卡片上下倾斜)
  /// 范围通常在 -0.5 到 0.5 弧度之间
  final double rotationX;

  /// Y轴旋转角度 (控制卡片左右倾斜)
  final double rotationY;

  /// 视差偏移量
  /// 用于让背景和前景产生不同步的移动，制造深度感
  final Offset parallaxOffset;

  const TiltData({
    required this.rotationX,
    required this.rotationY,
    required this.parallaxOffset,
  });

  /// 初始零状态
  static const TiltData zero = TiltData(
      rotationX: 0,
      rotationY: 0,
      parallaxOffset: Offset.zero
  );
}