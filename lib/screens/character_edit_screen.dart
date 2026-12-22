import 'package:flutter/material.dart';
import '../models/character.dart';
import '../services/character_storage.dart';
import '../theme/mah_oc_theme.dart';

class CharacterEditScreen extends StatefulWidget {
  final Character character;
  final bool isNew;

  const CharacterEditScreen({
    super.key,
    required this.character,
    required this.isNew,
  });

  @override
  State<CharacterEditScreen> createState() => _CharacterEditScreenState();
}

class _CharacterEditScreenState extends State<CharacterEditScreen>
    with SingleTickerProviderStateMixin {
  late Character _c;
  late TabController _tabController;
  bool _hasChanges = false;

  // Controllers for 1. Profile
  late TextEditingController _nameCtrl;
  late TextEditingController _aliasCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _genderCtrl;
  late TextEditingController _bdayCtrl;
  late TextEditingController _speciesCtrl;
  late TextEditingController _factionCtrl;
  late TextEditingController _occupationCtrl;
  late TextEditingController _alignmentCtrl;
  late TextEditingController _voiceCtrl;

  // Controllers for 2. Appearance
  late TextEditingController _avatarCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _hairCtrl;
  late TextEditingController _eyesCtrl;
  late TextEditingController _skinToneCtrl;
  late TextEditingController _featuresCtrl;
  late TextEditingController _clothingCtrl;

  // Controllers for 3. Personality
  late TextEditingController _strengthsCtrl;
  late TextEditingController _weaknessesCtrl;
  late TextEditingController _likesCtrl;
  late TextEditingController _dislikesCtrl;
  late TextEditingController _fearsCtrl;
  late TextEditingController _philosophyCtrl;
  final TextEditingController _newTraitCtrl = TextEditingController();

  // Controllers for 8. Story
  late TextEditingController _backstoryCtrl;
  late TextEditingController _currentStatusCtrl;
  late TextEditingController _milestonesCtrl;
  late TextEditingController _goalsCtrl;

  // Controllers for 9. Trivia
  late TextEditingController _hobbiesCtrl;
  late TextEditingController _foodCtrl;
  late TextEditingController _secretsCtrl;
  late TextEditingController _miscCtrl;
  final TextEditingController _newQuirkCtrl = TextEditingController();

  // Controllers for 10. Metadata
  late TextEditingController _universeCtrl;
  late TextEditingController _inspirationsCtrl;
  late TextEditingController _notesCtrl;
  final TextEditingController _newTagCtrl = TextEditingController();
  final TextEditingController _newColorCtrl = TextEditingController();

  static const List<int> _accentColors = [
    0xFFFF1A2E, // Tw1sT Crimson
    0xFF00E5FF, // Cyber Cyan
    0xFF7C4DFF, // Royal Violet
    0xFFFFD600, // Solar Gold
    0xFF00E676, // Emerald
    0xFFFF6D00, // Sunset Orange
    0xFFF50057, // Neon Magenta
    0xFFF4F5F9, // Ghost White
  ];

  static const List<String> _quickEmojis = [
    '🗡️', '🦊', '👑', '🔥', '⚡', '🧙',
    '🦾', '🌌', '🎭', '🐺', '🌸', '💀',
    '🛡️', '🏹', '🪽', '🐉', '🌙', '💎',
  ];

  @override
  void initState() {
    super.initState();
    _c = Character.fromJson(widget.character.toJson());
    _tabController = TabController(length: 10, vsync: this);

    _nameCtrl = TextEditingController(text: _c.name);
    _aliasCtrl = TextEditingController(text: _c.alias);
    _ageCtrl = TextEditingController(text: _c.age);
    _genderCtrl = TextEditingController(text: _c.genderPronouns);
    _bdayCtrl = TextEditingController(text: _c.birthday);
    _speciesCtrl = TextEditingController(text: _c.speciesRace);
    _factionCtrl = TextEditingController(text: _c.faction);
    _occupationCtrl = TextEditingController(text: _c.occupation);
    _alignmentCtrl = TextEditingController(text: _c.alignment);
    _voiceCtrl = TextEditingController(text: _c.voiceTheme);

    _avatarCtrl = TextEditingController(text: _c.avatarEmoji);
    _heightCtrl = TextEditingController(text: _c.height);
    _weightCtrl = TextEditingController(text: _c.weight);
    _hairCtrl = TextEditingController(text: _c.hair);
    _eyesCtrl = TextEditingController(text: _c.eyes);
    _skinToneCtrl = TextEditingController(text: _c.skinTone);
    _featuresCtrl = TextEditingController(text: _c.distinguishingFeatures);
    _clothingCtrl = TextEditingController(text: _c.clothingStyle);

    _strengthsCtrl = TextEditingController(text: _c.strengths);
    _weaknessesCtrl = TextEditingController(text: _c.weaknesses);
    _likesCtrl = TextEditingController(text: _c.likes);
    _dislikesCtrl = TextEditingController(text: _c.dislikes);
    _fearsCtrl = TextEditingController(text: _c.fears);
    _philosophyCtrl = TextEditingController(text: _c.philosophy);

    _backstoryCtrl = TextEditingController(text: _c.backstory);
    _currentStatusCtrl = TextEditingController(text: _c.currentStatus);
    _milestonesCtrl = TextEditingController(text: _c.keyMilestones);
    _goalsCtrl = TextEditingController(text: _c.goalsMotivation);

    _hobbiesCtrl = TextEditingController(text: _c.hobbies);
    _foodCtrl = TextEditingController(text: _c.favoriteFood);
    _secretsCtrl = TextEditingController(text: _c.secrets);
    _miscCtrl = TextEditingController(text: _c.miscellaneous);

    _universeCtrl = TextEditingController(text: _c.universeWorld);
    _inspirationsCtrl = TextEditingController(text: _c.inspirations);
    _notesCtrl = TextEditingController(text: _c.creatorNotes);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [
      _nameCtrl, _aliasCtrl, _ageCtrl, _genderCtrl, _bdayCtrl, _speciesCtrl,
      _factionCtrl, _occupationCtrl, _alignmentCtrl, _voiceCtrl, _avatarCtrl,
      _heightCtrl, _weightCtrl, _hairCtrl, _eyesCtrl, _skinToneCtrl,
      _featuresCtrl, _clothingCtrl, _strengthsCtrl, _weaknessesCtrl,
      _likesCtrl, _dislikesCtrl, _fearsCtrl, _philosophyCtrl, _newTraitCtrl,
      _backstoryCtrl, _currentStatusCtrl, _milestonesCtrl, _goalsCtrl,
      _hobbiesCtrl, _foodCtrl, _secretsCtrl, _miscCtrl, _newQuirkCtrl,
      _universeCtrl, _inspirationsCtrl, _notesCtrl, _newTagCtrl, _newColorCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (!_hasChanges) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard Unsaved Changes?'),
        content: const Text('You have unsaved edits on this character sheet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: MahOcTheme.crimson),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least a character Name in Profile!'),
        ),
      );
      _tabController.animateTo(0);
      return;
    }

    _c.name = name;
    _c.alias = _aliasCtrl.text.trim();
    _c.age = _ageCtrl.text.trim();
    _c.genderPronouns = _genderCtrl.text.trim();
    _c.birthday = _bdayCtrl.text.trim();
    _c.speciesRace = _speciesCtrl.text.trim();
    _c.faction = _factionCtrl.text.trim();
    _c.occupation = _occupationCtrl.text.trim();
    _c.alignment = _alignmentCtrl.text.trim();
    _c.voiceTheme = _voiceCtrl.text.trim();

    _c.avatarEmoji = _avatarCtrl.text.trim().isNotEmpty ? _avatarCtrl.text.trim() : '👤';
    _c.height = _heightCtrl.text.trim();
    _c.weight = _weightCtrl.text.trim();
    _c.hair = _hairCtrl.text.trim();
    _c.eyes = _eyesCtrl.text.trim();
    _c.skinTone = _skinToneCtrl.text.trim();
    _c.distinguishingFeatures = _featuresCtrl.text.trim();
    _c.clothingStyle = _clothingCtrl.text.trim();

    _c.strengths = _strengthsCtrl.text.trim();
    _c.weaknesses = _weaknessesCtrl.text.trim();
    _c.likes = _likesCtrl.text.trim();
    _c.dislikes = _dislikesCtrl.text.trim();
    _c.fears = _fearsCtrl.text.trim();
    _c.philosophy = _philosophyCtrl.text.trim();

    _c.backstory = _backstoryCtrl.text.trim();
    _c.currentStatus = _currentStatusCtrl.text.trim();
    _c.keyMilestones = _milestonesCtrl.text.trim();
    _c.goalsMotivation = _goalsCtrl.text.trim();

    _c.hobbies = _hobbiesCtrl.text.trim();
    _c.favoriteFood = _foodCtrl.text.trim();
    _c.secrets = _secretsCtrl.text.trim();
    _c.miscellaneous = _miscCtrl.text.trim();

    _c.universeWorld = _universeCtrl.text.trim();
    _c.inspirations = _inspirationsCtrl.text.trim();
    _c.creatorNotes = _notesCtrl.text.trim();

    await CharacterStorage.saveCharacter(_c);
    _hasChanges = false;
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(_c.colorAccent);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard()) {
          navigator.pop(false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isNew ? 'New Character' : 'Edit ${_c.name}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          actions: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: accent),
              onPressed: _save,
              icon: const Icon(Icons.check, size: 19),
              label: const Text('SAVE', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: accent,
            labelColor: accent,
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            tabs: const [
              Tab(text: '1. Profile'),
              Tab(text: '2. Appearance'),
              Tab(text: '3. Personality'),
              Tab(text: '4. Equipment'),
              Tab(text: '5. Skills'),
              Tab(text: '6. Abilities'),
              Tab(text: '7. Relationships'),
              Tab(text: '8. Story'),
              Tab(text: '9. Trivia'),
              Tab(text: '10. Metadata'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildProfileTab(accent),
            _buildAppearanceTab(accent),
            _buildPersonalityTab(accent),
            _buildEquipmentTab(accent),
            _buildSkillsTab(accent),
            _buildAbilitiesTab(accent),
            _buildRelationshipsTab(accent),
            _buildStoryTab(),
            _buildTriviaTab(accent),
            _buildMetadataTab(accent),
          ],
        ),
      ),
    );
  }

  // --- 1. Profile Tab ---
  Widget _buildProfileTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Character Theme Accent', style: TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _accentColors.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final col = Color(_accentColors[i]);
              final isSel = _c.colorAccent == _accentColors[i];
              return GestureDetector(
                onTap: () => setState(() {
                  _c.colorAccent = _accentColors[i];
                  _hasChanges = true;
                }),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: col,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSel ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: isSel ? const Icon(Icons.check, size: 19, color: Colors.black) : null,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        _buildTextField(_nameCtrl, 'Full Character Name *', hint: 'e.g. Kaelen Vance'),
        _buildTextField(_aliasCtrl, 'Title / Alias', hint: 'e.g. The Eclipse Blade'),
        _buildTextField(_ageCtrl, 'Age', hint: 'e.g. 24, Immortal, Unknown'),
        _buildTextField(_genderCtrl, 'Gender & Pronouns', hint: 'e.g. Male (He/Him), Non-binary'),
        _buildTextField(_bdayCtrl, 'Birthday / Zodiac', hint: 'e.g. October 24 (Scorpio)'),
        _buildTextField(_speciesCtrl, 'Species / Race', hint: 'e.g. Shadow Elf, Human, Android'),
        _buildTextField(_factionCtrl, 'Faction / Affiliation', hint: 'e.g. Nocturne Guild, Rebels'),
        _buildTextField(_occupationCtrl, 'Occupation / Class', hint: 'e.g. Vanguard Scout, Mercenary'),
        _buildTextField(_alignmentCtrl, 'Moral Alignment', hint: 'e.g. Chaotic Good, Lawful Neutral'),
        _buildTextField(_voiceCtrl, 'Voice Claim / Theme Song', hint: 'e.g. Deep & calm, "Bury the Light"'),
      ],
    );
  }

  // --- 2. Appearance Tab ---
  Widget _buildAppearanceTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Quick Avatar Picker', style: TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickEmojis.map((em) {
            final sel = _avatarCtrl.text.trim() == em;
            return InkWell(
              onTap: () => setState(() {
                _avatarCtrl.text = em;
                _hasChanges = true;
              }),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sel ? accent.withValues(alpha: 0.2) : MahOcTheme.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sel ? accent : MahOcTheme.border),
                ),
                child: Text(em, style: const TextStyle(fontSize: 20)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        _buildTextField(_avatarCtrl, 'Custom Avatar Emoji / Icon', hint: 'e.g. 🗡️, 🦊, 🧙‍♂️, 👑'),
        _buildTextField(_heightCtrl, 'Height', hint: 'e.g. 5\'11" (180 cm)'),
        _buildTextField(_weightCtrl, 'Weight / Build', hint: 'e.g. 72 kg, Athletic, Slender'),
        _buildTextField(_hairCtrl, 'Hair Style & Color', hint: 'e.g. Ashen silver, messy swept back'),
        _buildTextField(_eyesCtrl, 'Eye Color & Shape', hint: 'e.g. Luminescent violet, piercing'),
        _buildTextField(_skinToneCtrl, 'Skin Tone / Complexion', hint: 'e.g. Pale ivory, sun-kissed, bronze'),
        _buildTextField(_featuresCtrl, 'Distinguishing Features', hint: 'e.g. Runic scar on forearm', maxLines: 2),
        _buildTextField(_clothingCtrl, 'Typical Clothing / Style', hint: 'e.g. Dark leather duster, tactical armor', maxLines: 3),
      ],
    );
  }

  // --- 3. Personality Tab ---
  Widget _buildPersonalityTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Personality Trait Tags', style: TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _c.traits
              .map((t) => Chip(
                    label: Text(t, style: const TextStyle(fontSize: 12)),
                    backgroundColor: accent.withValues(alpha: 0.16),
                    labelStyle: TextStyle(color: accent, fontWeight: FontWeight.bold),
                    deleteIcon: const Icon(Icons.close, size: 15),
                    onDeleted: () => setState(() {
                      _c.traits.remove(t);
                      _hasChanges = true;
                    }),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildTextField(_newTraitCtrl, 'Add Trait', hint: 'e.g. Stoic, Loyal, Witty'),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.add_circle, color: accent, size: 30),
              onPressed: () {
                final text = _newTraitCtrl.text.trim();
                if (text.isNotEmpty && !_c.traits.contains(text)) {
                  setState(() {
                    _c.traits.add(text);
                    _newTraitCtrl.clear();
                    _hasChanges = true;
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildTextField(_strengthsCtrl, 'Strengths', hint: 'e.g. High situational awareness', maxLines: 2),
        _buildTextField(_weaknessesCtrl, 'Flaws & Weaknesses', hint: 'e.g. Overprotective, bad temper', maxLines: 2),
        _buildTextField(_likesCtrl, 'Likes', hint: 'e.g. Rainy days, bitter tea'),
        _buildTextField(_dislikesCtrl, 'Dislikes', hint: 'e.g. Arrogant nobles, loud noises'),
        _buildTextField(_fearsCtrl, 'Fears & Phobias', hint: 'e.g. Losing loved ones'),
        _buildTextField(_philosophyCtrl, 'Personal Philosophy / Quote', hint: 'e.g. "A blade has no master..."', maxLines: 2),
      ],
    );
  }

  // --- 4. Equipment Tab ---
  Widget _buildEquipmentTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Weapons, Armor & Items', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
            TextButton.icon(
              icon: Icon(Icons.add, size: 18, color: accent),
              label: Text('ADD GEAR', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
              onPressed: () => _showEquipmentDialog(accent),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_c.equipment.isEmpty)
          const Text('No equipment added yet. Tap "ADD GEAR" to list weapons and items.', style: TextStyle(color: MahOcTheme.textMuted, fontSize: 13))
        else
          ..._c.equipment.map((eq) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: MahOcTheme.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MahOcTheme.border),
                ),
                child: ListTile(
                  onTap: () => _showEquipmentDialog(accent, existing: eq),
                  title: Row(
                    children: [
                      Expanded(child: Text(eq.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                        child: Text(eq.type, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  subtitle: eq.description.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(eq.description, style: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
                        )
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 19),
                    onPressed: () => setState(() {
                      _c.equipment.remove(eq);
                      _hasChanges = true;
                    }),
                  ),
                ),
              )),
      ],
    );
  }

  // --- 5. Skills Tab ---
  Widget _buildSkillsTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Proficiencies (1–5★)', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
            TextButton.icon(
              icon: Icon(Icons.add, size: 18, color: accent),
              label: Text('ADD SKILL', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
              onPressed: () => _showSkillDialog(accent),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_c.skills.isEmpty)
          const Text('No skills added yet. Tap "ADD SKILL" to rate abilities.', style: TextStyle(color: MahOcTheme.textMuted, fontSize: 13))
        else
          ..._c.skills.map((sk) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: MahOcTheme.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MahOcTheme.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _showSkillDialog(accent, existing: sk),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sk.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            if (sk.note.isNotEmpty)
                              Text(sk.note, style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(
                        5,
                        (i) => GestureDetector(
                          onTap: () => setState(() {
                            sk.rating = i + 1;
                            _hasChanges = true;
                          }),
                          child: Icon(
                            i < sk.rating ? Icons.star_rounded : Icons.star_border_rounded,
                            color: accent,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 18),
                      onPressed: () => setState(() {
                        _c.skills.remove(sk);
                        _hasChanges = true;
                      }),
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  // --- 6. Abilities Tab ---
  Widget _buildAbilitiesTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Superpowers & Magic', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
            TextButton.icon(
              icon: Icon(Icons.add, size: 18, color: accent),
              label: Text('ADD POWER', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
              onPressed: () => _showAbilityDialog(accent),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_c.abilities.isEmpty)
          const Text('No abilities listed. Tap "ADD POWER" to add spells or skills.', style: TextStyle(color: MahOcTheme.textMuted, fontSize: 13))
        else
          ..._c.abilities.map((ab) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: MahOcTheme.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.25)),
                ),
                child: ListTile(
                  onTap: () => _showAbilityDialog(accent, existing: ab),
                  title: Row(
                    children: [
                      Expanded(child: Text(ab.name, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 14))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                        child: Text(ab.type, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ab.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(ab.description, style: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
                      ],
                      if (ab.limitation.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text('Limitation: ${ab.limitation}', style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 11, fontStyle: FontStyle.italic)),
                      ],
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 18),
                    onPressed: () => setState(() {
                      _c.abilities.remove(ab);
                      _hasChanges = true;
                    }),
                  ),
                ),
              )),
      ],
    );
  }

  // --- 7. Relationships Tab ---
  Widget _buildRelationshipsTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Character Connections', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
            TextButton.icon(
              icon: Icon(Icons.add, size: 18, color: accent),
              label: Text('ADD RELATION', style: TextStyle(color: accent, fontWeight: FontWeight.bold)),
              onPressed: () => _showRelationshipDialog(accent),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_c.relationships.isEmpty)
          const Text('No relationships added yet. Connect your OC to allies, rivals, or family.', style: TextStyle(color: MahOcTheme.textMuted, fontSize: 13))
        else
          ..._c.relationships.map((rel) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: MahOcTheme.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MahOcTheme.border),
                ),
                child: ListTile(
                  onTap: () => _showRelationshipDialog(accent, existing: rel),
                  title: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(rel.characterName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('• ${rel.relationType}', style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  subtitle: rel.notes.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(rel.notes, style: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
                        )
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 18),
                    onPressed: () => setState(() {
                      _c.relationships.remove(rel);
                      _hasChanges = true;
                    }),
                  ),
                ),
              )),
      ],
    );
  }

  // --- 8. Story Tab ---
  Widget _buildStoryTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTextField(_backstoryCtrl, 'Backstory & Origins', hint: 'Where they came from, defining events...', maxLines: 5),
        _buildTextField(_currentStatusCtrl, 'Current Situation & Location', hint: 'What are they doing right now?', maxLines: 3),
        _buildTextField(_milestonesCtrl, 'Key Life Milestones', hint: 'Turning points or achievements...', maxLines: 3),
        _buildTextField(_goalsCtrl, 'Goals & Motivations', hint: 'What drives them forward?', maxLines: 3),
      ],
    );
  }

  // --- 9. Trivia Tab ---
  Widget _buildTriviaTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Quirks & Habits', style: TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _c.quirks
              .map((q) => Chip(
                    label: Text(q, style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.white12,
                    deleteIcon: const Icon(Icons.close, size: 15),
                    onDeleted: () => setState(() {
                      _c.quirks.remove(q);
                      _hasChanges = true;
                    }),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildTextField(_newQuirkCtrl, 'Add Quirk', hint: 'e.g. Always twirls coins'),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.add_circle, color: accent, size: 30),
              onPressed: () {
                final text = _newQuirkCtrl.text.trim();
                if (text.isNotEmpty && !_c.quirks.contains(text)) {
                  setState(() {
                    _c.quirks.add(text);
                    _newQuirkCtrl.clear();
                    _hasChanges = true;
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildTextField(_hobbiesCtrl, 'Hobbies', hint: 'e.g. Carving figurines, stargazing'),
        _buildTextField(_foodCtrl, 'Favorite Food & Drinks', hint: 'e.g. Spicy ramen, black tea'),
        _buildTextField(_secretsCtrl, 'Secrets & Hidden Lore', hint: 'Things only the creator knows...', maxLines: 3),
        _buildTextField(_miscCtrl, 'Miscellaneous Trivia', hint: 'Any fun random facts...', maxLines: 3),
      ],
    );
  }

  // --- 10. Metadata Tab ---
  Widget _buildMetadataTab(Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTextField(_universeCtrl, 'Universe / World / Lore Setting', hint: 'e.g. Aethelgard, Cyberpunk Tokyo'),
        _buildTextField(_inspirationsCtrl, 'Inspirations', hint: 'e.g. Dante from DMC, Spike Spiegel'),
        _buildTextField(_notesCtrl, 'Creator Notes', hint: 'Design intent, voice ideas, revision notes...', maxLines: 4),

        const SizedBox(height: 10),
        const Text('Color Palette Swatches (Hex)', style: TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _c.colorPalette.map((hex) {
            final clean = hex.replaceFirst('#', '');
            final parsed = clean.length == 6 ? int.tryParse('FF$clean', radix: 16) : null;
            return Chip(
              avatar: CircleAvatar(backgroundColor: parsed != null ? Color(parsed) : Colors.grey),
              label: Text(hex.toUpperCase(), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
              backgroundColor: MahOcTheme.surfaceAlt,
              deleteIcon: const Icon(Icons.close, size: 15),
              onDeleted: () => setState(() {
                _c.colorPalette.remove(hex);
                _hasChanges = true;
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildTextField(_newColorCtrl, 'Add Hex Color', hint: 'e.g. #FF1A2E'),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.add_circle, color: accent, size: 30),
              onPressed: () {
                var text = _newColorCtrl.text.trim().toUpperCase();
                if (text.isEmpty) return;
                if (!text.startsWith('#')) text = '#$text';
                if (!_c.colorPalette.contains(text)) {
                  setState(() {
                    _c.colorPalette.add(text);
                    _newColorCtrl.clear();
                    _hasChanges = true;
                  });
                }
              },
            ),
          ],
        ),

        const SizedBox(height: 12),
        const Text('Search Tags', style: TextStyle(color: MahOcTheme.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _c.tags
              .map((t) => Chip(
                    label: Text('#$t', style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.white12,
                    deleteIcon: const Icon(Icons.close, size: 15),
                    onDeleted: () => setState(() {
                      _c.tags.remove(t);
                      _hasChanges = true;
                    }),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildTextField(_newTagCtrl, 'Add Tag', hint: 'e.g. SciFi, Villain, Mage'),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.add_circle, color: accent, size: 30),
              onPressed: () {
                final text = _newTagCtrl.text.trim().replaceAll('#', '');
                if (text.isNotEmpty && !_c.tags.contains(text)) {
                  setState(() {
                    _c.tags.add(text);
                    _newTagCtrl.clear();
                    _hasChanges = true;
                  });
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, {String? hint, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        onChanged: (_) => _hasChanges = true,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: MahOcTheme.textSecondary, fontSize: 13),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
          filled: true,
          fillColor: MahOcTheme.surfaceAlt,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MahOcTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MahOcTheme.border),
          ),
        ),
      ),
    );
  }

  Future<void> _showEquipmentDialog(Color accent, {EquipmentItem? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final typeCtrl = TextEditingController(text: existing?.type ?? 'Weapon');
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Equipment' : 'Edit Equipment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(nameCtrl, 'Item Name *', hint: 'e.g. Nightfang Daggers'),
            _buildTextField(typeCtrl, 'Type', hint: 'Weapon, Armor, Artifact'),
            _buildTextField(descCtrl, 'Description', maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() {
        if (existing != null) {
          existing.name = nameCtrl.text.trim();
          existing.type = typeCtrl.text.trim().isEmpty ? 'Gear' : typeCtrl.text.trim();
          existing.description = descCtrl.text.trim();
        } else {
          _c.equipment.add(EquipmentItem(
            name: nameCtrl.text.trim(),
            type: typeCtrl.text.trim().isEmpty ? 'Gear' : typeCtrl.text.trim(),
            description: descCtrl.text.trim(),
          ));
        }
        _hasChanges = true;
      });
    }
    nameCtrl.dispose();
    typeCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _showSkillDialog(Color accent, {SkillItem? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    int rating = existing?.rating ?? 3;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: Text(existing == null ? 'Add Skill' : 'Edit Skill'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameCtrl, 'Skill Name *', hint: 'e.g. Stealth Infiltration'),
              _buildTextField(noteCtrl, 'Note', hint: 'e.g. Master tier'),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    icon: Icon(
                      i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: accent,
                    ),
                    onPressed: () => setModal(() => rating = i + 1),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() {
        if (existing != null) {
          existing.name = nameCtrl.text.trim();
          existing.note = noteCtrl.text.trim();
          existing.rating = rating;
        } else {
          _c.skills.add(SkillItem(
            name: nameCtrl.text.trim(),
            note: noteCtrl.text.trim(),
            rating: rating,
          ));
        }
        _hasChanges = true;
      });
    }
    nameCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _showAbilityDialog(Color accent, {AbilityItem? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final typeCtrl = TextEditingController(text: existing?.type ?? 'Power');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final limCtrl = TextEditingController(text: existing?.limitation ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Ability / Power' : 'Edit Ability / Power'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nameCtrl, 'Ability Name *', hint: 'e.g. Umbral Step'),
              _buildTextField(typeCtrl, 'Type', hint: 'Magic, Passive, Ultimate'),
              _buildTextField(descCtrl, 'Description', maxLines: 2),
              _buildTextField(limCtrl, 'Cost / Limitation', hint: 'e.g. Mana drain, cooldown'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() {
        if (existing != null) {
          existing.name = nameCtrl.text.trim();
          existing.type = typeCtrl.text.trim().isEmpty ? 'Power' : typeCtrl.text.trim();
          existing.description = descCtrl.text.trim();
          existing.limitation = limCtrl.text.trim();
        } else {
          _c.abilities.add(AbilityItem(
            name: nameCtrl.text.trim(),
            type: typeCtrl.text.trim().isEmpty ? 'Power' : typeCtrl.text.trim(),
            description: descCtrl.text.trim(),
            limitation: limCtrl.text.trim(),
          ));
        }
        _hasChanges = true;
      });
    }
    nameCtrl.dispose();
    typeCtrl.dispose();
    descCtrl.dispose();
    limCtrl.dispose();
  }

  Future<void> _showRelationshipDialog(Color accent, {RelationshipItem? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.characterName ?? '');
    final typeCtrl = TextEditingController(text: existing?.relationType ?? 'Ally');
    final noteCtrl = TextEditingController(text: existing?.notes ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Relationship' : 'Edit Relationship'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(nameCtrl, 'Character Name *', hint: 'e.g. Valerie Crow'),
            _buildTextField(typeCtrl, 'Relation Type', hint: 'Ally, Rival, Mentor, Enemy'),
            _buildTextField(noteCtrl, 'Notes', maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() {
        if (existing != null) {
          existing.characterName = nameCtrl.text.trim();
          existing.relationType = typeCtrl.text.trim().isEmpty ? 'Ally' : typeCtrl.text.trim();
          existing.notes = noteCtrl.text.trim();
        } else {
          _c.relationships.add(RelationshipItem(
            characterName: nameCtrl.text.trim(),
            relationType: typeCtrl.text.trim().isEmpty ? 'Ally' : typeCtrl.text.trim(),
            notes: noteCtrl.text.trim(),
          ));
        }
        _hasChanges = true;
      });
    }
    nameCtrl.dispose();
    typeCtrl.dispose();
    noteCtrl.dispose();
  }
}
