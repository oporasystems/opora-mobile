import 'package:flutter/material.dart';

class OporaApp extends StatelessWidget {
  const OporaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Opora',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Opora Mobile'),
        ),
      ),
    );
  }
}
