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
  const CatalogPhoto(this.source, {super.key, required this.placeholder});

  final String source;
  final IconData placeholder;

  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext _) => ColoredBox(
      color: catalogMint,
      child: Center(child: Icon(placeholder, color: catalogGreen, size: 28)),
    );
    if (source.isEmpty) return fallback(context);
    return source.startsWith('assets/')
        ? Image.asset(
            source,
            fit: BoxFit.cover,
            errorBuilder: (context, _, _) => fallback(context),
          )
        : Image.network(
            source,
            fit: BoxFit.cover,
            errorBuilder: (context, _, _) => fallback(context),
          );
  }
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
