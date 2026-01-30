import 'package:flutter/material.dart';

class AnimatedCounter extends ImplicitlyAnimatedWidget {
  final double value;
  final TextStyle? style;
  final String prefix;
  
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '\$',
    Duration duration = const Duration(milliseconds: 800),
    Curve curve = Curves.easeOutCubic,
  }) : super(duration: duration, curve: curve);
  
  @override
  AnimatedCounterState createState() => AnimatedCounterState();
}

class AnimatedCounterState extends AnimatedWidgetBaseState<AnimatedCounter> {
  Tween<double>? _valueTween;
  
  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _valueTween = visitor(
      _valueTween,
      widget.value,
      (dynamic value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
  }
  
  @override
  Widget build(BuildContext context) {
    final value = _valueTween?.evaluate(animation) ?? 0.0;
    return Text(
      '${widget.prefix}${value.toStringAsFixed(2)}',
      style: widget.style,
    );
  }
}
