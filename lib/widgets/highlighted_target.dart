import 'package:flutter/material.dart';

class TooltipTarget extends StatelessWidget {
  final String targetId;
  final Widget child;
  final Map<String, GlobalKey> registry;

  const TooltipTarget({
    super.key,
    required this.targetId,
    required this.child,
    required this.registry,
  });

  @override
  Widget build(BuildContext context) {
    final key = registry.putIfAbsent(targetId, () => GlobalKey());
    return KeyedSubtree(
      key: key,
      child: child,
    );
  }
}