import 'package:flutter/material.dart';

const sellerGreen = Color(0xFF307D00);
const sellerCanvas = Color(0xFFF5F6F8);
const sellerInk = Color(0xFF1F2937);
const sellerMuted = Color(0xFF647084);
const sellerAmber = Color(0xFFFFF2C6);

class SellerPanel extends StatelessWidget {
  const SellerPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x100F172A),
          blurRadius: 9,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

class SellerTopBar extends StatelessWidget {
  const SellerTopBar(
    this.title, {
    super.key,
    this.center = false,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final bool center;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                onPressed: onBack,
                tooltip: 'Quay lại',
                icon: const Icon(Icons.arrow_back_rounded),
              )
            else
              const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                textAlign: center ? TextAlign.center : TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: sellerInk,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ...actions,
            SizedBox(
              width: center && onBack != null && actions.isEmpty ? 48 : 10,
            ),
          ],
        ),
      ),
    ),
  );
}

ButtonStyle sellerPrimaryButton() => FilledButton.styleFrom(
  backgroundColor: sellerGreen,
  foregroundColor: Colors.white,
  minimumSize: const Size(0, 42),
  padding: const EdgeInsets.symmetric(horizontal: 12),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
);

InputDecoration sellerSearchDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: sellerMuted, fontSize: 13),
  prefixIcon: const Icon(Icons.search, color: sellerMuted, size: 20),
  isDense: true,
  filled: true,
  fillColor: sellerCanvas,
  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide.none,
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide.none,
  ),
);
