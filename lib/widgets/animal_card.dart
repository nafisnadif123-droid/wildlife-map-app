import 'package:flutter/material.dart';
import '../models/animal_model.dart';
import '../utils/app_colors.dart';
import 'animal_image.dart';
import 'status_chip.dart';

/// Kartu satwa (dipakai di Home dan daftar Detail).
class AnimalCard extends StatelessWidget {
  final Animal animal;
  final VoidCallback onTap;
  final double width;

  const AnimalCard({super.key, required this.animal, required this.onTap, this.width = 170});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimalImage(url: animal.gambar, height: 110, width: double.infinity),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(animal.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(animal.namaIlmiah,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontStyle: FontStyle.italic, fontSize: 11, color: AppColors.textMuted)),
                    const SizedBox(height: 8),
                    StatusChip(status: animal.statusKonservasi),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
