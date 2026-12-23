import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/character.dart';
import '../services/character_storage.dart';
import '../services/native_share.dart';
import '../theme/mah_oc_theme.dart';
import '../widgets/twist_sidebar.dart';
import 'character_detail_screen.dart';
import 'character_edit_screen.dart';

enum _RosterSort { recent, nameAz, completion }

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key});

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  static const String _versionLabel = 'v1.1.1';

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchCtrl = TextEditingController();

  List<Character> _characters = [];
  String _searchQuery = '';
  String _selectedUniverse = 'All';
  bool _favoritesOnly = false;
  _RosterSort _sort = _RosterSort.recent;

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _loadCharacters() {
    setState(() {
      _characters = CharacterStorage.getAllCharacters();
    });
  }

  List<String> get _universes {
    final set = <String>{'All'};
    for (final c in _characters) {
      if (c.universeWorld.trim().isNotEmpty) {
        set.add(c.universeWorld.trim());
      }
    }
    return set.toList();
  }

  List<Character> get _filteredCharacters {
    final list = _characters.where((c) {
      if (_favoritesOnly && !c.isFavorite) return false;
      final matchesUniverse = _selectedUniverse == 'All' ||
          c.universeWorld.trim() == _selectedUniverse;
      if (!matchesUniverse) return false;
      return c.matchesQuery(_searchQuery);
    }).toList();

    switch (_sort) {
      case _RosterSort.recent:
        list.sort((a, b) {
          if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
          return b.updatedAt.compareTo(a.updatedAt);
        });
        break;
      case _RosterSort.nameAz:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case _RosterSort.completion:
        list.sort((a, b) => b.completionPercent.compareTo(a.completionPercent));
        break;
    }
    return list;
  }

  Future<void> _openNewCharacter([Character? starter]) async {
    final newChar = starter ??
        Character(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '',
        );
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CharacterEditScreen(character: newChar, isNew: true),
      ),
    );
    if (result == true) _loadCharacters();
  }

  Future<void> _openDetail(Character c) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CharacterDetailScreen(characterId: c.id),
      ),
    );
    _loadCharacters();
  }

  Future<void> _duplicate(Character c) async {
    final dup = await CharacterStorage.duplicateCharacter(c);
    _loadCharacters();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Duplicated "${c.name}" as "${dup.name}"')),
      );
    }
  }

  Future<void> _delete(Character c) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Character Sheet?'),
        content: Text('Permanently delete "${c.name.isNotEmpty ? c.name : 'this OC'}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MahOcTheme.crimson),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await CharacterStorage.deleteCharacter(c.id);
      _loadCharacters();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "${c.name}"')),
        );
      }
    }
  }

  void _copyMarkdown(Character c) {
    final md = CharacterStorage.exportToMarkdown(c);
    Clipboard.setData(ClipboardData(text: md));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "${c.name}" markdown sheet to clipboard')),
    );
  }

  Future<void> _exportJsonBackup() async {
    final json = CharacterStorage.exportAllToJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('JSON Backup Copied', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: const Text(
          'Your entire OC roster backup (JSON) has been copied to the clipboard. Paste it into Notes or share it to keep a safe backup.',
          style: TextStyle(fontSize: 13, color: MahOcTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              NativeShare.shareText(json, title: 'Share Mah OC JSON Backup');
            },
            icon: const Icon(Icons.share, size: 16),
            label: const Text('Share Backup'),
            style: FilledButton.styleFrom(backgroundColor: MahOcTheme.crimson),
          ),
        ],
      ),
    );
  }

  Future<void> _importJsonBackup() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import OC Backup (JSON)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: ctrl,
            maxLines: 6,
            style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            decoration: const InputDecoration(
              hintText: 'Paste exported Mah OC JSON here...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: MahOcTheme.crimson),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (ok != true) {
      ctrl.dispose();
      return;
    }
    try {
      final count = await CharacterStorage.importFromJson(ctrl.text.trim());
      _loadCharacters();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported $count character sheet(s)!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    } finally {
      ctrl.dispose();
    }
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Image.asset('assets/app_icon.png', width: 32, height: 32),
            const SizedBox(width: 10),
            const Text('Mah OC $_versionLabel', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/Tw1sT Logo.png', height: 68),
            const SizedBox(height: 12),
            const Text(
              'Offline Original Character Sheet & Lore Studio by Tw1sT.\n\n'
              '• 10 deep character categories with live completion tracking\n'
              '• Favorites, universe filtering, deep search & OC Spark generator\n'
              '• Markdown sheet sharing & JSON backup import/export',
              style: TextStyle(fontSize: 12.5, height: 1.45, color: MahOcTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(backgroundColor: MahOcTheme.crimson),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCharacters;

    return Scaffold(
      key: _scaffoldKey,
      drawerEdgeDragWidth: 42,
      drawer: TwistSidebar(
        versionLabel: _versionLabel,
        characters: _characters,
        universes: _universes,
        selectedUniverse: _selectedUniverse,
        favoritesOnly: _favoritesOnly,
        onOpenCharacter: _openDetail,
        onShowAll: () => setState(() {
          _favoritesOnly = false;
          _selectedUniverse = 'All';
        }),
        onShowFavorites: () => setState(() {
          _favoritesOnly = true;
          _selectedUniverse = 'All';
        }),
        onNewCharacter: () => _openNewCharacter(),
        onRandomSpark: () => _openNewCharacter(CharacterStorage.createRandomSpark()),
        onSelectUniverse: (u) => setState(() {
          _favoritesOnly = false;
          _selectedUniverse = u;
        }),
        onExportJson: _exportJsonBackup,
        onImportJson: _importJsonBackup,
        onCopyRosterMarkdown: () {
          Clipboard.setData(ClipboardData(text: CharacterStorage.exportRosterToMarkdown()));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Copied full OC roster Markdown to clipboard')),
          );
        },
        onAbout: _showAboutDialog,
        onShareApp: () async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            await NativeShare.shareSelfApk();
          } catch (e) {
            messenger.showSnackBar(SnackBar(content: Text('Share failed: $e')));
          }
        },
      ),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: 'Open Sidebar',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            const Text(
              'MAH OC',
              style: TextStyle(
                color: MahOcTheme.crimson,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: MahOcTheme.crimson.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: MahOcTheme.crimson.withValues(alpha: 0.45)),
              ),
              child: Text(
                '${_characters.length}',
                style: const TextStyle(
                  color: MahOcTheme.crimson,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Random OC Spark',
            icon: const Icon(Icons.auto_awesome_outlined, color: MahOcTheme.crimson, size: 21),
            onPressed: () => _openNewCharacter(CharacterStorage.createRandomSpark()),
          ),
          PopupMenuButton<_RosterSort>(
            icon: const Icon(Icons.sort_rounded, size: 21),
            tooltip: 'Sort Roster',
            color: MahOcTheme.surfaceAlt,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              _sortMenuItem(_RosterSort.recent, 'Recently Updated'),
              _sortMenuItem(_RosterSort.nameAz, 'Name (A–Z)'),
              _sortMenuItem(_RosterSort.completion, 'Sheet Completion %'),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: MahOcTheme.crimson,
        foregroundColor: Colors.white,
        elevation: 6,
        icon: const Icon(Icons.add, size: 22),
        label: const Text(
          'NEW OC',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        onPressed: () => _openNewCharacter(),
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          Expanded(
            child: filtered.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 86),
                    itemCount: filtered.length,
                    itemBuilder: (_, index) => _buildCharacterCard(filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<_RosterSort> _sortMenuItem(_RosterSort val, String label) {
    final active = _sort == val;
    return PopupMenuItem(
      value: val,
      child: Row(
        children: [
          Icon(
            active ? Icons.radio_button_checked : Icons.radio_button_off,
            size: 16,
            color: active ? MahOcTheme.crimson : MahOcTheme.textMuted,
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: active ? Colors.white : MahOcTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    final universes = _universes;

    return Container(
      color: MahOcTheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Search name, world, species, skills, tags...',
              hintStyle: const TextStyle(color: MahOcTheme.textMuted, fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: MahOcTheme.crimson, size: 19),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: MahOcTheme.surfaceAlt,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: MahOcTheme.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: MahOcTheme.border),
              ),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 13),
                      SizedBox(width: 4),
                      Text('Favorites', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                  selected: _favoritesOnly,
                  selectedColor: MahOcTheme.crimson.withValues(alpha: 0.2),
                  backgroundColor: MahOcTheme.surfaceAlt,
                  labelStyle: TextStyle(
                    color: _favoritesOnly ? MahOcTheme.crimson : MahOcTheme.textSecondary,
                    fontWeight: _favoritesOnly ? FontWeight.w800 : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: _favoritesOnly ? MahOcTheme.crimson : MahOcTheme.border,
                  ),
                  onSelected: (v) => setState(() => _favoritesOnly = v),
                ),
                const SizedBox(width: 8),
                ...universes.map((uni) {
                  final isSel = !_favoritesOnly && _selectedUniverse == uni;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(uni, style: const TextStyle(fontSize: 11)),
                      selected: isSel,
                      selectedColor: MahOcTheme.crimson.withValues(alpha: 0.2),
                      backgroundColor: MahOcTheme.surfaceAlt,
                      labelStyle: TextStyle(
                        color: isSel ? MahOcTheme.crimson : MahOcTheme.textSecondary,
                        fontWeight: isSel ? FontWeight.w800 : FontWeight.w500,
                      ),
                      side: BorderSide(
                        color: isSel ? MahOcTheme.crimson : MahOcTheme.border,
                      ),
                      onSelected: (_) => setState(() {
                        _favoritesOnly = false;
                        _selectedUniverse = uni;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterCard(Character c) {
    final accent = Color(c.colorAccent);
    final pct = c.completionPercent;
    final pctLabel = '${(pct * 100).round()}%';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: MahOcTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.28), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openDetail(c),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.4),
                      ),
                      child: Center(
                        child: Text(
                          c.avatarEmoji.isNotEmpty ? c.avatarEmoji : '👤',
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name.isNotEmpty ? c.name : 'Unnamed Character',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (c.alias.isNotEmpty)
                            Text(
                              '"${c.alias}"',
                              style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 5),
                          Text(
                            [
                              if (c.speciesRace.isNotEmpty) c.speciesRace,
                              if (c.occupation.isNotEmpty) c.occupation,
                              if (c.universeWorld.isNotEmpty) c.universeWorld,
                            ].join(' • '),
                            style: const TextStyle(color: MahOcTheme.textMuted, fontSize: 11.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (c.traits.isNotEmpty || c.alignment.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (c.alignment.isNotEmpty)
                                  _buildPill(c.alignment, accent.withValues(alpha: 0.18), accent),
                                ...c.traits.take(3).map(
                                      (t) => _buildPill(t, Colors.white10, Colors.white70),
                                    ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: Icon(
                            c.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                            color: c.isFavorite ? const Color(0xFFFFD600) : Colors.white38,
                            size: 21,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: () async {
                            await CharacterStorage.toggleFavorite(c.id);
                            _loadCharacters();
                          },
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: Colors.white54, size: 19),
                          padding: EdgeInsets.zero,
                          color: MahOcTheme.surfaceAlt,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          onSelected: (val) async {
                            switch (val) {
                              case 'edit':
                                final res = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CharacterEditScreen(character: c, isNew: false),
                                  ),
                                );
                                if (res == true) _loadCharacters();
                                break;
                              case 'share':
                                await NativeShare.shareText(
                                  CharacterStorage.exportToMarkdown(c),
                                  title: 'Share ${c.name}',
                                );
                                break;
                              case 'copy':
                                _copyMarkdown(c);
                                break;
                              case 'dup':
                                _duplicate(c);
                                break;
                              case 'delete':
                                _delete(c);
                                break;
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 17, color: Colors.white70),
                                  SizedBox(width: 10),
                                  Text('Edit Sheet'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'share',
                              child: Row(
                                children: [
                                  Icon(Icons.share, size: 17, color: Colors.white70),
                                  SizedBox(width: 10),
                                  Text('Share Sheet'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'copy',
                              child: Row(
                                children: [
                                  Icon(Icons.copy, size: 17, color: Colors.white70),
                                  SizedBox(width: 10),
                                  Text('Copy Markdown'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'dup',
                              child: Row(
                                children: [
                                  Icon(Icons.content_copy, size: 17, color: Colors.white70),
                                  SizedBox(width: 10),
                                  Text('Duplicate'),
                                ],
                              ),
                            ),
                            PopupMenuDivider(height: 8),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline, size: 17, color: MahOcTheme.crimson),
                                  SizedBox(width: 10),
                                  Text('Delete', style: TextStyle(color: MahOcTheme.crimson)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 4,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      pctLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        text,
        style: TextStyle(color: textCol, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: MahOcTheme.crimson.withValues(alpha: 0.12),
                border: Border.all(color: MahOcTheme.crimson.withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.person_add_alt_1, color: MahOcTheme.crimson, size: 34),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Characters Found',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap "NEW OC" to craft an original character sheet, or try the Random OC Spark button!',
              textAlign: TextAlign.center,
              style: TextStyle(color: MahOcTheme.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
