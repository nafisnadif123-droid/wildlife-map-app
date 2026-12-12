import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../data/animal_data.dart';
import '../models/animal_model.dart';
import '../services/map_service.dart';
import '../utils/app_colors.dart';
import '../widgets/animal_image.dart';
import '../widgets/map_marker.dart';
import '../widgets/status_chip.dart';

/// Halaman Peta (fitur utama GIS).
class MapScreen extends StatefulWidget {
  final Animal? focusAnimal;
  final int focusToken; // berubah => peta harus berpindah ke focusAnimal
  final void Function(Animal) onOpenDetail;

  const MapScreen({
    super.key,
    required this.focusAnimal,
    required this.focusToken,
    required this.onOpenDetail,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _controller = MapController();

  // Nilai filter (null = semua)
  String? _pulau;
  String? _kategori;
  ConservationStatus? _status;

  List<Animal> get _filtered =>
      MapService.filter(pulau: _pulau, kategori: _kategori, status: _status);

  int get _activeFilters =>
      [_pulau, _kategori, _status].where((e) => e != null).length;

  @override
  void didUpdateWidget(covariant MapScreen old) {
    super.didUpdateWidget(old);
    // Dipanggil ketika tombol "Lihat di Peta" ditekan di halaman Detail.
    if (widget.focusToken != old.focusToken && widget.focusAnimal != null) {
      final a = widget.focusAnimal!;
      setState(() {
        _pulau = null;
        _kategori = null;
        _status = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.move(MapService.pointOf(a), 8);
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _pulau = null;
      _kategori = null;
      _status = null;
    });
    _controller.move(MapService.indonesiaCenter, MapService.indonesiaZoom);
  }

  /// Bottom sheet berisi info singkat satwa saat marker ditekan.
  void _showAnimalSheet(Animal a) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AnimalImage(url: a.gambar, width: 96, height: 96),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.nama,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(a.namaIlmiah,
                          style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              fontSize: 12,
                              color: AppColors.textMuted)),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.place,
                            size: 15, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Expanded(
                            child: Text(a.lokasi,
                                style: const TextStyle(fontSize: 12))),
                      ]),
                      const SizedBox(height: 8),
                      StatusChip(status: a.statusKonservasi, showLabel: true),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onOpenDetail(a);
                },
                child: const Text('Lihat Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom sheet filter: pulau, jenis satwa, status konservasi.
  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Widget group<T>(String title, List<T> items, T? selected,
              String Function(T) label, void Function(T?) onChange) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 8, runSpacing: 0, children: [
                    ChoiceChip(
                      label: const Text('Semua'),
                      selected: selected == null,
                      onSelected: (_) {
                        onChange(null);
                        setSheet(() {});
                      },
                    ),
                    for (final item in items)
                      ChoiceChip(
                        label: Text(label(item)),
                        selected: selected == item,
                        onSelected: (_) {
                          onChange(item);
                          setSheet(() {});
                        },
                      ),
                  ]),
                  const SizedBox(height: 14),
                ]);
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Filter Peta',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                    const SizedBox(height: 14),
                    group<String>('Pulau', AnimalData.islands, _pulau, (s) => s,
                        (v) {
                      setState(() => _pulau = v);
                      // Pusatkan peta ke pulau yang dipilih
                      if (v != null) {
                        _controller.move(MapService.islandCenters[v]!, 6);
                      } else {
                        _controller.move(MapService.indonesiaCenter,
                            MapService.indonesiaZoom);
                      }
                    }),
                    group<String>(
                        'Jenis Satwa',
                        AnimalData.categories,
                        _kategori,
                        (s) => s,
                        (v) => setState(() => _kategori = v)),
                    group<ConservationStatus>(
                        'Status Konservasi',
                        ConservationStatus.values,
                        _status,
                        (s) => '${s.code} · ${s.label}',
                        (v) => setState(() => _status = v)),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Terapkan')),
                    ),
                  ]),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final wilayah = _pulau ?? 'Seluruh Indonesia';

    return Stack(children: [
      FlutterMap(
        mapController: _controller,
        options: const MapOptions(
          initialCenter: MapService.indonesiaCenter,
          initialZoom: MapService.indonesiaZoom,
          minZoom: 3,
          maxZoom: 18,
        ),
        children: [
          TileLayer(
              urlTemplate: MapService.tileUrl,
              userAgentPackageName: MapService.userAgent),
          MarkerLayer(
            markers: [
              for (final a in list)
                Marker(
                  point: MapService.pointOf(a),
                  width: 44,
                  height: 44,
                  child: AnimalMarker(
                      animal: a, size: 44, onTap: () => _showAnimalSheet(a)),
                ),
            ],
          ),
        ],
      ),

      // Kartu informasi wilayah + tombol filter.
      // Align(topCenter) + mainAxisSize.min menjaga kartu tetap setinggi isinya
      // sehingga tidak menutupi peta.
      SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              elevation: 3,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                child: Row(children: [
                  const Icon(Icons.public, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(wilayah,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                            list.isEmpty
                                ? 'Belum ada satwa terdata di wilayah ini'
                                : '${list.length} satwa terdata',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textMuted),
                          ),
                        ]),
                  ),
                  if (_activeFilters > 0)
                    IconButton(
                        onPressed: _resetFilter,
                        icon: const Icon(Icons.filter_alt_off),
                        tooltip: 'Reset'),
                  Badge(
                    isLabelVisible: _activeFilters > 0,
                    label: Text('$_activeFilters'),
                    child: IconButton.filledTonal(
                      onPressed: _showFilterSheet,
                      icon: const Icon(Icons.tune),
                      tooltip: 'Filter',
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),

      // Legenda status konservasi
      Positioned(
        left: 12,
        bottom: 12,
        child: Card(
          elevation: 3,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Legenda',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  for (final s in ConservationStatus.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1.5),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                                color: s.color, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text('${s.code} ${s.label}',
                            style: const TextStyle(fontSize: 10.5)),
                      ]),
                    ),
                ]),
          ),
        ),
      ),

      // Atribusi OpenStreetMap (wajib)
      Positioned(
        right: 8,
        bottom: 8,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white70,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text('© OpenStreetMap contributors',
              style: TextStyle(fontSize: 10)),
        ),
      ),
    ]);
  }
}
