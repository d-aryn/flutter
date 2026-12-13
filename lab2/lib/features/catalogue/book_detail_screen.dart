import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'add_to_shelf_button.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_detail_body.dart';
import 'book_header.dart';
import 'book_repository.dart';

/// The search result arrives as an argument (shown at once); the full
/// work is fetched here. Leaving mid-flight is safe: FutureBuilder drops
/// the answer of a disposed State — no setState after dispose.
class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<BookDetail> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _fetch();
  }

  // created in initState / on Retry — never in build
  Future<BookDetail> _fetch() =>
      context.read<BookRepository>().getById(widget.book.id);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book.title, maxLines: 1)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BookHeader(book: widget.book),
          const SizedBox(height: 16),
          AddToShelfButton(book: widget.book),
          const SizedBox(height: 16),
          FutureBuilder<BookDetail>(
            future: _detail,
            builder: (context, snap) {
              if (snap.error case final ApiException e) {
                return ErrorView(
                  error: e,
                  onRetry: () => setState(() => _detail = _fetch()),
                );
              }
              final d = snap.data;
              if (d == null) return const LoadingView();
              return BookDetailBody(book: widget.book, detail: d);
            },
          ),
        ],
      ),
    );
  }
}
