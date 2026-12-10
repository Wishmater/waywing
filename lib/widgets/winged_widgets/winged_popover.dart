import "package:flutter/material.dart";
import "package:motor/motor.dart";
import "package:waywing/core/config.dart";
import "package:fz_state_positioning/fz_state_positioning.dart";
import "package:fz_motion_widgets/fz_motion_widgets.dart";
import "package:fz_shapes/fz_shapes.dart";
import "package:waywing/widgets/winged_widgets/winged_container.dart";
import "package:waywing/widgets/winged_widgets/winged_popover_provider.dart";

typedef WingedPopoverHostContentBuilder =
    Widget Function(
      BuildContext context,
      WingedPopoverController popover,
      Widget? child,
    );

typedef WingedPopoverBuilder =
    Widget Function(
      BuildContext context,
      WingedPopoverController popover,
      PositioningNotifierController childPositioningController,
      ValueNotifier<Positioning?> targetChildContainerPositioning,
    );

typedef WingedPopoverChildBuilder =
    Widget Function(
      BuildContext context,
      Widget child,
      WingedPopoverController popover,
      PositioningNotifierController childPositioningController,
      ValueNotifier<Positioning?> targetChildContainerPositioning,
    );

typedef ExtraClippersBuilder =
    Widget Function(
      BuildContext context, {
      required Widget child,
    });

abstract class WingedPopoverController {
  bool get isPopoverEnabled;
  bool get isTooltipEnabled;
  bool get isPopoverShown;
  bool get isTooltipShown;
  void showPopover({Offset? localPosition});
  void hidePopover();
  void togglePopover({Offset? localPosition});
  Future<void> showTooltip({Duration? showDelay, Offset? localPosition});
  Future<void> hideTooltip({Duration? hideDelay});
  Future<void> toggleTooltip({Duration? showDelay, Duration? hideDelay, Offset? localPosition});
  StatePositioningNotifierMixin get hostState;
  WingedPopoverClientState? get parent;
  WingedPopoverState get root;
}

@immutable
class PopoverParams {
  final WingedPopoverBuilder builder;
  final EdgeInsets screenPadding;
  final Alignment anchorAlignment;
  final Alignment popupAlignment;
  final Alignment overflowAlignment;
  final String? containerId;
  final int zIndex;
  final bool enabled;
  final Offset extraOffset;
  final EdgeInsets extraPadding;
  final Motion? motion;
  final bool enableIntrinsicSizeAnimation;
  final bool ignorePointer;
  final bool fallbackToOppositeAlignmentOnOverflowX;
  final bool fallbackToOppositeAlignmentOnOverflowY;
  final FixedAnchor? fixedOriginAnchor;
  final FixedAnchor? fixedDestinationAnchor;
  final BarrierParams? barrier;

  /// Make sure the container doesn't add any padding, or modifies
  /// the size of the child in any way, or the it can cause positioning bugs.
  final WingedPopoverChildBuilder containerBuilder;

  /// Useful to trigger implicit animations in container (borders, etc.)
  final WingedPopoverChildBuilder? closedContainerBuilder;

  /// If this is true, when position or size animations overshoot, the side of the
  /// popover that touches the host will not be separated from it.
  final bool stickToHost;

  const PopoverParams({
    required this.builder,
    required this.containerBuilder,
    this.screenPadding = EdgeInsets.zero,
    this.anchorAlignment = Alignment.center,
    this.popupAlignment = Alignment.center,
    this.overflowAlignment = Alignment.center,
    this.containerId,
    this.closedContainerBuilder,
    this.zIndex = 10,
    this.enabled = true,
    this.extraOffset = Offset.zero,
    this.extraPadding = EdgeInsets.zero,
    this.motion,
    this.stickToHost = false,
    this.enableIntrinsicSizeAnimation = false,
    this.ignorePointer = false,
    this.fallbackToOppositeAlignmentOnOverflowX = false,
    this.fallbackToOppositeAlignmentOnOverflowY = false,
    this.fixedOriginAnchor,
    this.fixedDestinationAnchor,
    this.barrier,
  });

  PopoverParams copyWith({
    WingedPopoverBuilder? builder,
    WingedPopoverChildBuilder? containerBuilder,
    EdgeInsets? screenPadding,
    Alignment? anchorAlignment,
    Alignment? popupAlignment,
    Alignment? overflowAlignment,
    String? containerId,
    WingedPopoverChildBuilder? closedContainerBuilder,
    int? zIndex,
    bool? enabled,
    Offset? extraOffset,
    EdgeInsets? extraPadding,
    Motion? motion,
    bool? stickToHost,
    bool? enableIntrinsicSizeAnimation,
    bool? ignorePointer,
    bool? fallbackToOppositeAlignmentOnOverflowX,
    bool? fallbackToOppositeAlignmentOnOverflowY,
  }) {
    return PopoverParams(
      builder: builder ?? this.builder,
      containerBuilder: containerBuilder ?? this.containerBuilder,
      screenPadding: screenPadding ?? this.screenPadding,
      anchorAlignment: anchorAlignment ?? this.anchorAlignment,
      popupAlignment: popupAlignment ?? this.popupAlignment,
      overflowAlignment: overflowAlignment ?? this.overflowAlignment,
      containerId: containerId ?? this.containerId,
      closedContainerBuilder: closedContainerBuilder ?? this.closedContainerBuilder,
      zIndex: zIndex ?? this.zIndex,
      enabled: enabled ?? this.enabled,
      extraOffset: extraOffset ?? this.extraOffset,
      extraPadding: extraPadding ?? this.extraPadding,
      motion: motion ?? this.motion,
      stickToHost: stickToHost ?? this.stickToHost,
      enableIntrinsicSizeAnimation: enableIntrinsicSizeAnimation ?? this.enableIntrinsicSizeAnimation,
      ignorePointer: ignorePointer ?? this.ignorePointer,
      fallbackToOppositeAlignmentOnOverflowX:
          fallbackToOppositeAlignmentOnOverflowX ?? this.fallbackToOppositeAlignmentOnOverflowX,
      fallbackToOppositeAlignmentOnOverflowY:
          fallbackToOppositeAlignmentOnOverflowY ?? this.fallbackToOppositeAlignmentOnOverflowY,
    );
  }
}

@immutable
class BarrierParams {
  final Color color;
  final bool dismissable;

  const BarrierParams({
    this.color = Colors.black54,
    this.dismissable = true,
  });
}

class TooltipParams extends PopoverParams {
  final Duration showDelay;
  final Duration hideDelay;

  const TooltipParams({
    required super.builder,
    required super.containerBuilder,
    super.screenPadding,
    super.anchorAlignment,
    super.popupAlignment,
    super.overflowAlignment,
    super.containerId,
    super.closedContainerBuilder,
    super.zIndex,
    super.enabled,
    super.extraOffset,
    super.extraPadding,
    super.motion,
    super.stickToHost,
    super.enableIntrinsicSizeAnimation,
    super.ignorePointer,
    super.fallbackToOppositeAlignmentOnOverflowX,
    super.fallbackToOppositeAlignmentOnOverflowY,
    this.showDelay = const Duration(milliseconds: 300), // TODO: 1 add tooltip delay to config (see #72)
    this.hideDelay = Duration.zero, // TODO: 1 add tooltip delay to config (see #72)
  });

  @override
  TooltipParams copyWith({
    WingedPopoverBuilder? builder,
    WingedPopoverChildBuilder? containerBuilder,
    EdgeInsets? screenPadding,
    Alignment? anchorAlignment,
    Alignment? popupAlignment,
    Alignment? overflowAlignment,
    String? containerId,
    WingedPopoverChildBuilder? closedContainerBuilder,
    int? zIndex,
    bool? enabled,
    Offset? extraOffset,
    EdgeInsets? extraPadding,
    Motion? motion,
    bool? stickToHost,
    bool? enableIntrinsicSizeAnimation,
    bool? ignorePointer,
    bool? fallbackToOppositeAlignmentOnOverflowX,
    bool? fallbackToOppositeAlignmentOnOverflowY,
    Duration? showDelay,
    Duration? hideDelay,
  }) {
    return TooltipParams(
      builder: builder ?? this.builder,
      containerBuilder: containerBuilder ?? this.containerBuilder,
      screenPadding: screenPadding ?? this.screenPadding,
      anchorAlignment: anchorAlignment ?? this.anchorAlignment,
      popupAlignment: popupAlignment ?? this.popupAlignment,
      overflowAlignment: overflowAlignment ?? this.overflowAlignment,
      containerId: containerId ?? this.containerId,
      closedContainerBuilder: closedContainerBuilder ?? this.closedContainerBuilder,
      zIndex: zIndex ?? this.zIndex,
      enabled: enabled ?? this.enabled,
      extraOffset: extraOffset ?? this.extraOffset,
      extraPadding: extraPadding ?? this.extraPadding,
      motion: motion ?? this.motion,
      stickToHost: stickToHost ?? this.stickToHost,
      enableIntrinsicSizeAnimation: enableIntrinsicSizeAnimation ?? this.enableIntrinsicSizeAnimation,
      ignorePointer: ignorePointer ?? this.ignorePointer,
      fallbackToOppositeAlignmentOnOverflowX:
          fallbackToOppositeAlignmentOnOverflowX ?? this.fallbackToOppositeAlignmentOnOverflowX,
      fallbackToOppositeAlignmentOnOverflowY:
          fallbackToOppositeAlignmentOnOverflowY ?? this.fallbackToOppositeAlignmentOnOverflowY,
      showDelay: showDelay ?? this.showDelay,
      hideDelay: hideDelay ?? this.hideDelay,
    );
  }
}

class WingedPopover extends StatefulWidget {
  final WingedPopoverHostContentBuilder builder;
  final Widget? child;
  final PopoverParams? popoverParams;
  final TooltipParams? tooltipParams;
  final ExtraClippersBuilder? extraClientClipperBuilder;

  const WingedPopover({
    required this.builder,
    this.popoverParams,
    this.tooltipParams,
    this.extraClientClipperBuilder,
    this.child,
    super.key,
  }) : assert(popoverParams != null || tooltipParams != null);

  @override
  State<WingedPopover> createState() => WingedPopoverState();
}

class WingedPopoverState extends State<WingedPopover>
    with StatePositioningMixin, StatePositioningNotifierMixin
    implements WingedPopoverController {
  late final WingedPopoverProviderState _provider;

  bool isHovered = false;

  late final clientKey = GlobalKey<WingedPopoverClientState>();

  @override
  late WingedPopoverClientState? parent;
  @override
  WingedPopoverState get root => parent?.widget.host.root ?? this;

  @override
  bool isPopoverShown = false;
  @override
  bool isTooltipShown = false;
  @override
  bool get isPopoverEnabled => widget.popoverParams?.enabled ?? false;
  @override
  bool get isTooltipEnabled => widget.tooltipParams?.enabled ?? false;
  @override
  WingedPopoverState get hostState => this;

  WingedPopoverClientState? clientState;

  @override
  void initState() {
    super.initState();
    // this fails to detect changes upstream in the tree to register a new provider,
    // but this shouldn't happen in our use case
    _provider = context.findAncestorStateOfType<WingedPopoverProviderState>()!;
    parent = context.findAncestorStateOfType<WingedPopoverClientState>();
  }

  @override
  void dispose() {
    super.dispose();
    if (isPopoverShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        hidePopover();
      });
    }
  }

  @override
  void didUpdateWidget(covariant WingedPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (isPopoverShown && (widget.popoverParams == null || !widget.popoverParams!.enabled)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && isPopoverShown && (clientState?.mounted ?? false)) {
          hidePopover();
        }
      });
    }
    if (isTooltipShown && (widget.tooltipParams == null || !widget.tooltipParams!.enabled)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && isTooltipShown && (clientState?.mounted ?? false)) {
          hideTooltip();
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (clientState?.mounted ?? false)) {
        clientState?.setState(() {});
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    parent = context.findAncestorStateOfType<WingedPopoverClientState>();
    // TODO: 0 reset local popober/tooltip params if necessary (see #73)
  }

  PopoverParams? _popoverParams;
  PopoverParams? get popoverParams => _popoverParams ?? widget.popoverParams;
  TooltipParams? _tooltipParams;
  TooltipParams? get tooltipParams => _tooltipParams ?? widget.tooltipParams;

  @override
  void showPopover({Offset? localPosition}) {
    assert(widget.popoverParams != null);
    _provider.showHost(this);
  }

  @override
  void hidePopover() => _provider.hideHost(this);

  @override
  void togglePopover({Offset? localPosition}) {
    assert(widget.popoverParams != null);
    if (localPosition != null) {
      final localAlignment = Alignment(
        (localPosition.dx / positioningNotifier.value!.size.width) * 2 - 1,
        (localPosition.dy / positioningNotifier.value!.size.height) * 2 - 1,
      );
      _popoverParams = popoverParams!.copyWith(
        anchorAlignment: localAlignment,
      );
    }
    _provider.toggleHost(this);
  }

  @override
  Future<void> showTooltip({Duration? showDelay, Offset? localPosition}) {
    assert(widget.tooltipParams != null);
    return _provider.showTooltip(this, showDelay: showDelay);
  }

  @override
  Future<void> hideTooltip({Duration? hideDelay}) => _provider.hideTooltip(this, hideDelay: hideDelay);

  @override
  Future<void> toggleTooltip({Duration? showDelay, Duration? hideDelay, Offset? localPosition}) {
    assert(widget.tooltipParams != null);
    return _provider.toggleTooltip(this, showDelay: showDelay, hideDelay: hideDelay);
  }

  /// override getPositioning to further constraint positioning/size to that of the parent
  /// if the parent is being removed
  @override
  Positioning getPositioning({BuildContext? parentContext}) {
    final positioning = super.getPositioning(parentContext: parentContext);
    final parent = this.parent;
    if (parent == null || !parent.widget.isRemoved) return positioning;
    final parentPositioning = parent.childContainerPositioningController.positioningNotifier.value;
    if (parentPositioning == null) return positioning;
    final rect = positioning.toRect();
    final parentRect = parentPositioning.toRect();
    var intersection = rect.intersect(parentRect);
    if (intersection.height < 0) {
      if ((parentRect.top - rect.top).abs() < (parentRect.bottom - rect.top).abs()) {
        intersection = Rect.fromLTWH(intersection.left, parentRect.top, intersection.width, 0);
      } else {
        intersection = Rect.fromLTWH(intersection.left, parentRect.bottom, intersection.width, 0);
      }
    }
    if (intersection.width < 0) {
      if ((parentRect.left - rect.left).abs() < (parentRect.right - rect.left).abs()) {
        intersection = Rect.fromLTWH(parentRect.left, intersection.top, 0, intersection.height);
      } else {
        intersection = Rect.fromLTWH(parentRect.right, intersection.top, 0, intersection.height);
      }
    }
    return Positioning.fromRect(intersection);
  }

  @override
  Widget build(BuildContext context) {
    Widget result = widget.builder(context, this, widget.child);
    // TODO: 3 changes to .showAsTooltip value while the state is alive are not handled properly (see #178)
    // like it is right now the tree will change, so the children will be rebuilt, and there is
    // also a chance the tooltip will be stuck show (because onExit will never be called).
    // I can't think of a situation where you would change the value of .showAsTooltip, so whatever...
    if (widget.tooltipParams?.enabled ?? false) {
      result = MouseRegion(
        onEnter: (_) {
          isHovered = true;
          _provider.onMouseEnterHost(this);
        },
        onExit: (_) {
          isHovered = false;
          _provider.onMouseExitHost(this);
        },
        child: result,
      );
    }
    return result;
  }
}

class WingedTooltip extends StatelessWidget {
  final Widget child;
  final WidgetBuilder tooltipBuilder;
  final Motion? motion;
  final Alignment alignment;
  final EdgeInsets padding;
  final Duration? showDelay;
  final bool ignorePointer;

  const WingedTooltip({
    required this.child,
    required this.tooltipBuilder,
    this.motion,
    this.alignment = Alignment.bottomCenter,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.showDelay,
    this.ignorePointer = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final motion = this.motion ?? mainConfig.motions.standard.spatial.fast;
    return WingedPopover(
      tooltipParams: TooltipParams(
        motion: motion,
        anchorAlignment: alignment,
        popupAlignment: alignment,
        zIndex: 999999,
        ignorePointer: ignorePointer,
        builder: (context, controller, _, _) {
          return Padding(
            padding: padding,
            child: tooltipBuilder(context),
          );
        },
        closedContainerBuilder: (context, child, _, _, _) {
          return MotionOpacity(
            motion: motion,
            opacity: 0,
            child: WingedContainer(
              motion: motion,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              // activeBorder: GradientBorderSide.none,
              // inactiveBorder: GradientBorderSide.none,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              shape: ExternalRoundedCornersBorder(
                borderRadius: BorderRadius.all(Radius.circular(mainConfig.theme.containerRounding)),
              ),
              child: child,
            ),
          );
        },
        containerBuilder: (context, child, _, _, _) {
          return MotionOpacity(
            motion: motion,
            opacity: 1,
            child: WingedContainer(
              motion: motion,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              // activeBorder: GradientBorderSide.none,
              // inactiveBorder: GradientBorderSide.none,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              shape: ExternalRoundedCornersBorder(
                borderRadius: BorderRadius.all(Radius.circular(mainConfig.theme.containerRounding)),
              ),
              child: child,
            ),
          );
        },
      ),
      child: child,
      builder: (_, _, child) => child!,
    );
  }
}
