import 'package:latlong2/latlong.dart';
import '../data/animal_data.dart';
import '../models/animal_model.dart';

/// Logika terkait peta: konstanta, pusat pulau, dan filter data.
class MapService {
  static const String tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String userAgent = 'com.example.bigprojectpab';

  static const LatLng indonesiaCenter = LatLng(-2.5, 118.0);
  static const double indonesiaZoom = 4.3;

  /// Titik tengah tiap pulau (untuk memusatkan peta saat filter pulau dipilih).
  static const Map<String, LatLng> islandCenters = {
    'Sumatra': LatLng(-0.5, 101.5),
    'Jawa': LatLng(-7.3, 110.0),
    'Kalimantan': LatLng(0.0, 114.0),
    'Sulawesi': LatLng(-2.0, 121.0),
    'Bali': LatLng(-8.4, 115.2),
    'Nusa Tenggara': LatLng(-8.7, 119.5),
    'Papua': LatLng(-4.0, 138.0),
  };

  static LatLng pointOf(Animal a) => LatLng(a.latitude, a.longitude);

  /// Terapkan filter pulau, kategori, dan status. Nilai null = semua.
  static List<Animal> filter(
      {String? pulau, String? kategori, ConservationStatus? status}) {
    return AnimalData.all.where((a) {
      if (pulau != null && a.pulau != pulau) return false;
      if (kategori != null && a.kategori != kategori) return false;
      if (status != null && a.statusKonservasi != status) return false;
      return true;
    }).toList();
  }

  static int countInIsland(String pulau) =>
      AnimalData.all.where((a) => a.pulau == pulau).length;
}
