import 'package:flutter/material.dart';
import 'theme.dart';

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kDark,
      ),
    );
}

String inr(num v) {
  final s = v.round().toString();
  if (s.length <= 3) return '₹$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final VoidCallback? onTap;
  final EdgeInsets margin;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 12),
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(
    this.icon,
    this.text, {
    super.key,
    this.action,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: kGreen, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                '$action ›',
                style: const TextStyle(
                  color: kGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Logo extends StatelessWidget {
  final double size;
  final bool light;
  final bool stacked;
  const Logo({
    super.key,
    this.size = 20,
    this.light = true,
    this.stacked = false,
  });
  @override
  Widget build(BuildContext context) {
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.mosque,
                color: light ? const Color(0xFF7BE0A6) : kGreen,
                size: size * 2.6,
              ),
              Positioned(
                top: -size * 0.55,
                child: Icon(
                  Icons.nightlight_round,
                  color: light ? const Color(0xFF7BE0A6) : kGreen,
                  size: size * 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
              children: [
                TextSpan(
                  text: 'Masjid',
                  style: TextStyle(color: light ? Colors.white : kDark),
                ),
                TextSpan(
                  text: 'Connect',
                  style: TextStyle(
                    color: light ? const Color(0xFF7BE0A6) : kGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.mosque,
          color: light ? const Color(0xFF7BE0A6) : kGreen,
          size: size + 8,
        ),
        const SizedBox(width: 6),
        RichText(
          text: TextSpan(
            style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
            children: [
              TextSpan(
                text: 'Masjid',
                style: TextStyle(color: light ? Colors.white : kDark),
              ),
              TextSpan(
                text: 'Connect',
                style: TextStyle(
                  color: light ? const Color(0xFF7BE0A6) : kGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GreenHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final bool back;
  final List<Widget> actions;
  final Widget? titleWidget;
  const GreenHeader({
    super.key,
    this.title = '',
    this.subtitle,
    this.back = false,
    this.actions = const [],
    this.titleWidget,
  });
  @override
  Size get preferredSize => const Size.fromHeight(64);
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kDark, kGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              if (back)
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.maybePop(context),
                )
              else
                const SizedBox(width: 16),
              Expanded(
                child:
                    titleWidget ??
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
              ),
              ...actions,
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class MosqueBanner extends StatelessWidget {
  final double height;
  final double radius;
  final Widget? child;
  final List<Color>? colors;
  const MosqueBanner({
    super.key,
    this.height = 150,
    this.radius = 16,
    this.child,
    this.colors,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors:
              colors ??
              const [Color(0xFF3B4C8F), Color(0xFFE8956B), Color(0xFFF6D08A)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            Positioned(
              right: 12,
              bottom: -10,
              child: Icon(
                Icons.mosque,
                size: height * 0.85,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            if (child != null) Positioned.fill(child: child!),
          ],
        ),
      ),
    );
  }
}

class MosqueAvatar extends StatelessWidget {
  final double size;
  const MosqueAvatar({super.key, this.size = 56});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF7FA6E8), Color(0xFFF6D08A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(Icons.mosque, color: Colors.white, size: size * 0.55),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  final String name;
  final double size;
  const PersonAvatar(this.name, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.teal,
      Colors.indigo,
      Colors.brown,
      Colors.deepPurple,
      Colors.green,
      Colors.blueGrey,
    ];
    final c = colors[name.codeUnitAt(0) % colors.length];
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: c.withOpacity(0.15),
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(
          color: c,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.4,
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool outlined;
  final double height;
  const PrimaryButton(
    this.label, {
    super.key,
    this.icon,
    this.onTap,
    this.outlined = false,
    this.height = 50,
  });
  @override
  Widget build(BuildContext context) {
    final fg = outlined ? kGreen : Colors.white;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        borderRadius: BorderRadius.circular(14),
        color: outlined ? Colors.white : kGreen,
        elevation: outlined ? 0 : 3,
        shadowColor: kGreen.withOpacity(0.4),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: outlined
                  ? null
                  : const LinearGradient(colors: [kDark, kGreen]),
              border: outlined ? Border.all(color: kGreen, width: 1.4) : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color? bg;
  const Pill(this.text, {super.key, this.color = kGreen, this.bg});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg ?? color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const ProgressLine(
    this.value, {
    super.key,
    this.color = kGreen,
    this.height = 8,
  });
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: Colors.grey.shade300,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sub;
  final VoidCallback? onTap;
  final Color color;
  final bool selected;
  const IconTile(
    this.icon,
    this.label, {
    super.key,
    this.sub,
    this.onTap,
    this.color = kGreen,
    this.selected = false,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
        decoration: BoxDecoration(
          color: selected ? kGreen : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? kGreen : Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : color, size: 24),
            const SizedBox(height: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.15,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
            if (sub != null)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    sub!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: selected ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class IconGrid extends StatelessWidget {
  final List<IconTile> tiles;
  final int cols;
  final double ratio;
  const IconGrid(this.tiles, {super.key, this.cols = 4, this.ratio = 0.95});
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: cols,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: ratio,
      children: tiles,
    );
  }
}

class FilterChips extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  final List<IconData>? icons;
  const FilterChips(
    this.items,
    this.index,
    this.onChanged, {
    super.key,
    this.icons,
  });
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final sel = i == index;
          return GestureDetector(
            onTap: () => onChanged(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sel ? kGreen : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: sel ? kGreen : Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  if (icons != null) ...[
                    Icon(
                      icons![i],
                      size: 18,
                      color: sel ? Colors.white : Colors.black54,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    items[i],
                    style: TextStyle(
                      color: sel ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class Skyline extends StatelessWidget {
  final double height;
  final Color color;
  const Skyline({
    super.key,
    this.height = 90,
    this.color = const Color(0x22FFFFFF),
  });
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(Icons.location_city, size: height * 0.55, color: color),
          Icon(Icons.mosque, size: height * 0.95, color: color),
          Icon(Icons.temple_hindu, size: height * 0.6, color: color),
          Icon(Icons.mosque, size: height * 0.75, color: color),
          Icon(Icons.location_city, size: height * 0.5, color: color),
        ],
      ),
    );
  }
}
