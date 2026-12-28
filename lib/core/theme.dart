import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class C {
  static const bg = Color(0xFF170A31);
  static const bg2 = Color(0xFF26124D);
  static const pink = Color(0xFFFF4D94);
  static const pinkDark = Color(0xFFE5287A);
  static const pinkSoft = Color(0xFFFF9CC7);
  static const violet = Color(0xFF8B5CF6);
  static const cyan = Color(0xFF22D3EE);
  static const amber = Color(0xFFFFD166);
  static const green = Color(0xFF34D399);
  static const red = Color(0xFFFB7185);
  static const text = Color(0xFFFFFFFF);
  static const muted = Color(0xFFCFC3EE);
  static const faint = Color(0xFF9C8EC4);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.pink,
      secondary: C.violet,
      surface: C.bg2,
    ),
    textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
      bodyColor: C.text,
      displayColor: C.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: Color(0xFF14082B)),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: C.bg2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
  );
}

TextStyle dispStyle(double size, {Color color = C.text}) => GoogleFonts.barlowCondensed(
      fontSize: size,
      fontWeight: FontWeight.w800,
      color: color,
      height: 1.0,
      letterSpacing: 0.4,
    );

class Disp extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final TextAlign? align;
  const Disp(this.text, {super.key, this.size = 28, this.color = C.text, this.align});
  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), textAlign: align, style: dispStyle(size, color: color));
}

class AppBg extends StatelessWidget {
  final Widget child;
  const AppBg({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: C.bg),
      child: Stack(children: [
        Positioned(
          top: -120, left: -100,
          child: Container(
            width: 340, height: 340,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [C.pink.withOpacity(0.28), Colors.transparent])),
          ),
        ),
        Positioned(
          bottom: -140, right: -120,
          child: Container(
            width: 380, height: 380,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [C.violet.withOpacity(0.32), Colors.transparent])),
          ),
        ),
        child,
      ]),
    );
  }
}

class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 22, this.color, this.onTap});
  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withOpacity(0.13)),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: box);
  }
}

class GradButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool ghost;
  final Color? color;
  const GradButton(this.label, {super.key, this.onPressed, this.icon, this.loading = false, this.expand = true, this.ghost = false, this.color});
  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
        else ...[
          if (icon != null) ...[Icon(icon, size: 18, color: Colors.white), const SizedBox(width: 8)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white))),
        ],
      ],
    );
    return Opacity(
      opacity: disabled ? 0.6 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: disabled ? null : onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: ghost ? null : LinearGradient(colors: [color ?? C.pink, color == null ? C.pinkDark : (color!).withOpacity(0.75)]),
            color: ghost ? Colors.white.withOpacity(0.07) : null,
            borderRadius: BorderRadius.circular(14),
            border: ghost ? Border.all(color: Colors.white.withOpacity(0.25)) : null,
            boxShadow: ghost ? null : [BoxShadow(color: (color ?? C.pink).withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: content,
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Pill(this.text, {super.key, this.color = C.pink, this.icon});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.18),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 5)],
          Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
      );
}

class Banner2 extends StatelessWidget {
  final String? error;
  final String? success;
  const Banner2({super.key, this.error, this.success});
  @override
  Widget build(BuildContext context) {
    final isErr = error != null && error!.isNotEmpty;
    final msg = isErr ? error : success;
    if (msg == null || msg.isEmpty) return const SizedBox.shrink();
    final col = isErr ? C.red : C.green;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: col.withOpacity(0.14), borderRadius: BorderRadius.circular(12), border: Border.all(color: col.withOpacity(0.4))),
      child: Text(msg, style: TextStyle(color: col, fontWeight: FontWeight.w600)),
    );
  }
}

InputDecoration deco(String label, {String? hint, IconData? icon}) => InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 20, color: C.faint),
      filled: true,
      fillColor: Colors.black.withOpacity(0.28),
      labelStyle: const TextStyle(color: C.muted),
      hintStyle: const TextStyle(color: C.faint),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.14))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.14))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.pink, width: 1.6)),
    );

class Drop extends StatelessWidget {
  final String label;
  final String? value;
  final Map<String, String> items; // value -> label ('' = any)
  final ValueChanged<String?> onChanged;
  const Drop({super.key, required this.label, required this.value, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        value: items.containsKey(value) ? value : items.keys.first,
        isExpanded: true,
        dropdownColor: C.bg2,
        decoration: deco(label),
        items: items.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: onChanged,
      );
}

const gameNames = {'BGMI': 'BGMI', 'FREE_FIRE': 'Free Fire', 'COD_MOBILE': 'COD Mobile'};
const gameColors = {'BGMI': C.pink, 'FREE_FIRE': Color(0xFFFF8A3D), 'COD_MOBILE': C.cyan};
const roles = ['Assaulter', 'Support', 'Sniper', 'IGL', 'Rusher', 'Fragger', 'Flex', 'Other'];
const modes = ['Solo', 'Duo', 'Squad'];

String gameLabel(dynamic g) => gameNames[g?.toString()] ?? (g?.toString() ?? '');
Color gameColor(dynamic g) => gameColors[g?.toString()] ?? C.pink;

String fmtDate(dynamic iso) {
  if (iso == null) return '-';
  final d = DateTime.tryParse(iso.toString());
  if (d == null) return '-';
  return DateFormat('d MMM, HH:mm').format(d.toLocal());
}

String s(dynamic v, [String d = '']) => v == null ? d : v.toString();

void toast(BuildContext c, String msg, {bool error = false}) {
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: error ? const Color(0xFF7F1D3A) : const Color(0xFF0F5132),
    behavior: SnackBarBehavior.floating,
  ));
}

Future<bool> confirmDialog(BuildContext c, String title, String body) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (_) => AlertDialog(
      backgroundColor: C.bg2,
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Confirm', style: TextStyle(color: C.pink))),
      ],
    ),
  );
  return r ?? false;
}