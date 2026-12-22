import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/character.dart';
import '../services/character_storage.dart';
import '../services/native_share.dart';
import '../theme/mah_oc_theme.dart';
import 'character_edit_screen.dart';

class CharacterDetailScreen extends StatefulWidget {
  final String characterId;

  const CharacterDetailScreen({super.key, required this.characterId});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  Character? _character;

  @override
  void initState() {
    super.initState();
    _loadCharacter();
  }

  void _loadCharacter() {
    final match = CharacterStorage.getCharacterById(widget.characterId);
    setState(() {
      _character = match ?? Character(id: widget.characterId, name: 'Unknown');
    });
  }

  void _copyMarkdown() {
    if (_character == null) return;
    final md = CharacterStorage.exportToMarkdown(_character!);
    Clipboard.setData(ClipboardData(text: md));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "${_character!.name}" markdown sheet to clipboard')),
    );
  }

  Future<void> _shareSheet() async {
    if (_character == null) return;
    final md = CharacterStorage.exportToMarkdown(_character!);
    await NativeShare.shareText(md, title: 'Share ${_character!.name}');
  }

  Color? _parseHex(String hex) {
    final clean = hex.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    } else if (clean.length == 8) {
      final val = int.tryParse(clean, radix: 16);
      if (val != null) return Color(val);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_character == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: MahOcTheme.crimson)),
      );
    }

    final c = _character!;
    final accent = Color(c.colorAccent);

    final hasProfile = [
      c.name, c.alias, c.age, c.genderPronouns, c.birthday,
      c.speciesRace, c.faction, c.occupation, c.alignment, c.voiceTheme,
    ].any((s) => s.trim().isNotEmpty);

    final hasAppearance = [
      c.height, c.weight, c.hair, c.eyes, c.skinTone,
      c.distinguishingFeatures, c.clothingStyle,
    ].any((s) => s.trim().isNotEmpty);

    final hasPersonality = c.traits.isNotEmpty ||
        [c.strengths, c.weaknesses, c.likes, c.dislikes, c.fears, c.philosophy]
            .any((s) => s.trim().isNotEmpty);

    final hasStory = [
      c.backstory, c.currentStatus, c.keyMilestones, c.goalsMotivation,
    ].any((s) => s.trim().isNotEmpty);

    final hasTrivia = c.quirks.isNotEmpty ||
        [c.hobbies, c.favoriteFood, c.secrets, c.miscellaneous]
            .any((s) => s.trim().isNotEmpty);

    final hasMeta = c.tags.isNotEmpty ||
        c.colorPalette.isNotEmpty ||
        [c.universeWorld, c.inspirations, c.creatorNotes]
            .any((s) => s.trim().isNotEmpty);

    return GestureDetector(
      // Tw1sT Standard: Right-to-Left swipe back gesture
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) < -400) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            c.name.isNotEmpty ? c.name : 'Character Sheet',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          actions: [
            IconButton(
              icon: Icon(
                c.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                color: c.isFavorite ? const Color(0xFFFFD600) : Colors.white70,
                size: 22,
              ),
              tooltip: 'Toggle Favorite',
              onPressed: () async {
                await CharacterStorage.toggleFavorite(c.id);
                _loadCharacter();
              },
            ),
            IconButton(
              icon: const Icon(Icons.copy_rounded, size: 19),
              tooltip: 'Copy Markdown',
              onPressed: _copyMarkdown,
            ),
            IconButton(
              icon: const Icon(Icons.share_rounded, size: 19),
              tooltip: 'Share Sheet',
              onPressed: _shareSheet,
            ),
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20, color: MahOcTheme.crimson),
              tooltip: 'Edit Sheet',
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CharacterEditScreen(character: c, isNew: false),
                  ),
                );
                if (result == true) _loadCharacter();
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            _buildHeroHeader(c, accent),
            const SizedBox(height: 18),

            if (hasProfile) ...[
              _buildCategoryCard(
                title: '1. Profile',
                icon: Icons.person_outline,
                accent: accent,
                children: [
                  _buildRow('Full Name', c.name),
                  _buildRow('Alias / Title', c.alias),
                  _buildRow('Age', c.age),
                  _buildRow('Gender / Pronouns', c.genderPronouns),
                  _buildRow('Birthday', c.birthday),
                  _buildRow('Species / Race', c.speciesRace),
                  _buildRow('Faction / Affiliation', c.faction),
                  _buildRow('Occupation', c.occupation),
                  _buildRow('Moral Alignment', c.alignment),
                  _buildRow('Theme Song / Voice', c.voiceTheme),
                ],
              ),
              const SizedBox(height: 14),
            ],

            if (hasAppearance) ...[
              _buildCategoryCard(
                title: '2. Appearance',
                icon: Icons.palette_outlined,
                accent: accent,
                children: [
                  _buildRow('Height', c.height),
                  _buildRow('Weight', c.weight),
                  _buildRow('Hair Style & Color', c.hair),
                  _buildRow('Eye Color', c.eyes),
                  _buildRow('Skin Tone', c.skinTone),
                  _buildRow('Distinguishing Marks', c.distinguishingFeatures),
                  _buildRow('Clothing Style', c.clothingStyle),
                ],
              ),
              const SizedBox(height: 14),
            ],

            if (hasPersonality) ...[
              _buildCategoryCard(
                title: '3. Personality',
                icon: Icons.psychology_outlined,
                accent: accent,
                children: [
                  if (c.traits.isNotEmpty) ...[
                    const Text('Personality Traits', style: TextStyle(color: MahOcTheme.textMuted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: c.traits
                          .map((t) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: accent.withValues(alpha: 0.4)),
                                ),
                                child: Text(t, style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.bold)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildRow('Strengths', c.strengths),
                  _buildRow('Flaws & Weaknesses', c.weaknesses),
                  _buildRow('Likes', c.likes),
                  _buildRow('Dislikes', c.dislikes),
                  _buildRow('Fears & Phobias', c.fears),
                  _buildRow('Personal Philosophy', c.philosophy),
                ],
              ),
              const SizedBox(height: 14),
            ],

            if (c.equipment.isNotEmpty) ...[
              _buildCategoryCard(
                title: '4. Equipment & Arsenal',
                icon: Icons.shield_outlined,
                accent: accent,
                children: c.equipment
                    .map((eq) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: MahOcTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(eq.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(eq.type, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                              if (eq.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(eq.description, style: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
                              ],
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
            ],

            if (c.skills.isNotEmpty) ...[
              _buildCategoryCard(
                title: '5. Skills & Proficiencies',
                icon: Icons.star_outline,
                accent: accent,
                children: c.skills
                    .map((sk) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(sk.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                                    if (sk.note.isNotEmpty)
                                      Text(sk.note, style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 11)),
                                  ],
                                ),
                              ),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < sk.rating ? Icons.star_rounded : Icons.star_border_rounded,
                                    color: accent,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
            ],

            if (c.abilities.isNotEmpty) ...[
              _buildCategoryCard(
                title: '6. Abilities & Powers',
                icon: Icons.auto_awesome_outlined,
                accent: accent,
                children: c.abilities
                    .map((ab) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: MahOcTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: accent.withValues(alpha: 0.22)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(ab.name, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 14)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(ab.type, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              if (ab.description.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(ab.description, style: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 12.5)),
                              ],
                              if (ab.limitation.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('Limitation: ${ab.limitation}', style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 11, fontStyle: FontStyle.italic)),
                              ],
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
            ],

            if (c.relationships.isNotEmpty) ...[
              _buildCategoryCard(
                title: '7. Relationships',
                icon: Icons.group_outlined,
                accent: accent,
                children: c.relationships
                    .map((rel) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: MahOcTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.person_pin_circle_outlined, size: 20, color: accent),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 8,
                                      children: [
                                        Text(rel.characterName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                        Text('• ${rel.relationType}', style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                    if (rel.notes.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(rel.notes, style: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 14),
            ],

            if (hasStory) ...[
              _buildCategoryCard(
                title: '8. Story & Biography',
                icon: Icons.menu_book_outlined,
                accent: accent,
                children: [
                  _buildStoryBlock('Backstory & Origins', c.backstory),
                  _buildStoryBlock('Current Status & Location', c.currentStatus),
                  _buildStoryBlock('Key Milestones', c.keyMilestones),
                  _buildStoryBlock('Goals & Motivations', c.goalsMotivation),
                ],
              ),
              const SizedBox(height: 14),
            ],

            if (hasTrivia) ...[
              _buildCategoryCard(
                title: '9. Trivia & Facts',
                icon: Icons.lightbulb_outline,
                accent: accent,
                children: [
                  if (c.quirks.isNotEmpty) _buildRow('Quirks & Habits', c.quirks.join(', ')),
                  _buildRow('Hobbies', c.hobbies),
                  _buildRow('Favorite Food & Drink', c.favoriteFood),
                  _buildRow('Secrets / Hidden Lore', c.secrets),
                  _buildRow('Miscellaneous', c.miscellaneous),
                ],
              ),
              const SizedBox(height: 14),
            ],

            if (hasMeta)
              _buildCategoryCard(
                title: '10. References & Metadata',
                icon: Icons.info_outline,
                accent: accent,
                children: [
                  _buildRow('Universe / World', c.universeWorld),
                  _buildRow('Inspirations', c.inspirations),
                  _buildRow('Creator Notes', c.creatorNotes),
                  if (c.colorPalette.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    const Text('Color Palette (tap to copy)', style: TextStyle(color: MahOcTheme.textMuted, fontSize: 11.5)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: c.colorPalette.map((hex) {
                        final col = _parseHex(hex) ?? Colors.grey;
                        return InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: hex));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Copied $hex')),
                            );
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: MahOcTheme.surfaceAlt,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: MahOcTheme.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: col,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white24),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  hex.toUpperCase(),
                                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (c.tags.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: c.tags
                          .map((t) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('#$t', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                              ))
                          .toList(),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(Character c, Color accent) {
    final pct = (c.completionPercent * 100).round();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MahOcTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.16),
                  border: Border.all(color: accent, width: 2),
                ),
                child: Center(
                  child: Text(
                    c.avatarEmoji.isNotEmpty ? c.avatarEmoji : '👤',
                    style: const TextStyle(fontSize: 34),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name.isNotEmpty ? c.name : 'Unnamed Character',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (c.alias.isNotEmpty)
                      Text(
                        c.alias,
                        style: TextStyle(
                          color: accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 5),
                    Text(
                      [
                        if (c.speciesRace.isNotEmpty) c.speciesRace,
                        if (c.universeWorld.isNotEmpty) c.universeWorld,
                      ].join(' • '),
                      style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: c.completionPercent,
                    minHeight: 5,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$pct% Complete',
                style: TextStyle(color: accent, fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required IconData icon,
    required Color accent,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MahOcTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MahOcTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accent),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const Divider(color: MahOcTheme.border, height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 126,
            child: Text(
              label,
              style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryBlock(String title, String content) {
    if (content.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45)),
        ],
      ),
    );
  }
}
