import 'package:flutter/material.dart';

/// Status konservasi IUCN beserta warna untuk marker & legenda.
enum ConservationStatus {
  cr('CR', 'Kritis', Color(0xFFC62828)),
  en('EN', 'Terancam Punah', Color(0xFFEF6C00)),
  vu('VU', 'Rentan', Color(0xFFD4A017)),
  nt('NT', 'Hampir Terancam', Color(0xFF40916C)),
  lc('LC', 'Risiko Rendah', Color(0xFF1B4332));

  final String code;
  final String label;
  final Color color;
  const ConservationStatus(this.code, this.label, this.color);

  /// Dianggap "terancam punah" jika CR, EN, atau VU.
  bool get isThreatened => this == cr || this == en || this == vu;
}

/// Tren populasi satwa.
enum PopulationTrend {
  meningkat('Meningkat', Icons.trending_up),
  stabil('Stabil', Icons.trending_flat),
  menurun('Menurun', Icons.trending_down);

  final String label;
  final IconData icon;
  const PopulationTrend(this.label, this.icon);
}

/// Model data satwa. Mudah dipetakan dari JSON (REST API) di kemudian hari.
class Animal {
  final String id;
  final String nama;
  final String namaLokal;
  final String namaIlmiah;
  final String kategori; // Mamalia / Reptil / Burung
  final String gambar; // URL gambar (atau path asset)
  final ConservationStatus statusKonservasi;
  final String populasi;
  final PopulationTrend tren;
  final int tahunData;
  final bool populasiSimulasi; // true = data hanya untuk demonstrasi
  final String habitat; // jenis habitat
  final String kondisiHabitat;
  final String pulau;
  final String lokasi; // nama taman nasional / kawasan
  final double latitude;
  final double longitude;
  final String deskripsi;
  final String karakteristik;
  final String makanan;
  final String ancaman;
  final String upayaKonservasi;
  final String sumberData;

  const Animal({
    required this.id,
    required this.nama,
    required this.namaLokal,
    required this.namaIlmiah,
    required this.kategori,
    required this.gambar,
    required this.statusKonservasi,
    required this.populasi,
    required this.tren,
    required this.tahunData,
    required this.populasiSimulasi,
    required this.habitat,
    required this.kondisiHabitat,
    required this.pulau,
    required this.lokasi,
    required this.latitude,
    required this.longitude,
    required this.deskripsi,
    required this.karakteristik,
    required this.makanan,
    required this.ancaman,
    required this.upayaKonservasi,
    required this.sumberData,
  });
}
