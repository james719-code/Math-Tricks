import 'package:flutter/material.dart';

import '../engine/tricks.dart';
import '../state/progress_store.dart';
import '../theme/brutal.dart';
import '../widgets/brutal.dart';
import 'trick_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.initialCat});
  final String? initialCat;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String? _cat; // null = all
  String _q = '';
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cat = widget.initialCat;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<Trick> get _items {
    final q = _q.trim().toLowerCase();
    if (q.isNotEmpty) {
      return tricks.where((t) => '${t.name} ${t.cat} ${t.rule}'.toLowerCase().contains(q)).toList();
    }
    return _cat == null ? tricks : tricksIn(_cat!);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final items = _items;
    final s = Progress.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tricks', style: Txt.display.copyWith(color: c.text)),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(B.radius),
                    border: Border.all(color: c.border, width: B.border),
                    boxShadow: [BoxShadow(color: c.shadow, offset: const Offset(3, 3))],
                  ),
                  child: TextField(
                    controller: _ctrl,
                    onChanged: (v) => setState(() => _q = v),
                    style: Txt.body.copyWith(color: c.text),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search, e.g. 125 or root',
                      hintStyle: Txt.body.copyWith(color: c.muted),
                      prefixIcon: Icon(Icons.search_rounded, color: c.text),
                      suffixIcon: _q.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: Icon(Icons.close_rounded, color: c.text),
                              onPressed: () => setState(() {
                                _q = '';
                                _ctrl.clear();
                              }),
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              children: [
                BrutalChip(
                  'All ${tricks.length}',
                  selected: _cat == null && _q.isEmpty,
                  onTap: () => setState(() {
                    _cat = null;
                    _q = '';
                    _ctrl.clear();
                  }),
                ),
                for (final cat in categories) ...[
                  const SizedBox(width: 8),
                  BrutalChip(
                    '${catGlyph[cat]} ${catShort[cat]}',
                    selected: _cat == cat && _q.isEmpty,
                    color: Palette.forCat(cat),
                    onTap: () => setState(() {
                      _cat = cat;
                      _q = '';
                      _ctrl.clear();
                    }),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'No trick matches "$_q".\nTry a number like 25 or a word like square.',
                        textAlign: TextAlign.center,
                        style: Txt.body.copyWith(color: c.muted),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final t = items[i];
                      final st = s.stat(t.id);
                      return TrickOpener(
                        trick: t,
                        builder: (context, open) => Pressable(
                          onTap: open,
                          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                          shadow: const Offset(3, 3),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Palette.forCat(t.cat),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: c.border, width: 2),
                                ),
                                child: Text(catGlyph[t.cat]!, style: Txt.mono(18, w: 800).copyWith(color: Palette.ink)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.name, style: Txt.h3.copyWith(color: c.text)),
                                    const SizedBox(height: 2),
                                    Text(
                                      t.rule,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Txt.small.copyWith(color: c.muted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              MasteryDots(st.level),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
