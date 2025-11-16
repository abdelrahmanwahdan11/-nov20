import 'package:flutter/material.dart';

Future<void> showGlassOverlayCard({
  required BuildContext context,
  required Widget front,
  required Widget back,
}) async {
  await showGeneralDialog(
    context: context,
    barrierColor: Colors.black54,
    barrierDismissible: true,
    barrierLabel: 'overlay',
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: _OverlayFlipper(front: front, back: back, animation: animation),
      );
    },
    transitionDuration: const Duration(milliseconds: 400),
  );
}

class _OverlayFlipper extends StatefulWidget {
  const _OverlayFlipper({required this.front, required this.back, required this.animation});
  final Widget front;
  final Widget back;
  final Animation<double> animation;

  @override
  State<_OverlayFlipper> createState() => _OverlayFlipperState();
}

class _OverlayFlipperState extends State<_OverlayFlipper> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleCard() {
    setState(() {
      _showFront = !_showFront;
      if (_showFront) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: Tween<double>(begin: 0.8, end: 1).animate(widget.animation).value,
      duration: const Duration(milliseconds: 400),
      child: GestureDetector(
        onTap: _toggleCard,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final value = _controller.value;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(value * 3.1415),
              child: value < 0.5 ? widget.front : Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..rotateY(3.1415),
                child: widget.back,
              ),
            );
          },
        ),
      ),
    );
  }
}
