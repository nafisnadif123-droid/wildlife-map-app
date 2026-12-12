import 'package:flutter/material.dart';
import '../data/animal_data.dart';
import '../models/animal_model.dart';
import '../utils/app_colors.dart';
import '../widgets/animal_image.dart';
import '../widgets/status_chip.dart';

/// Halaman Detail Satwa.
/// Jika belum ada satwa dipilih (animal == null), tampilkan daftar pilihan.
class DetailScreen extends StatelessWidget {
  final Animal? animal;
  final void Function(Animal) onSelect;
  final void Function(Animal) onShowOnMap;
  final VoidCallback onClear;

  const DetailScreen({
    super.key,
    required this.animal,
    required this.onSelect,
    required this.onShowOnMap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final a = animal;
    return a == null ? _buildPicker() : _buildDetail(a);
  }

  // ---------- Daftar satwa (saat belum memilih) ----------
  Widget _buildPicker() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Detail Satwa',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary)),
          const SizedBox(height: 4),
          const Text('Pilih satwa untuk melihat informasi lengkap.',
              style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 14),
          for (final item in AnimalData.all)
            Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 10),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: InkWell(
                onTap: () => onSelect(item),
                child: Row(children: [
                  AnimalImage(url: item.gambar, width: 90, height: 90),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.nama,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          Text(item.namaIlmiah,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 12,
                                  color: AppColors.textMuted)),
                          const SizedBox(height: 6),
                          StatusChip(status: item.statusKonservasi),
                        ]),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  // ---------- Detail satu satwa ----------
  Widget _buildDetail(Animal a) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 260,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              tooltip: 'Pilih satwa lain',
              onPressed: onClear,
              icon: const Icon(Icons.list_alt),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
            title: Text(a.nama,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                )),
            background: Stack(fit: StackFit.expand, children: [
              AnimalImage(url: a.gambar),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      Colors.black.withValues(alpha: 0.65),
                      Colors.transparent
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _section(
                  'Informasi Umum',
                  Icons.info_outline,
                  [
                    _row('Nama', a.nama),
                    _row('Nama ilmiah', a.namaIlmiah, italic: true),
                    _row('Nama lokal', a.namaLokal),
                    _row('Kategori', a.kategori),
                  ],
                  trailingTop:
                      StatusChip(status: a.statusKonservasi, showLabel: true)),
              _populationSection(a),
              _section('Informasi Habitat', Icons.forest, [
                _row('Jenis habitat', a.habitat),
                _row('Wilayah', a.pulau),
                _row('Kawasan', a.lokasi),
                _row('Kondisi habitat', a.kondisiHabitat),
              ]),
              _section(
                  'Persebaran Geografis',
                  Icons.location_on_outlined,
                  [
                    _row('Lokasi', '${a.lokasi}, ${a.pulau}'),
                    _row('Koordinat',
                        '${a.latitude.toStringAsFixed(2)}, ${a.longitude.toStringAsFixed(2)}'),
                  ],
                  footer: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => onShowOnMap(a),
                      icon: const Icon(Icons.map),
                      label: const Text('Lihat di Peta'),
                    ),
                  )),
              _section('Informasi Tambahan', Icons.menu_book_outlined, [
                _row('Deskripsi', a.deskripsi),
                _row('Karakteristik', a.karakteristik),
                _row('Makanan', a.makanan),
                _row('Ancaman', a.ancaman),
                _row('Upaya konservasi', a.upayaKonservasi),
              ]),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _populationSection(Animal a) {
    return _section(
        'Informasi Populasi',
        Icons.groups_outlined,
        [
          Row(children: [
            Expanded(
                child: _miniStat('Perkiraan populasi', a.populasi, Icons.pets)),
            const SizedBox(width: 10),
            Expanded(child: _miniStat('Tren', a.tren.label, a.tren.icon)),
          ]),
          const SizedBox(height: 10),
          _row('Tahun data', '${a.tahunData}'),
          _row('Sumber data', a.sumberData),
        ],
        trailingTop: a.populasiSimulasi
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Data simulasi',
                    style:
                        TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
              )
            : null);
  }

  Widget _miniStat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      ]),
    );
  }

  /// Kartu bagian dengan judul, isi, dan (opsional) chip di kanan judul.
  Widget _section(String title, IconData icon, List<Widget> children,
      {Widget? trailingTop, Widget? footer}) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: AppColors.secondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ),
          ]),
          if (trailingTop != null) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: trailingTop),
          ],
          const SizedBox(height: 10),
          ...children,
          if (footer != null) ...[const SizedBox(height: 10), footer],
        ]),
      ),
    );
  }

  Widget _row(String label, String value, {bool italic = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        Text(value,
            style: TextStyle(
                fontSize: 13.5,
                fontStyle: italic ? FontStyle.italic : FontStyle.normal)),
      ]),
    );
  }
}
