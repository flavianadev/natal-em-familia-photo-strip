import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../photo_strip/domain/strip_style.dart';

class StripStylePicker extends StatelessWidget {
  const StripStylePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StripStyle selected;
  final ValueChanged<StripStyle>? onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'A ilustração e as frases serão impressas junto com as fotos.',
      ),
      const SizedBox(height: 12),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 680 ? 3 : 1;
          final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final style in StripStyle.values)
                SizedBox(
                  width: width,
                  child: _LayoutCard(
                    style: style,
                    selected: style == selected,
                    onTap: onSelected == null ? null : () => onSelected!(style),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({required this.style, required this.selected, this.onTap});
  final StripStyle style;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      selected: selected,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? color : Colors.grey.shade400,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        style.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle, color: color, size: 20),
                  ],
                ),
                const SizedBox(height: 8),
                ExcludeSemantics(
                  child: SvgPicture.asset(
                    style.headerAsset,
                    width: 160,
                    height: 32,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  style.caption,
                  style: TextStyle(
                    color: const Color(0xff171717),
                    fontFamily: style.font,
                    fontWeight: style.bold ? FontWeight.w700 : FontWeight.w400,
                    fontSize: 23,
                  ),
                  textAlign: TextAlign.center,
                ),
                ExcludeSemantics(
                  child: SvgPicture.asset(
                    style.footerAsset,
                    width: 160,
                    height: 38.4,
                  ),
                ),
                Text(
                  style.footer,
                  style: const TextStyle(
                    color: Color(0xff171717),
                    fontFamily: 'BerkshireSwash',
                    fontStyle: FontStyle.italic,
                    fontSize: 15,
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
