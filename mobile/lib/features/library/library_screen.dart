import 'package:flutter/material.dart';
import '../../core/page_background.dart';
import '../../core/profile_options.dart';
import '../../core/strings.dart';
import '../../core/widgets.dart';
import '../suggestions/suggestions_service.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _service = SuggestionsService();
  late Future<List<Map<String, dynamic>>> _data = _service.loadLibrary();
  String? _topic;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(title: Text(S.pick(['مكتبة المعرفة', 'Knowledge library']))),
    body: PageBackground(variant: 5, child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 580),
      child: ListView(padding: const EdgeInsets.all(24), children: [
        Text(S.t('suggestionsDraft')),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 4, children: [
          ChoiceChip(label: Text(S.pick(['الكل', 'All'])), selected: _topic == null,
            onSelected: (_) => setState(() => _topic = null)),
          for (final entry in supportTopics.entries)
            ChoiceChip(label: Text(S.pick(entry.value)), selected: _topic == entry.key,
              onSelected: (v) => setState(() => _topic = v ? entry.key : null)),
        ]),
        FutureBuilder<List<Map<String, dynamic>>>(future: _data, builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
          if (snapshot.hasError) return SectionCard(icon: '💬', child: Column(children: [
            Text(S.t('errApiServer')),
            TextButton(onPressed: () => setState(() => _data = _service.loadLibrary()), child: Text(S.t('retry'))),
          ]));
          final items = (snapshot.data ?? []).where((r) => _topic == null || (r['tags'] as List? ?? []).contains(_topic)).toList();
          if (items.isEmpty) return Padding(padding: const EdgeInsets.all(16), child: Text(S.pick(['لا توجد مقالات في هذا الموضوع بعد.', 'No articles on this topic yet.'])));
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final item in items)
              SectionCard(icon: '📖', title: '${item['title']}', child: Text('${item['content']}')),
          ]);
        }),
      ]),
    ))),
  );
}
