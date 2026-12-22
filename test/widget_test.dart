import 'package:flutter_test/flutter_test.dart';
import 'package:mah_oc/models/character.dart';
import 'package:mah_oc/services/character_storage.dart';

void main() {
  test('Character completionPercent and deep search work accurately', () {
    final c = Character(
      id: 'test_1',
      name: 'Lyra Ashveil',
      speciesRace: 'Eclipse Elf',
      universeWorld: 'Neo-Aethelgard',
      traits: ['Resourceful'],
      abilities: [AbilityItem(name: 'Starlight Slash', type: 'Magic')],
    );

    expect(c.completionPercent, closeTo(0.4, 0.001));
    expect(c.matchesQuery('starlight'), isTrue);
    expect(c.matchesQuery('aethelgard'), isTrue);
    expect(c.matchesQuery('nonexistent'), isFalse);

    final md = CharacterStorage.exportToMarkdown(c);
    expect(md.contains('Lyra Ashveil'), isTrue);
    expect(md.contains('Starlight Slash'), isTrue);
  });
}
