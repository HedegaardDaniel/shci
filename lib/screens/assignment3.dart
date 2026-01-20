import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';
import 'dart:math';

class Assignment3 extends StatefulWidget {
  @override
  _Assignment3State createState() => _Assignment3State();
}

class _Assignment3State extends State<Assignment3> {
  StreamSubscription? _accelerometerSub;
  double g = 9.81;

  bool inAir = false;
  DateTime? throwStart;
  DateTime? peakTime;
  double maxHeight = 0;
  double filteredAcc = 9.81;

  List<double> accHistory = [];

  final double alpha = 0.2; // low-pass filter

  @override
  void initState() {
    super.initState();
    _accelerometerSub = accelerometerEventStream().listen((
      AccelerometerEvent event,
    ) {
      double totalAcc = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      filteredAcc = alpha * totalAcc + (1 - alpha) * filteredAcc;

      // Always update graph
      accHistory.add(filteredAcc);
      if (accHistory.length > 200) accHistory.removeAt(0);

      // Start timing as soon as you release your hand
      if (!inAir && filteredAcc < 10.0) {
        inAir = true;
        throwStart = DateTime.now();
        peakTime = DateTime.now();
      }

      // Update peak while in air
      if (inAir && filteredAcc < g) {
        peakTime = DateTime.now();
      }

      // Caught
      if (inAir && filteredAcc > 12) {
        final throwEnd = DateTime.now();
        final totalAirTime =
            throwEnd.difference(throwStart!).inMilliseconds / 1000;
        final ascentTime =
            peakTime!.difference(throwStart!).inMilliseconds / 1000;

        // Cheat prevention: require ascent then descent
        if (ascentTime > 0 && totalAirTime < 3 * ascentTime) {
          maxHeight = 0.5 * g * totalAirTime * totalAirTime;
        } else {
          maxHeight = 0; // discard invalid
        }

        inAir = false;
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Assignment 3: Throw Height')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Throw your phone straight up!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              maxHeight > 0
                  ? 'Max Height: ${maxHeight.toStringAsFixed(2)} m'
                  : 'Ready to measure...',
              style: TextStyle(fontSize: 28, color: Colors.blueAccent),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  maxHeight = 0;
                  accHistory.clear();
                  inAir = false;
                  throwStart = null;
                  peakTime = null;
                  filteredAcc = g; // reset filter to normal gravity
                });
              },
              child: Text('Reset'),
            ),
            SizedBox(height: 16),
            Text('Real-time Acceleration (m/s²)'),
            SizedBox(height: 8),
            // Simple graph
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black26),
                  color: Colors.white,
                ),
                child: CustomPaint(painter: AccGraphPainter(accHistory)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Painter for simple acceleration graph
class AccGraphPainter extends CustomPainter {
  final List<double> accHistory;

  AccGraphPainter(this.accHistory);

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final gravityPaint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    if (accHistory.isEmpty) return;

    final path = Path();
    double maxAcc = 20.0;

    for (int i = 0; i < accHistory.length; i++) {
      double x = i / (accHistory.length - 1) * size.width;
      double clampedAcc = accHistory[i].clamp(0, maxAcc);
      double y = size.height - (clampedAcc / maxAcc * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw acceleration path
    canvas.drawPath(path, linePaint);

    // Draw horizontal line for gravity
    double gravityY = size.height - (9.81 / maxAcc * size.height);
    canvas.drawLine(
      Offset(0, gravityY),
      Offset(size.width, gravityY),
      gravityPaint,
    );
  }

  @override
  bool shouldRepaint(covariant AccGraphPainter oldDelegate) =>
      oldDelegate.accHistory != accHistory;
}
