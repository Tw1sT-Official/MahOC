import 'package:flutter/material.dart';
import '../models/character.dart';
import '../theme/mah_oc_theme.dart';

class TwistSidebar extends StatefulWidget {
  final String versionLabel;
  final List<Character> characters;
  final List<String> universes;
  final String selectedUniverse;
  final bool favoritesOnly;
  final ValueChanged<Character> onOpenCharacter;
  final VoidCallback onShowAll;
  final VoidCallback onShowFavorites;
  final VoidCallback onNewCharacter;
  final VoidCallback onRandomSpark;
  final ValueChanged<String> onSelectUniverse;
  final VoidCallback onExportJson;
  final VoidCallback onImportJson;
  final VoidCallback onCopyRosterMarkdown;
  final VoidCallback onAbout;
  final VoidCallback onShareApp;

  const TwistSidebar({
    super.key,
    required this.versionLabel,
    required this.characters,
    required this.universes,
    required this.selectedUniverse,
    required this.favoritesOnly,
    required this.onOpenCharacter,
    required this.onShowAll,
    required this.onShowFavorites,
    required this.onNewCharacter,
    required this.onRandomSpark,
    required this.onSelectUniverse,
    required this.onExportJson,
    required this.onImportJson,
    required this.onCopyRosterMarkdown,
    required this.onAbout,
    required this.onShareApp,
  });

  @override
  State<TwistSidebar> createState() => _TwistSidebarState();
}

class _TwistSidebarState extends State<TwistSidebar> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  // All accordions MUST start collapsed every single time the Sidebar opens
  bool _openRoster = false;
  bool _openUniverses = false;
  bool _openTools = false;
  bool _openApp = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _closeAndRun(VoidCallback fn) {
    Navigator.of(context).pop();
    fn();
  }

  @override
  Widget build(BuildContext context) {
    final favCount = widget.characters.where((c) => c.isFavorite).length;
    final searchMatches = _query.trim().isEmpty
        ? <Character>[]
        : widget.characters.where((c) => c.matchesQuery(_query)).toList();

    return Drawer(
      width: 288,
      backgroundColor: const Color(0xFF0A0A10),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          children: [
            // 1. Tw1sT Sidebar Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF101018),
                border: Border(
                  bottom: BorderSide(
                    color: MahOcTheme.crimson.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Image.asset('assets/app_icon.png', width: 34, height: 34),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'MAH OC',
                      style: TextStyle(
                        color: MahOcTheme.crimson,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: MahOcTheme.crimson.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: MahOcTheme.crimson.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      widget.versionLabel,
                      style: const TextStyle(
                        color: MahOcTheme.crimson,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Global OC Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search all OCs, lore, tags...',
                  hintStyle: const TextStyle(color: MahOcTheme.textMuted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, size: 18, color: MahOcTheme.crimson),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 16, color: MahOcTheme.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: MahOcTheme.surfaceAlt,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: MahOcTheme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: MahOcTheme.border),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),

            // 3. Scrollable Accordions
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                children: [
                  if (_query.trim().isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                      child: Text(
                        'MATCHING OCs (${searchMatches.length})',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: MahOcTheme.textMuted,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    if (searchMatches.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'No characters match that search.',
                          style: TextStyle(fontSize: 12, color: MahOcTheme.textMuted),
                        ),
                      )
                    else
                      ...searchMatches.map((c) => ListTile(
                            dense: true,
                            visualDensity: const VisualDensity(vertical: -2),
                            leading: Text(c.avatarEmoji, style: const TextStyle(fontSize: 18)),
                            title: Text(
                              c.name.isNotEmpty ? c.name : 'Unnamed OC',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: c.universeWorld.isNotEmpty
                                ? Text(
                                    c.universeWorld,
                                    style: const TextStyle(fontSize: 11, color: MahOcTheme.textMuted),
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : null,
                            onTap: () => _closeAndRun(() => widget.onOpenCharacter(c)),
                          )),
                    const Divider(color: MahOcTheme.border),
                  ],

                  _accordionHeader(
                    title: 'ROSTER',
                    expanded: _openRoster,
                    badge: '${widget.characters.length}',
                    onTap: () => setState(() => _openRoster = !_openRoster),
                  ),
                  if (_openRoster) ...[
                    _menuItem(
                      icon: Icons.groups_outlined,
                      label: 'All Characters',
                      badge: '${widget.characters.length}',
                      selected: !widget.favoritesOnly && widget.selectedUniverse == 'All',
                      onTap: () => _closeAndRun(widget.onShowAll),
                    ),
                    _menuItem(
                      icon: Icons.star_outline_rounded,
                      label: 'Favorites',
                      badge: '$favCount',
                      selected: widget.favoritesOnly,
                      onTap: () => _closeAndRun(widget.onShowFavorites),
                    ),
                    _menuItem(
                      icon: Icons.person_add_alt_1_outlined,
                      label: 'Create New OC',
                      onTap: () => _closeAndRun(widget.onNewCharacter),
                    ),
                    _menuItem(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Random OC Spark',
                      onTap: () => _closeAndRun(widget.onRandomSpark),
                    ),
                  ],

                  _accordionHeader(
                    title: 'UNIVERSES',
                    expanded: _openUniverses,
                    badge: '${widget.universes.length > 1 ? widget.universes.length - 1 : 0}',
                    onTap: () => setState(() => _openUniverses = !_openUniverses),
                  ),
                  if (_openUniverses) ...[
                    ...widget.universes.map((u) {
                      final count = u == 'All'
                          ? widget.characters.length
                          : widget.characters.where((c) => c.universeWorld.trim() == u).length;
                      return _menuItem(
                        icon: u == 'All' ? Icons.public : Icons.auto_stories_outlined,
                        label: u,
                        badge: '$count',
                        selected: !widget.favoritesOnly && widget.selectedUniverse == u,
                        onTap: () => _closeAndRun(() => widget.onSelectUniverse(u)),
                      );
                    }),
                  ],

                  _accordionHeader(
                    title: 'TOOLS & BACKUP',
                    expanded: _openTools,
                    onTap: () => setState(() => _openTools = !_openTools),
                  ),
                  if (_openTools) ...[
                    _menuItem(
                      icon: Icons.upload_file_outlined,
                      label: 'Export Backup (JSON)',
                      onTap: () => _closeAndRun(widget.onExportJson),
                    ),
                    _menuItem(
                      icon: Icons.download_outlined,
                      label: 'Import Backup (JSON)',
                      onTap: () => _closeAndRun(widget.onImportJson),
                    ),
                    _menuItem(
                      icon: Icons.description_outlined,
                      label: 'Copy Full Roster Markdown',
                      onTap: () => _closeAndRun(widget.onCopyRosterMarkdown),
                    ),
                  ],

                  _accordionHeader(
                    title: 'APP',
                    expanded: _openApp,
                    onTap: () => setState(() => _openApp = !_openApp),
                  ),
                  if (_openApp) ...[
                    _menuItem(
                      icon: Icons.info_outline,
                      label: 'About Mah OC',
                      onTap: () => _closeAndRun(widget.onAbout),
                    ),
                  ],
                ],
              ),
            ),

            // 4. Pinned Share App Button at Bottom (Exact Tw1sT Blueprint)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF101018),
                border: Border(
                  top: BorderSide(
                    color: MahOcTheme.crimson.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
              ),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.share_rounded, color: MahOcTheme.crimson, size: 22),
                title: const Text(
                  'Share Mah OC',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                ),
                subtitle: const Text(
                  'Send Mah OC APK via Android Share',
                  style: TextStyle(fontSize: 11, color: MahOcTheme.textSecondary),
                ),
                onTap: () => _closeAndRun(widget.onShareApp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accordionHeader({
    required String title,
    required bool expanded,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Icon(
              expanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
              size: 16,
              color: MahOcTheme.crimson,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: MahOcTheme.textSecondary,
              ),
            ),
            const Spacer(),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: MahOcTheme.crimson.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: MahOcTheme.crimson,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String label,
    String? badge,
    bool selected = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: -2),
      selected: selected,
      selectedTileColor: MahOcTheme.crimson.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      leading: Icon(
        icon,
        size: 19,
        color: selected ? MahOcTheme.crimson : MahOcTheme.textSecondary,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: selected ? Colors.white : MahOcTheme.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: MahOcTheme.crimson.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: MahOcTheme.crimson,
                ),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
