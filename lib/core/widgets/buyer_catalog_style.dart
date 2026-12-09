import 'dart:typed_data';

import 'package:flutter/material.dart';

const catalogCanvas = Color(0xFFF7F8F2);
const catalogInk = Color(0xFF192B22);
const catalogMuted = Color(0xFF506358);
const catalogGreen = Color(0xFF206243);
const catalogMint = Color(0xFFE4F2E5);
const catalogBorder = Color(0xFFDCE6DB);

class CatalogHeading extends StatelessWidget {
  const CatalogHeading(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: catalogInk,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (action case final button?) button,
    ],
  );
}

class CatalogSearchButton extends StatelessWidget {
  const CatalogSearchButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: catalogBorder),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 22, color: catalogGreen),
            const SizedBox(width: 9),
            Expanded(
              child: Text(label, style: const TextStyle(color: catalogMuted)),
            ),
          ],
        ),
      ),
    ),
  );
}

class CatalogPhoto extends StatelessWidget {
  const CatalogPhoto(
    this.source, {
    super.key,
    required this.placeholder,
    this.canExpand = false,
  }) : bytes = null;

  const CatalogPhoto.memory(
    Uint8List image, {
    super.key,
    required this.placeholder,
    this.canExpand = false,
  }) : source = '',
       bytes = image;

  final String source;
  final Uint8List? bytes;
  final IconData placeholder;
  final bool canExpand;

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object>? provider = switch (bytes) {
      final data? => MemoryImage(data),
      null when source.isEmpty => null,
      null when source.startsWith('assets/') => AssetImage(source),
      null => NetworkImage(source),
    };

    Widget fallback() => ColoredBox(
      color: catalogMint,
      child: Center(child: Icon(placeholder, color: catalogGreen, size: 28)),
    );

    if (provider == null) return fallback();

    final photo = ColoredBox(
      color: const Color(0xFFF4F0E9),
      child: Image(
        image: provider,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
    if (!canExpand) return photo;

    void open() => _openPhoto(context, provider);

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: open,
          excludeFromSemantics: true,
          child: photo,
        ),
        Positioned(
          right: 4,
          bottom: 4,
          child: IconButton.filledTonal(
            onPressed: open,
            tooltip: 'Xem ảnh toàn màn hình',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            icon: const Icon(Icons.zoom_out_map),
          ),
        ),
      ],
    );
  }

  Future<void> _openPhoto(
    BuildContext context,
    ImageProvider<Object> provider,
  ) => showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog.fullscreen(
      backgroundColor: const Color(0xFF141814),
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              maxScale: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image(
                  image: provider,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Center(
                    child: Text(
                      'Không tải được ảnh',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton.filledTonal(
                onPressed: () => Navigator.pop(dialogContext),
                tooltip: 'Đóng ảnh',
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class CatalogGroupPhotoCaption extends StatelessWidget {
  const CatalogGroupPhotoCaption(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    final file = Uri.tryParse(source)?.pathSegments.lastOrNull ?? '';
    if (!file.startsWith('group-') || !file.endsWith('.jpg')) {
      return const SizedBox.shrink();
    }
    return const Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        'Ảnh minh họa theo nhóm',
        style: TextStyle(color: catalogMuted, fontSize: 12),
      ),
    );
  }
}
