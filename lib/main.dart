import 'package:flutter/material.dart';
import 'features/car/car_page.dart';

void main() {
  runApp(const WheresMyCarApp());
}

class WheresMyCarApp extends StatelessWidget {
  const WheresMyCarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Where's My Car  Jenni, Fer, Dari",
      home: CarPage(),
    );
  }
}
