import 'package:flutter_test/flutter_test.dart';
import 'package:bigprojectpab/data/animal_data.dart';

void main() {
  test('Data satwa lengkap dan id unik', () {
    const animals = AnimalData.all;
    expect(animals.length, 8);
    expect(animals.map((a) => a.id).toSet().length, animals.length);
  });

  test('Koordinat satwa berada di wilayah Indonesia', () {
    for (final a in AnimalData.all) {
      expect(a.latitude, inInclusiveRange(-11, 6));
      expect(a.longitude, inInclusiveRange(95, 141));
    }
  });
}
