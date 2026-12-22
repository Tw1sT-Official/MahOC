import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/character.dart';

class CharacterStorage {
  static const String _keyCharacters = 'mah_oc_characters_json_v1';
  static SharedPreferences? _prefs;
  static List<Character>? _cache;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadCache();
    if (_cache!.isEmpty) {
      await saveCharacter(_createDemoCharacter());
    }
  }

  static void _loadCache() {
    final rawList = _prefs?.getStringList(_keyCharacters) ?? [];
    final characters = <Character>[];
    for (final raw in rawList) {
      try {
        final Map<String, dynamic> json = jsonDecode(raw);
        characters.add(Character.fromJson(json));
      } catch (_) {}
    }
    _sortInPlace(characters);
    _cache = characters;
  }

  static void _sortInPlace(List<Character> list) {
    list.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  static List<Character> getAllCharacters() {
    if (_cache == null) _loadCache();
    return List<Character>.from(_cache!);
  }

  static Character? getCharacterById(String id) {
    if (_cache == null) _loadCache();
    for (final c in _cache!) {
      if (c.id == id) return c;
    }
    return null;
  }

  static Future<void> saveCharacter(Character character) async {
    if (_cache == null) _loadCache();
    character.updatedAt = DateTime.now();
    final index = _cache!.indexWhere((c) => c.id == character.id);
    if (index >= 0) {
      _cache![index] = character;
    } else {
      _cache!.insert(0, character);
    }
    _sortInPlace(_cache!);
    await _persistCache();
  }

  static Future<void> toggleFavorite(String id) async {
    if (_cache == null) _loadCache();
    final idx = _cache!.indexWhere((c) => c.id == id);
    if (idx < 0) return;
    _cache![idx].isFavorite = !_cache![idx].isFavorite;
    _sortInPlace(_cache!);
    await _persistCache();
  }

  static Future<void> deleteCharacter(String id) async {
    if (_cache == null) _loadCache();
    _cache!.removeWhere((c) => c.id == id);
    await _persistCache();
  }

  static Future<Character> duplicateCharacter(Character character) async {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final duplicate = Character.fromJson(character.toJson())
      ..id = newId
      ..name = '${character.name} (Copy)'
      ..isFavorite = false
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
    await saveCharacter(duplicate);
    return duplicate;
  }

  static Future<void> _persistCache() async {
    final rawList = (_cache ?? const <Character>[])
        .map((c) => jsonEncode(c.toJson()))
        .toList();
    await _prefs?.setStringList(_keyCharacters, rawList);
  }

  /// Export entire OC roster as formatted JSON for backup/transfer.
  static String exportAllToJson() {
    final list = getAllCharacters().map((c) => c.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Mah OC',
      'version': '1.1',
      'exportedAt': DateTime.now().toIso8601String(),
      'characters': list,
    });
  }

  /// Import single character JSON or full roster backup JSON. Returns count imported.
  static Future<int> importFromJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    final toImport = <Character>[];
    if (decoded is Map<String, dynamic>) {
      if (decoded['characters'] is List) {
        for (final item in decoded['characters'] as List) {
          if (item is Map<String, dynamic>) {
            toImport.add(Character.fromJson(item));
          }
        }
      } else if (decoded.containsKey('name')) {
        toImport.add(Character.fromJson(decoded));
      }
    } else if (decoded is List) {
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          toImport.add(Character.fromJson(item));
        }
      }
    }

    if (toImport.isEmpty) {
      throw const FormatException('No valid character data found in JSON.');
    }

    for (final c in toImport) {
      await saveCharacter(c);
    }
    return toImport.length;
  }

  static String exportRosterToMarkdown() {
    final list = getAllCharacters();
    final buf = StringBuffer();
    buf.writeln('# Mah OC — Character Roster (${list.length})');
    buf.writeln('');
    for (final c in list) {
      buf.writeln('---');
      buf.writeln('');
      buf.writeln(exportToMarkdown(c));
    }
    return buf.toString();
  }

  // --- Export Sheet to Formatted Markdown ---
  static String exportToMarkdown(Character c) {
    final buf = StringBuffer();
    buf.writeln('# ${c.avatarEmoji} ${c.name.isNotEmpty ? c.name : "Unnamed Character"}');
    if (c.alias.isNotEmpty) buf.writeln('*AKA: ${c.alias}*');
    buf.writeln('');

    // 1. Profile
    buf.writeln('## 1. Profile');
    if (c.age.isNotEmpty) buf.writeln('- **Age**: ${c.age}');
    if (c.genderPronouns.isNotEmpty) buf.writeln('- **Gender/Pronouns**: ${c.genderPronouns}');
    if (c.birthday.isNotEmpty) buf.writeln('- **Birthday**: ${c.birthday}');
    if (c.speciesRace.isNotEmpty) buf.writeln('- **Species/Race**: ${c.speciesRace}');
    if (c.faction.isNotEmpty) buf.writeln('- **Faction/Affiliation**: ${c.faction}');
    if (c.occupation.isNotEmpty) buf.writeln('- **Occupation**: ${c.occupation}');
    if (c.alignment.isNotEmpty) buf.writeln('- **Alignment**: ${c.alignment}');
    if (c.voiceTheme.isNotEmpty) buf.writeln('- **Voice/Theme**: ${c.voiceTheme}');
    buf.writeln('');

    // 2. Appearance
    buf.writeln('## 2. Appearance');
    if (c.height.isNotEmpty) buf.writeln('- **Height**: ${c.height}');
    if (c.weight.isNotEmpty) buf.writeln('- **Weight**: ${c.weight}');
    if (c.hair.isNotEmpty) buf.writeln('- **Hair**: ${c.hair}');
    if (c.eyes.isNotEmpty) buf.writeln('- **Eyes**: ${c.eyes}');
    if (c.skinTone.isNotEmpty) buf.writeln('- **Skin Tone**: ${c.skinTone}');
    if (c.distinguishingFeatures.isNotEmpty) buf.writeln('- **Distinguishing Marks**: ${c.distinguishingFeatures}');
    if (c.clothingStyle.isNotEmpty) buf.writeln('- **Clothing Style**: ${c.clothingStyle}');
    buf.writeln('');

    // 3. Personality
    buf.writeln('## 3. Personality');
    if (c.traits.isNotEmpty) buf.writeln('- **Traits**: ${c.traits.join(", ")}');
    if (c.strengths.isNotEmpty) buf.writeln('- **Strengths**: ${c.strengths}');
    if (c.weaknesses.isNotEmpty) buf.writeln('- **Weaknesses**: ${c.weaknesses}');
    if (c.likes.isNotEmpty) buf.writeln('- **Likes**: ${c.likes}');
    if (c.dislikes.isNotEmpty) buf.writeln('- **Dislikes**: ${c.dislikes}');
    if (c.fears.isNotEmpty) buf.writeln('- **Fears**: ${c.fears}');
    if (c.philosophy.isNotEmpty) buf.writeln('- **Philosophy/Motto**: "${c.philosophy}"');
    buf.writeln('');

    // 4. Equipment
    if (c.equipment.isNotEmpty) {
      buf.writeln('## 4. Equipment');
      for (final eq in c.equipment) {
        buf.writeln('- **${eq.name}** (${eq.type}): ${eq.description}');
      }
      buf.writeln('');
    }

    // 5. Skills
    if (c.skills.isNotEmpty) {
      buf.writeln('## 5. Skills');
      for (final sk in c.skills) {
        final stars = '★' * sk.rating + '☆' * (5 - sk.rating);
        buf.writeln('- **${sk.name}** [$stars]: ${sk.note}');
      }
      buf.writeln('');
    }

    // 6. Abilities
    if (c.abilities.isNotEmpty) {
      buf.writeln('## 6. Abilities & Powers');
      for (final ab in c.abilities) {
        buf.writeln('### ${ab.name} (${ab.type})');
        if (ab.description.isNotEmpty) buf.writeln(ab.description);
        if (ab.limitation.isNotEmpty) buf.writeln('*Cost/Limitation*: ${ab.limitation}');
        buf.writeln('');
      }
    }

    // 7. Relationships
    if (c.relationships.isNotEmpty) {
      buf.writeln('## 7. Relationships');
      for (final rel in c.relationships) {
        buf.writeln('- **${rel.characterName}** [${rel.relationType}]: ${rel.notes}');
      }
      buf.writeln('');
    }

    // 8. Story
    buf.writeln('## 8. Story');
    if (c.backstory.isNotEmpty) {
      buf.writeln('### Backstory');
      buf.writeln(c.backstory);
      buf.writeln('');
    }
    if (c.currentStatus.isNotEmpty) {
      buf.writeln('### Current Situation');
      buf.writeln(c.currentStatus);
      buf.writeln('');
    }
    if (c.keyMilestones.isNotEmpty) {
      buf.writeln('### Key Milestones');
      buf.writeln(c.keyMilestones);
      buf.writeln('');
    }
    if (c.goalsMotivation.isNotEmpty) {
      buf.writeln('### Goals & Motivations');
      buf.writeln(c.goalsMotivation);
      buf.writeln('');
    }

    // 9. Trivia
    buf.writeln('## 9. Trivia');
    if (c.quirks.isNotEmpty) buf.writeln('- **Quirks/Habits**: ${c.quirks.join(", ")}');
    if (c.hobbies.isNotEmpty) buf.writeln('- **Hobbies**: ${c.hobbies}');
    if (c.favoriteFood.isNotEmpty) buf.writeln('- **Favorite Food**: ${c.favoriteFood}');
    if (c.secrets.isNotEmpty) buf.writeln('- **Secrets**: ${c.secrets}');
    if (c.miscellaneous.isNotEmpty) buf.writeln('- **Misc**: ${c.miscellaneous}');
    buf.writeln('');

    // 10. Metadata
    buf.writeln('## 10. References & Metadata');
    if (c.universeWorld.isNotEmpty) buf.writeln('- **Universe/World**: ${c.universeWorld}');
    if (c.inspirations.isNotEmpty) buf.writeln('- **Inspirations**: ${c.inspirations}');
    if (c.colorPalette.isNotEmpty) buf.writeln('- **Palette**: ${c.colorPalette.join(", ")}');
    if (c.tags.isNotEmpty) buf.writeln('- **Tags**: ${c.tags.map((t) => "#$t").join(" ")}');
    if (c.creatorNotes.isNotEmpty) buf.writeln('- **Creator Notes**: ${c.creatorNotes}');

    return buf.toString();
  }

  /// Generates a fun random OC starter prompt so creators never hit blank-page block.
  static Character createRandomSpark() {
    final rng = Random();
    const names = ['Sora Kurogane', 'Lyra Ashveil', 'Dante Solis', 'Nyx Calder', 'Renji Takahashi', 'Vespera Vale'];
    const aliases = ['The Crimson Phantom', 'Starbreaker', 'Ashwalker', 'Hollow Sovereign', 'Neon Ronin', 'Echo Weaver'];
    const emojis = ['🗡️', '🦊', '🔥', '⚡', '👑', '🌌', '🎭', '🦾'];
    const species = ['Cyber-Human', 'Eclipse Elf', 'Astral Kitsune', 'Void Touched', 'Clockwork Automaton', 'Draconic Hybrid'];
    const classes = ['Rift Hunter', 'Chrono Alchemist', 'Shadow Tactician', 'Relic Courier', 'Soul Forger', 'Sky Corsair'];
    const alignments = ['Chaotic Good', 'True Neutral', 'Lawful Rebel', 'Neutral Good', 'Chaotic Neutral'];
    const worlds = ['Neo-Aethelgard', 'Shattered Horizon', 'Crimson Eclipse', 'Obsidian Citadel'];
    const accents = [0xFFFF1A2E, 0xFF00E5FF, 0xFF7C4DFF, 0xFFFFD600, 0xFF00E676, 0xFFFF6D00];

    final accent = accents[rng.nextInt(accents.length)];
    final hex = '#${(accent & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

    return Character(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: names[rng.nextInt(names.length)],
      alias: aliases[rng.nextInt(aliases.length)],
      avatarEmoji: emojis[rng.nextInt(emojis.length)],
      colorAccent: accent,
      age: '${18 + rng.nextInt(14)}',
      speciesRace: species[rng.nextInt(species.length)],
      occupation: classes[rng.nextInt(classes.length)],
      alignment: alignments[rng.nextInt(alignments.length)],
      traits: ['Resourceful', 'Witty', 'Determined'],
      universeWorld: worlds[rng.nextInt(worlds.length)],
      colorPalette: [hex, '#0A0A0E', '#1E1E2E', '#F4F5F9'],
      tags: ['OC', 'Spark'],
    );
  }

  // Sample starter demo character so app never feels empty on first boot
  static Character _createDemoCharacter() {
    return Character(
      id: 'demo_1',
      name: 'Kaelen Vance',
      alias: 'The Eclipse Blade',
      avatarEmoji: '🗡️',
      colorAccent: 0xFFFF1A2E,
      isFavorite: true,
      // 1. Profile
      age: '24',
      genderPronouns: 'Male (He/Him)',
      birthday: 'October 24',
      speciesRace: 'Shadow Elf / Human Hybrid',
      faction: 'Nocturne Mercenary Guild',
      occupation: 'Vanguard Scout',
      alignment: 'Chaotic Good',
      voiceTheme: 'Deep, calm with a wry undertone',
      // 2. Appearance
      height: '5\'11" (180 cm)',
      weight: '72 kg',
      hair: 'Ashen silver, swept back with stray strands',
      eyes: 'Luminescent violet',
      skinTone: 'Pale ivory',
      distinguishingFeatures: 'Geometric runic scar along right forearm',
      clothingStyle: 'Dark leather duster, reinforced titanium vambraces',
      // 3. Personality
      traits: ['Analytical', 'Stoic', 'Dry Humor', 'Protective'],
      strengths: 'Razor sharp situational awareness, unmatched reflexes',
      weaknesses: 'Reluctant to ask for help, prone to insomnia',
      likes: 'Quiet rain, black tea, sharpening blades',
      dislikes: 'Corrupt nobles, overly bright daylight',
      fears: 'Losing control of the shadow rift within',
      philosophy: 'A blade has no master but the choice to strike or sheathe.',
      // 4. Equipment
      equipment: [
        EquipmentItem(
          name: 'Nightfang Twin Daggers',
          type: 'Weapon',
          description: 'Forged from fallen meteoric iron, blades whisper in the dark.',
        ),
        EquipmentItem(
          name: 'Cloak of Shifting Veils',
          type: 'Armor',
          description: 'Blends into ambient shadows when standing motionless.',
        ),
      ],
      // 5. Skills
      skills: [
        SkillItem(name: 'Twin-Blade Dual Wield', rating: 5, note: 'Master tier combatant'),
        SkillItem(name: 'Stealth Infiltration', rating: 4, note: 'Silent step'),
        SkillItem(name: 'Tracking & Scouting', rating: 4, note: 'High survival instinct'),
        SkillItem(name: 'Diplomacy', rating: 2, note: 'Prefers silence over negotiation'),
      ],
      // 6. Abilities
      abilities: [
        AbilityItem(
          name: 'Umbral Step',
          type: 'Shadow Magic',
          description: 'Short-range teleport between any two connected shadows within 15 meters.',
          limitation: 'Causes slight eye strain and mana fatigue with rapid consecutive use.',
        ),
        AbilityItem(
          name: 'Eclipse Blade Edge',
          type: 'Passive',
          description: 'Blades coat in void frost, slowing enemy movements upon strike.',
          limitation: 'Requires remaining in combat focus.',
        ),
      ],
      // 7. Relationships
      relationships: [
        RelationshipItem(
          characterName: 'Captain Robert Reed',
          relationType: 'Mentor / Father Figure',
          notes: 'Took Kaelen off the streets and trained him in the Nocturne Guild.',
        ),
        RelationshipItem(
          characterName: 'Valerie Crow',
          relationType: 'Rival / Reluctant Ally',
          notes: 'Constant competition over high-bounty scouting contracts.',
        ),
      ],
      // 8. Story
      backstory:
          'Born on the fringe borders where the mortal realm collides with the Umbral Veil, Kaelen was left on the doorstep of the Nocturne Guild after an ethereal incident took his home.',
      currentStatus: 'Currently tracking reports of abnormal Void Rifts near the capital citadel.',
      goalsMotivation: 'Discover the origin of his runic marks and protect his guild brothers.',
      // 9. Trivia
      quirks: ['Always sits facing the tavern door', 'Twirls coins when thinking'],
      hobbies: 'Carving miniature figurines from driftwood',
      favoriteFood: 'Smoked venison and bitter herbal tea',
      secrets: 'Secretly loves romance novellas under his tactical gear',
      // 10. Metadata
      universeWorld: 'Aethelgard: The Broken Spires',
      inspirations: 'Geralt of Rivia meets Dishonored Corvo',
      tags: ['Fantasy', 'Rogue', 'ShadowElf', 'AntiHero'],
      colorPalette: ['#FF1A2E', '#1A1A2E', '#6C5CE7', '#E0E0E0'],
    );
  }
}
