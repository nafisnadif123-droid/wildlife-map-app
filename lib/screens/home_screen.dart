import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../data/animal_data.dart';
import '../models/animal_model.dart';
import '../services/map_service.dart';
import '../utils/app_colors.dart';
import '../widgets/animal_card.dart';
import '../widgets/animal_image.dart';
import '../widgets/map_marker.dart';
import '../widgets/statistic_card.dart';

/// Halaman Home: header, statistik, satwa pilihan, dan preview peta.
class HomeScreen extends StatelessWidget {
  final void Function(Animal) onOpenDetail;
  final VoidCallback onOpenMap;

  const HomeScreen({super.key, required this.onOpenDetail, required this.onOpenMap});

  @override
  Widget build(BuildContext context) {
    const animals = AnimalData.all;
    final threatened = animals.where((a) => a.statusKonservasi.isThreatened).length;
    final regions = animals.map((a) => a.pulau).toSet().length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(animals.first),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Statistik Satwa', badge: 'Data simulasi'),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.7,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  StatisticCard(icon: Icons.pets, label: 'Total satwa', value: '${animals.length}'),
                  StatisticCard(icon: Icons.warning_amber_rounded, label: 'Spesies terancam', value: '$threatened'),
                  StatisticCard(icon: Icons.place, label: 'Wilayah persebaran', value: '$regions'),
                  StatisticCard(icon: Icons.forest, label: 'Kategori habitat', value: '${AnimalData.habitatCount}'),
                ],
              ),
              const SizedBox(height: 22),
              _sectionTitle('Satwa Pilihan'),
            ],
          ),
        ),
        // Daftar satwa horizontal
        SizedBox(
          height: 225,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: animals.length,
            itemBuilder: (_, i) => AnimalCard(animal: animals[i], onTap: () => onOpenDetail(animals[i])),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Ringkasan Persebaran'),
              const SizedBox(height: 10),
              _buildMapPreview(animals),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text, {String? badge}) {
    return Row(
      children: [
        Expanded(
          child: Text(text,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.primary)),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(badge, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }

  Widget _buildHeader(Animal heroAnimal) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.travel_explore, color: AppColors.accent, size: 28),
                SizedBox(width: 8),
                Text('WILDLIFE MAP',
                    style: TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              ]),
              const SizedBox(height: 4),
              const Text('Kenali dan Lestarikan Satwa Langka Indonesia',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: Stack(fit: StackFit.expand, children: [
                    AnimalImage(url: heroAnimal.gambar),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: Text(heroAnimal.nama,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Preview peta (tidak interaktif) dengan tombol "Lihat Peta".
  Widget _buildMapPreview(List<Animal> animals) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 210,
        child: Stack(children: [
          FlutterMap(
            options: const MapOptions(
              initialCenter: MapService.indonesiaCenter,
              initialZoom: 3.6,
              interactionOptions: InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(urlTemplate: MapService.tileUrl, userAgentPackageName: MapService.userAgent),
              MarkerLayer(
                markers: [
                  for (final a in animals)
                    Marker(
                      point: MapService.pointOf(a),
                      width: 20,
                      height: 20,
                      child: AnimalMarker(animal: a, size: 20),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: FilledButton.icon(
              onPressed: onOpenMap,
              icon: const Icon(Icons.map, size: 18),
              label: const Text('Lihat Peta'),
            ),
          ),
        ]),
      ),
    );
  }
}
