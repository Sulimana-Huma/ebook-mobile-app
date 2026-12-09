import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/book.dart';
import '../models/book_volume.dart';
import '../utils/theme.dart';

class BookCard extends StatefulWidget {
  final Book book;
  final VoidCallback onTap;
  final void Function(BookVolume volume)? onOpenVolume;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.onOpenVolume,
  });

  @override
  State<BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<BookCard> {
  bool _volumesExpanded = false;
  List<BookVolume>? _volumes;
  bool _loadingVolumes = false;

  String _cleanTitle(String raw) {
    var t = raw;
    if (t.toLowerCase().endsWith('.pdf')) t = t.substring(0, t.length - 4);
    t = t.replaceAll('_', ' ').replaceAll('-', ' ');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.isEmpty ? 'Untitled' : t;
  }

  String? _coverUrl() {
    final cover = widget.book.bookCover.trim();
    if (cover.isEmpty) return null;
    if (cover.startsWith('http://') || cover.startsWith('https://'))
      return cover;
    if (cover.startsWith('/api/')) return '${ApiClient.baseUrl}$cover';
    return '${ApiClient.baseUrl}/api/books/serve-file/${widget.book.vendorId}/${Uri.encodeComponent(cover)}';
  }

  Future<void> _toggleVolumes() async {
    if (_volumesExpanded) {
      setState(() => _volumesExpanded = false);
      return;
    }
    setState(() {
      _volumesExpanded = true;
      _loadingVolumes = _volumes == null;
    });
    if (_volumes == null) {
      try {
        final vols = await ApiClient.getBookVolumes(widget.book.bookId);
        if (mounted) {
          setState(() {
            _volumes = vols;
            _loadingVolumes = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _volumes = [];
            _loadingVolumes = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final isPaid = book.price > 0;
    final displayTitle = _cleanTitle(book.title);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.onTap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover
                  Stack(
                    children: [
                      SizedBox(
                        width: 70,
                        height: 100,
                        child: _buildCover(displayTitle),
                      ),
                      if (isPaid)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.orange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.lock,
                              color: Colors.white,
                              size: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),

                  // Info
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),

                        // Price badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors:
                                  isPaid
                                      ? [
                                        const Color(0xFFFEF3C7),
                                        const Color(0xFFFDE68A),
                                      ]
                                      : [
                                        const Color(0xFFD1FAE5),
                                        const Color(0xFFA7F3D0),
                                      ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color:
                                  isPaid
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFF10B981),
                            ),
                          ),
                          child: Text(
                            isPaid
                                ? '\$${book.price.toStringAsFixed(2)}'
                                : 'Free',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color:
                                  isPaid
                                      ? const Color(0xFF92400E)
                                      : const Color(0xFF065F46),
                            ),
                          ),
                        ),

                        if (book.hasVolumes) ...[
                          const SizedBox(height: 8),
                          Text(
                            '📚 ${book.volumeCount} volume${book.volumeCount != 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Trailing
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Icon(
                      isPaid ? Icons.lock_outline : Icons.chevron_right,
                      color: isPaid ? Colors.orange : Colors.grey,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Volumes toggle button
          if (book.hasVolumes && widget.onOpenVolume != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: OutlinedButton.icon(
                onPressed: _toggleVolumes,
                icon: Icon(
                  _volumesExpanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                ),
                label: Text(
                  _volumesExpanded
                      ? 'Hide volumes'
                      : 'Show ${book.volumeCount} volume${book.volumeCount != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurple,
                  side: const BorderSide(color: Color(0xFFD8C9F4)),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),

          // Volumes list
          if (book.hasVolumes && _volumesExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child:
                  _loadingVolumes
                      ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                      : (_volumes == null || _volumes!.isEmpty)
                      ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          'No volumes available',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      )
                      : Column(
                        children:
                            _volumes!.map((vol) {
                              final isVolPaid = vol.price > 0;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 6),
                                elevation: 0,
                                color: const Color(0xFFF4EFFF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: const BorderSide(
                                    color: Color(0xFFE2D7F7),
                                  ),
                                ),
                                child: ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.menu_book,
                                    color: Colors.deepPurple,
                                    size: 20,
                                  ),
                                  title: Text(
                                    vol.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: Text(
                                    isVolPaid
                                        ? '\$${vol.price.toStringAsFixed(2)}'
                                        : 'Free',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          isVolPaid
                                              ? const Color(0xFF92400E)
                                              : const Color(0xFF065F46),
                                    ),
                                  ),
                                  onTap: () => widget.onOpenVolume!(vol),
                                ),
                              );
                            }).toList(),
                      ),
            ),
        ],
      ),
    );
  }

  Widget _buildCover(String displayTitle) {
    final url = _coverUrl();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.primary.withOpacity(0.1),
      ),
      clipBehavior: Clip.antiAlias,
      child:
          url != null
              ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder:
                    (_, __) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                errorWidget: (_, __, ___) => _placeholder(displayTitle),
              )
              : _placeholder(displayTitle),
    );
  }

  Widget _placeholder(String displayTitle) {
    return Container(
      color: AppTheme.primary.withOpacity(0.15),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: Text(
        displayTitle,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 9,
          color: AppTheme.primary,
          fontWeight: FontWeight.bold,
          height: 1.1,
        ),
      ),
    );
  }
}































/*import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/book.dart';
import '../utils/theme.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final double? downloadProgress; // optional: pass from parent

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.downloadProgress,
  });

  String _cleanTitle(String raw) {
    var t = raw;
    if (t.toLowerCase().endsWith('.pdf')) t = t.substring(0, t.length - 4);
    t = t.replaceAll('_', ' ').replaceAll('-', ' ');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.isEmpty ? 'Untitled' : t;
  }

  String? _coverUrl() {
    final cover = book.bookCover.trim();
    if (cover.isEmpty) return null;
    if (cover.startsWith('http://') || cover.startsWith('https://'))
      return cover;
    if (cover.startsWith('/api/')) return '${ApiClient.baseUrl}$cover';
    return '${ApiClient.baseUrl}/api/books/serve-file/${book.vendorId}/${Uri.encodeComponent(cover)}';
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = book.price > 0;
    final displayTitle = _cleanTitle(book.title);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start, // ← top-aligned
            children: [
              // Cover
              Stack(
                children: [
                  SizedBox(
                    width: 60,
                    height: 85,
                    child: _buildCover(displayTitle),
                  ),
                  if (isPaid)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock,
                          color: Colors.white,
                          size: 11,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Text block — takes remaining width, height determined by content
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // ← critical: no forced fill
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isPaid
                                ? Colors.orange.withOpacity(0.15)
                                : Colors.green.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isPaid
                            ? 'Paid · \$${book.price.toStringAsFixed(2)}'
                            : 'Free',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color:
                              isPaid
                                  ? Colors.orange.shade800
                                  : Colors.green.shade800,
                        ),
                      ),
                    ),
                    if (downloadProgress != null) ...[
                      const SizedBox(height: 6),
                      LinearProgressIndicator(value: downloadProgress),
                    ],
                  ],
                ),
              ),

              // Trailing icon
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Icon(
                  isPaid ? Icons.lock_outline : Icons.chevron_right,
                  color: isPaid ? Colors.orange : Colors.grey,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCover(String displayTitle) {
    final url = _coverUrl();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.primary.withOpacity(0.1),
      ),
      clipBehavior: Clip.antiAlias,
      child:
          url != null
              ? CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder:
                    (_, __) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                errorWidget: (_, __, ___) => _placeholder(displayTitle),
              )
              : _placeholder(displayTitle),
    );
  }

  Widget _placeholder(String displayTitle) {
    return Container(
      color: AppTheme.primary.withOpacity(0.15),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(4),
      child: Text(
        displayTitle,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 8,
          color: AppTheme.primary,
          fontWeight: FontWeight.bold,
          height: 1.1,
        ),
      ),
    );
  }
}


*/



































































/*import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/book.dart';
import '../utils/theme.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({super.key, required this.book, required this.onTap});

  String _cleanTitle(String raw) {
    var t = raw;
    if (t.toLowerCase().endsWith('.pdf')) t = t.substring(0, t.length - 4);
    t = t.replaceAll('_', ' ').replaceAll('-', ' ');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.isEmpty ? 'Untitled' : t;
  }

  String? _coverUrl() {
    final cover = book.bookCover.trim();
    if (cover.isEmpty) return null;

    // Full URL already
    if (cover.startsWith('http://') || cover.startsWith('https://')) return cover;

    // Backend-relative path
    if (cover.startsWith('/api/')) return '${ApiClient.baseUrl}$cover';

    // Just a filename — assume it's a vendor cover under serve-file
    return '${ApiClient.baseUrl}/api/books/serve-file/${book.vendorId}/${Uri.encodeComponent(cover)}';
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = book.price > 0;
    final displayTitle = _cleanTitle(book.title);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Stack(
                children: [
                  _buildCover(displayTitle),
                  if (isPaid)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock, color: Colors.white, size: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isPaid
                                ? Colors.orange.withOpacity(0.15)
                                : Colors.green.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isPaid ? 'Paid · \$${book.price.toStringAsFixed(2)}' : 'Free',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isPaid ? Colors.orange.shade800 : Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (book.createdAt != null)
                      Text(
                        'Added: ${book.createdAt!.split('T').first}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                  ],
                ),
              ),
              Icon(isPaid ? Icons.lock_outline : Icons.chevron_right,
                  color: isPaid ? Colors.orange : Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCover(String displayTitle) {
    final url = _coverUrl();
    return Container(
      width: 60,
      height: 85,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.primary.withOpacity(0.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: url != null
          ? CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              errorWidget: (_, __, ___) => _placeholder(displayTitle),
            )
          : _placeholder(displayTitle),
    );
  }

  Widget _placeholder(String displayTitle) {
    // Styled text fallback — looks like a mini book cover
    return Container(
      color: AppTheme.primary.withOpacity(0.15),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Text(
        displayTitle,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 9,
          color: AppTheme.primary,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
    );
  }
}*/
















































/*import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/book.dart';
import '../utils/theme.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPaid = book.price > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Stack(
                children: [
                  _buildCover(),
                  if (isPaid)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock, color: Colors.white, size: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isPaid
                                ? Colors.orange.withOpacity(0.15)
                                : Colors.green.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isPaid ? 'Paid · \$${book.price.toStringAsFixed(2)}' : 'Free',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isPaid ? Colors.orange.shade800 : Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (book.createdAt != null)
                      Text(
                        'Added: ${book.createdAt!.split('T').first}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                  ],
                ),
              ),
              Icon(isPaid ? Icons.lock_outline : Icons.chevron_right,
                  color: isPaid ? Colors.orange : Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCover() {
    final coverUrl = book.bookCover.isNotEmpty
        ? (book.bookCover.startsWith('/api/')
            ? '${ApiClient.baseUrl}${book.bookCover}'
            : '${ApiClient.baseUrl}${book.bookCover}')
        : null;

    return Container(
      width: 60,
      height: 85,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.primary.withOpacity(0.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: coverUrl != null
          ? CachedNetworkImage(
              imageUrl: coverUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              errorWidget: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(Icons.menu_book, color: AppTheme.primary, size: 32),
    );
  }
}*/



















































/*import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../api/api_client.dart';
import '../models/book.dart';
import '../utils/theme.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Cover
              _buildCover(),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Price: \$${book.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (book.createdAt != null)
                      Text(
                        'Added: ${book.createdAt!.split('T').first}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCover() {
    final coverUrl = book.bookCover.isNotEmpty
        ? (book.bookCover.startsWith('/api/')
            ? '${ApiClient.baseUrl}${book.bookCover}'
            : '${ApiClient.baseUrl}${book.bookCover}')
        : null;

    return Container(
      width: 60,
      height: 85,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.primary.withOpacity(0.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: coverUrl != null
          ? CachedNetworkImage(
              imageUrl: coverUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              errorWidget: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() {
    return const Center(
      child: Icon(Icons.menu_book, color: AppTheme.primary, size: 32),
    );
  }
}*/
