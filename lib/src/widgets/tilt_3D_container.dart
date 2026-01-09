import 'package:flutter/material.dart';
import 'dart:ui' as ui;

import '../model/TiltData.dart';

/// 3D 倾斜交互容器
/// 职责：
/// 1. 监听用户手势 (GestureDetector)
/// 2. 计算 3D 旋转角度和视差偏移
/// 3. 执行 3D Transform 变换
/// 4. 处理手指离开后的回弹动画
class Tilt3DContainer extends StatefulWidget {
  /// 构建器，将计算好的 [TiltData] 传递给子组件使用
  final Widget Function(BuildContext context, TiltData data) builder;

  /// 手指离开后，卡片回正的动画时长
  final Duration resetDuration;

  const Tilt3DContainer({
    super.key,
    required this.builder,
    this.resetDuration = const Duration(milliseconds: 600),
  });

  @override
  State<Tilt3DContainer> createState() => _Tilt3DContainerState();
}

class _Tilt3DContainerState extends State<Tilt3DContainer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // --- 核心状态变量 ---
  double _rotationX = 0; // 上下翻转
  double _rotationY = 0; // 左右翻转
  Offset _parallaxOffset = Offset.zero; // 视差位移

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.resetDuration,
    );

    // 监听动画值，实现平滑回弹效果
    _controller.addListener(() {
      if (_controller.isAnimating) {
        setState(() {
          // 使用 lerpDouble 将当前角度平滑过渡到 0
          _rotationX = ui.lerpDouble(_rotationX, 0, _controller.value) ?? 0;
          _rotationY = ui.lerpDouble(_rotationY, 0, _controller.value) ?? 0;
          _parallaxOffset = Offset.lerp(_parallaxOffset, Offset.zero, _controller.value) ?? Offset.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 处理手指拖动更新
  void _onPanUpdate(DragUpdateDetails details) {
    // 获取组件尺寸和中心点
    final size = context.size ?? Size.zero;
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // 归一化坐标 (-1.0 到 1.0)
    final normX = (details.localPosition.dx - centerX) / centerX;
    final normY = (details.localPosition.dy - centerY) / centerY;

    // 设置最大旋转角度限制 (弧度)
    const maxRotation = 0.40;

    setState(() {
      // Y轴坐标控制 X轴旋转 (手指上下动，卡片绕横轴转)
      _rotationX = normY * -maxRotation;
      // X轴坐标控制 Y轴旋转 (手指左右动，卡片绕纵轴转)
      _rotationY = normX * maxRotation;

      // 计算视差偏移量 (背景移动距离)
      // 数值越大，深景深效果越明显
      _parallaxOffset = Offset(normX * 50, normY * 40);
    });
  }

  /// 手指离开，触发回弹动画
  void _onPanEnd(DragEndDetails details) {
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // 封装数据传给子组件
    final tiltData = TiltData(
      rotationX: _rotationX,
      rotationY: _rotationY,
      parallaxOffset: _parallaxOffset,
    );

    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onPanCancel: () => _controller.forward(from: 0),
      child: Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0008) // 关键点：设置透视深度 (Perspective)
          ..rotateX(_rotationX)
          ..rotateY(_rotationY),
        alignment: Alignment.center,
        // 回调 Builder
        child: widget.builder(context, tiltData),
      ),
    );
  }
}

/// 全息高光组件
/// 职责：根据倾斜角度绘制一道扫过卡片的光束
class HolographicGlare extends StatelessWidget {
  final TiltData data;
  final BorderRadius? borderRadius;

  const HolographicGlare({
    super.key,
    required this.data,
    this.borderRadius
  });

  @override
  Widget build(BuildContext context) {
    // 根据旋转角度动态计算渐变的起始和结束位置
    // 这里的系数 *5 是为了让光线移动的幅度比卡片旋转幅度大，产生"光影流过"的感觉
    final alignX = -2 - data.rotationY * 5;
    final alignY = -2 + data.rotationX * 5;

    final endAlignX = 2 - data.rotationY * 5;
    final endAlignY = 2 + data.rotationX * 5;

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: borderRadius, // 裁切高光，使其不溢出卡片圆角
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.0), // 透明
              Colors.white.withOpacity(0.4), // 中间高亮
              Colors.white.withOpacity(0.0), // 透明
            ],
            // 动态改变渐变方向
            begin: Alignment(alignX, alignY),
            end: Alignment(endAlignX, endAlignY),
            stops: const [0.3, 0.5, 0.7], // 控制光束宽度
          ),
        ),
      ),
    );
  }
}