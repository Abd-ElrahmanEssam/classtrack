import 'package:flutter/material.dart';

class CountdownRing extends StatefulWidget {
  final DateTime expiry;
  const CountdownRing({super.key, required this.expiry});
  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _value;

  @override
  void initState() {
    super.initState();
    final remaining = widget.expiry
        .difference(DateTime.now())
        .inMilliseconds
        .clamp(0, 120000)
        .toInt();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: remaining == 0 ? 1 : remaining),
    );
    _value = Tween<double>(begin: remaining / 120000, end: 0).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _value,
      builder: (context, _) => SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                  value: _value.value, strokeWidth: 8),
            ),
            Text('${(_value.value * 120).ceil()} s',
                style: const TextStyle(fontSize: 22)),
          ],
        ),
      ),
    );
  }
}