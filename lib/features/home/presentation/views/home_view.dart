import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
  padding: const EdgeInsets.fromLTRB(16, 60, 16, 120),
  itemCount: 15,
  itemBuilder: (context, index) => Container(
    height: 110,
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: index.isEven ? Colors.deepOrange : Colors.teal,
      borderRadius: BorderRadius.circular(20),
    ),
  ),
),
    );
  }
}