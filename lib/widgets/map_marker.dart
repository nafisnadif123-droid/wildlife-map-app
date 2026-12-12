import 'package:flutter/material.dart';
import '../models/animal_model.dart';

/// Tampilan marker di peta: lingkaran berwarna sesuai status konservasi.
class AnimalMarker extends StatelessWidget {
  final Animal animal;
  final VoidCallback? onTap;
  final double size;

  const AnimalMarker({super.key, required this.animal, this.onTap, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: animal.statusKonservasi.color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Icon(Icons.pets, color: Colors.white, size: size * 0.5),
      ),
    );
  }
}
