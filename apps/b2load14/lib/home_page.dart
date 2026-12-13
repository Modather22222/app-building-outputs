import 'package:flutter/material.dart';

import 'bookmark_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BookmarkStore _store = BookmarkStore();
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    _store.dispose();
    super.dispose();
  }

  void _addBookmark() {
    final added = _store.add(_urlController.text);
    if (added) {
      _urlController.clear();
      _showSnackBar('Bookmark added');
    } else if (_store.containsUrl(_urlController.text)) {
      _showSnackBar('That URL is already bookmarked');
    } else {
      _showSnackBar('Please enter a valid URL');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _urlController,
                    keyboardType: TextInputType.url,
                    autofocus: false,
                    onSubmitted: (_) => _addBookmark(),
                    decoration: const InputDecoration(
                      labelText: 'URL',
                      hintText: 'https://example.com',
                      prefixIcon: Icon(Icons.link),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Add bookmark',
                  icon: const Icon(Icons.add),
                  onPressed: _addBookmark,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: AnimatedBuilder(
              animation: _store,
              builder: (context, _) {
                final bookmarks = _store.bookmarks;
                if (bookmarks.isEmpty) {
                  return _buildEmptyState(context);
                }
                return ListView.builder(
                  itemCount: bookmarks.length,
                  itemBuilder: (context, index) {
                    final bookmark = bookmarks[index];
                    return Dismissible(
                      key: ValueKey(bookmark.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.errorContainer,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: Icon(
                          Icons.delete,
                          color:
                              Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      onDismissed: (_) {
                        _store.remove(bookmark.id);
                        _showSnackBar('Bookmark removed');
                      },
                      child: ListTile(
                        leading: const Icon(Icons.bookmark),
                        title: Text(bookmark.host),
                        subtitle: Text(
                          bookmark.url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No bookmarks yet'),
          const SizedBox(height: 4),
          Text(
            'Type a URL above and tap + to save it.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
