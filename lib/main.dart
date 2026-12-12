import 'package:flutter/material.dart';
import 'models/animal_model.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'utils/app_theme.dart';
import 'widgets/bottom_navbar.dart';

void main() => runApp(const WildlifeMapApp());

class WildlifeMapApp extends StatelessWidget {
  const WildlifeMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WILDLIFE MAP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}

/// Kerangka utama: menyimpan tab aktif, satwa terpilih, dan fokus peta.
/// Dengan begitu Home, Peta, dan Detail saling terhubung.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  Animal? _selected; // satwa yang ditampilkan di tab Detail
  Animal? _mapFocus; // satwa yang dipusatkan di tab Peta
  int _focusToken = 0; // berubah setiap kali ada permintaan fokus baru

  void _openDetail(Animal a) => setState(() {
        _selected = a;
        _index = 2;
      });

  void _showOnMap(Animal a) => setState(() {
        _mapFocus = a;
        _focusToken++;
        _index = 1;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga state peta tetap hidup saat pindah tab.
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
              onOpenDetail: _openDetail,
              onOpenMap: () => setState(() => _index = 1)),
          MapScreen(
              focusAnimal: _mapFocus,
              focusToken: _focusToken,
              onOpenDetail: _openDetail),
          DetailScreen(
            animal: _selected,
            onSelect: _openDetail,
            onShowOnMap: _showOnMap,
            onClear: () => setState(() => _selected = null),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
