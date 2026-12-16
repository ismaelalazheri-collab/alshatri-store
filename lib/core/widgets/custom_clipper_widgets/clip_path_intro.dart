
import 'package:flutter/material.dart';

class ClipPathIntro extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0.0, 60); // Start from the top-left corner, move down to 60 pixels

    // First curve: bottom-left to middle
    var firstControlPoint = Offset(size.width / 4, 0); // Control point for the first curve
    var firstPoint = Offset(size.width / 2, 0); // Endpoint of the first curve
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstPoint.dx,
      firstPoint.dy,
    );

    // Second curve: middle to bottom-right
    var secondControlPoint = Offset(size.width - (size.width / 4), 0); // Control point for the second curve
    var secondPoint = Offset(size.width, 60); // Endpoint of the second curve
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondPoint.dx,
      secondPoint.dy,
    );

    path.lineTo(size.width, size.height); // Move to the bottom-right corner
    path.lineTo(0.0, size.height); // Move to the bottom-left corner
    path.close(); // Close the path

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}