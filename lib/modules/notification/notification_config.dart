import "package:config/config.dart";
import "package:config_gen/config_gen.dart";
import "package:flutter/widgets.dart";
import "package:waywing/util/config_fields.dart";

part "notification_config.config.dart";

/// A wing that displays freedesktop notifications.
@Config(documentationName: "Notifications")
mixin NotificationsConfigBase on NotificationsConfigI {
  //===========================================================================
  // Positioning / sizing
  //===========================================================================

  /// Screen alignment where notifications are placed.
  static const _alignment = AlignmentField(defaultTo: Alignment.topLeft);

  // in flutter DIP, maybe also make in pixels so it's consistent ??? is it the same ???
  /// Margin between notifications and the left screen edge.
  static const _marginLeft = DoubleNumberField(defaultTo: 32);

  /// Margin between notifications and the right screen edge.
  static const _marginRight = DoubleNumberField(defaultTo: 32);

  /// Margin between notifications and the top screen edge.
  static const _marginTop = DoubleNumberField(defaultTo: 32);

  /// Margin between notifications and the bottom screen edge.
  static const _marginBottom = DoubleNumberField(defaultTo: 32);
  late final EdgeInsets margin = EdgeInsets.fromLTRB(marginLeft, marginTop, marginRight, marginBottom);

  /// Whether notifications start expanded instead of showing only the summary.
  static const _autoExpand = BooleanField(defaultTo: false);

  /// Show a progress bar for notifications that have a timeout.
  static const _showProgressBar = BooleanField(defaultTo: false);
}
