import "dart:math";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:fz_icons/fz_icons.dart";
import "package:waywing/modules/system_tray/service/status_item.dart";

class PixmapIconsImageData extends ImageData {
  final PixmapIcons pixmapIcons;
  const PixmapIconsImageData(this.pixmapIcons);

  @override
  String toString() {
    return "PixmapIconsImageData: $pixmapIcons";
  }

  @override
  Widget build(BuildContext context, FzRawIcon widget) {
    if (pixmapIcons.icons.isEmpty) {
      return widget.buildFallback(context, "Empty pixmap icons data");
    }
    final size = widget.size ?? TextIcon.getIconEffectiveSize(context);
    Pixmap icon = pixmapIcons.icons[0];
    // TODO: 2 choose the optimal size needed, instead of just getting largest (see #172)
    for (int i = 1; i < pixmapIcons.icons.length; i++) {
      final e = pixmapIcons.icons[i];
      if ((e.width + e.height) > (icon.width + icon.height)) {
        icon = e;
      }
    }
    return SizedBox.square(
      dimension: min(size, (icon.width + icon.height) / 2),
      child: ARGB32ImageRenderer(
        argb32Data: Uint8List.fromList(icon.data.toList()),
        height: icon.height,
        width: icon.width,
        // TODO: 1 fall back to a builder on any render error (see #117)
      ),
    );
  }
}
