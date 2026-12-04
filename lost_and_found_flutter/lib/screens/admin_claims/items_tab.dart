part of '../admin_claims_page.dart';

class _ItemsTab extends StatefulWidget {
  const _ItemsTab({
    super.key,
    required this.initialFilter,
    this.browse,
    this.search,
  });

  final String initialFilter;
  final Future<List<AdminItemView>> Function(String filter)? browse;
  final Future<InventorySearch> Function(String text, XFile? photo)? search;

  @override
  State<_ItemsTab> createState() => _ItemsTabState();
}

/// The desk's items by what needs attention, and a search of every desk's
/// inventory by words (keys, black wallet, #12) or a photo, the way a desk
/// looks things up when someone asks. Word matches come first; the AI adds
/// what the words miss.
class _ItemsTabState extends State<_ItemsTab>
    with RefreshOnNotice, AutomaticKeepAliveClientMixin {
  // Kept while another tab shows: switching back doesn't reload it or lose
  // its place.
  @override
  bool get wantKeepAlive => true;

  @override
  bool wantsNotice(NoticeView notice) => notice.itemId != null;

  // Not while a search is showing: running it again could be a Gemini call.
  @override
  void reloadForNotice() {
    if (_search == null) _load(_filter);
  }

  static const _filters = {
    'received': 'Not listed yet',
    'check': 'Needs a check',
    'flagged': 'Flagged',
    'disposal': 'Due for disposal',
    'all': 'All',
  };
  late String _filter = widget.initialFilter;
  late Future<List<AdminItemView>> _items = _fetch(_filter);

  // Null while browsing this desk's items by filter.
  final _words = TextEditingController();
  XFile? _photo;
  Future<InventorySearch>? _search;

  Future<List<AdminItemView>> _fetch(String filter) =>
      (widget.browse ?? ApiService().adminItems)(filter);

  void _load(String filter) => setState(() {
    _filter = filter;
    _items = _fetch(filter);
  });

  Future<InventorySearch> _ask(String text, XFile? photo) =>
      widget.search?.call(text, photo) ??
      ApiService().searchInventory(text, photo: photo);

  void _find() {
    if (_words.text.trim().isEmpty && _photo == null) return _clear();
    final search = _ask(_words.text, _photo);
    setState(() {
      _search = search;
    });
  }

  Future<void> _pickPhoto() async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (photo == null) return;
    _photo = photo;
    _find();
  }

  void _clear() => setState(() {
    _words.clear();
    _photo = null;
    _search = null;
  });

  Future<void> _openItem(int itemId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _ItemPage(itemId: itemId)),
    );
    // A search is not run again: each one with AI is a Gemini call.
    if (mounted && _search == null) _load(_filter);
  }

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final search = _search;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spaceSM,
            AppTheme.spaceSM,
            AppTheme.spaceSM,
            0,
          ),
          child: TextField(
            controller: _words,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _find(),
            decoration: InputDecoration(
              hintText: 'Search every desk: keys, black wallet, #12',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Search by a photo of one like it',
                    icon: const Icon(Icons.image_search_outlined),
                    onPressed: _pickPhoto,
                  ),
                  if (search != null)
                    IconButton(
                      tooltip: 'Clear the search',
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
                ],
              ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        if (_photo != null)
          Padding(
            padding: const EdgeInsets.only(top: AppTheme.spaceSM),
            child: InputChip(
              avatar: const Icon(Icons.image_outlined, size: 18),
              label: const Text('Searching by photo too'),
              onDeleted: () {
                _photo = null;
                _find();
              },
            ),
          ),
        if (search == null) ...[
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceSM),
            child: Wrap(
              spacing: AppTheme.spaceSM,
              children: [
                for (final e in _filters.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _filter == e.key,
                    onSelected: (_) => _load(e.key),
                  ),
              ],
            ),
          ),
          Expanded(child: _browse()),
        ] else
          Expanded(child: _found(search)),
      ],
    );
  }

  Widget _browse() => FutureBuilder<List<AdminItemView>>(
    future: _items,
    builder: (context, snapshot) {
      final items = snapshot.data;
      if (snapshot.hasError) {
        return const Center(child: Text('Couldn’t load items.'));
      }
      if (items == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (items.isEmpty) {
        return const Center(child: Text('Nothing here'));
      }
      // Built as they scroll in: the inventory keeps growing.
      return SmoothScroll(
        builder: (context, scroll) => ListView.builder(
          controller: scroll,
          padding: AppTheme.pagePadding(context),
          itemCount: items.length,
          itemBuilder: (context, i) =>
              _ItemTile(item: items[i], onTap: () => _openItem(items[i].id)),
        ),
      );
    },
  );

  Widget _found(
    Future<InventorySearch> search,
  ) => FutureBuilder<InventorySearch>(
    future: search,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        final e = snapshot.error;
        return Center(
          child: Text(e is ClaimRejected ? e.reason : 'Couldn’t search.'),
        );
      }
      final found = snapshot.data;
      if (found == null) {
        return const Center(child: CircularProgressIndicator());
      }
      final small = Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary);
      final byWords = [
        for (final i in found.items)
          if (!found.byAi.contains(i.id)) i,
      ];
      final byAi = [
        for (final i in found.items)
          if (found.byAi.contains(i.id)) i,
      ];
      Widget tile(AdminItemView item) => _ItemTile(
        item: item,
        byAi: found.byAi.contains(item.id),
        onTap: () => _openItem(item.id),
      );
      return SmoothScroll(
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: AppTheme.pagePadding(context),
          children: [
            Text(
              'Ask them to describe it before you show them any photo.',
              style: small,
            ),
            if (found.note case final note?) ...[
              const SizedBox(height: AppTheme.spaceXS),
              Text(note, style: small),
            ],
            const SizedBox(height: AppTheme.spaceSM),
            if (found.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppTheme.spaceLG),
                child: Text(
                  'Nothing at any desk matches. Try other words or a photo.',
                  textAlign: TextAlign.center,
                ),
              ),
            for (final item in byWords) tile(item),
            // The AI's closest are guesses: folded away when the words
            // found something.
            if (byAi.isNotEmpty && byWords.isEmpty) ...[
              Row(
                children: [
                  const AiTag(),
                  const SizedBox(width: AppTheme.spaceSM),
                  Text('Closest by AI: check each one', style: small),
                ],
              ),
              const SizedBox(height: AppTheme.spaceXS),
              for (final item in byAi) tile(item),
            ] else if (byAi.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: const AiTag(),
                title: Text('AI suggests ${byAi.length} more'),
                subtitle: Text(
                  'Close to what you searched, not every word',
                  style: small,
                ),
                children: [for (final item in byAi) tile(item)],
              ),
          ],
        ),
      );
    },
  );
}

/// One found item in a list: its public picture, what it is, and where.
class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onTap, this.byAi = false});

  final AdminItemView item;
  final VoidCallback onTap;

  /// Found by the AI search, not by the words typed.
  final bool byAi;

  @override
  Widget build(BuildContext context) {
    const none = ColoredBox(
      color: AppTheme.backgroundColor,
      child: Icon(Icons.inventory_2_outlined),
    );
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          child: SizedBox.square(
            dimension: 48,
            child: switch (item.blurredImageUrl) {
              final url? => Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: decodeWidth(context, 48),
                gaplessPlayback: true,
                semanticLabel: 'Blurred photo of item #${item.id}',
                errorBuilder: (_, _, _) => none,
              ),
              null => none,
            },
          ),
        ),
        title: Row(
          children: [
            Flexible(child: Text('${item.category} · #${item.id}')),
            if (byAi) ...[
              const SizedBox(width: AppTheme.spaceSM),
              const AiTag(label: 'AI suggests'),
            ],
          ],
        ),
        subtitle: Text(
          [
            _itemStatusLabel(item.status),
            ?item.colour,
            if (item.heldAt != null) item.heldAt!,
            if (item.bin != null) 'bin ${item.bin}',
            if (item.personalDetailsInFrames.isNotEmpty)
              'personal details in photos',
            if (item.unverifiable) 'unverifiable',
            if (item.dueForDisposal) 'due for disposal',
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
