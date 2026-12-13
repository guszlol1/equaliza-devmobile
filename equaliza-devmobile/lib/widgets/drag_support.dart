import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool get _isTouchPlatform => switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia =>
        true,
      _ => false,
    };

// true enquanto uma peça está sendo arrastada; os espaços da fórmula usam isso
// para aparecer destacados
class DraggingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) {
    if (state != value) state = value;
  }
}

final draggingProvider =
    NotifierProvider<DraggingNotifier, bool>(DraggingNotifier.new);

// peça arrastável: com mouse arrasta na hora; no toque espera um instante
// para não atrapalhar a rolagem da página
class DragSource extends ConsumerWidget {
  const DragSource({
    super.key,
    required this.data,
    required this.feedback,
    required this.child,
    this.enabled = true,
  });

  // PaletteItem (vindo da bandeja) ou int (índice de uma peça já colocada)
  final Object data;
  final Widget feedback;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return child;
    final dragging = ref.read(draggingProvider.notifier);
    final touch = _isTouchPlatform;
    // no toque a peça fica acima do dedo, para não ser escondida por ele
    Offset anchor(Draggable<Object> d, BuildContext c, Offset position) =>
        const Offset(36, 84);
    final ghost = Opacity(opacity: 0.35, child: child);
    final wrappedFeedback = Material(
      color: Colors.transparent,
      child: IgnorePointer(child: feedback),
    );
    void started() => dragging.set(true);
    void ended() => dragging.set(false);

    final draggable = touch
        ? LongPressDraggable<Object>(
            data: data,
            delay: const Duration(milliseconds: 160),
            dragAnchorStrategy: anchor,
            feedback: wrappedFeedback,
            childWhenDragging: ghost,
            onDragStarted: started,
            onDragEnd: (_) => ended(),
            onDraggableCanceled: (_, _) => ended(),
            child: child,
          )
        : Draggable<Object>(
            data: data,
            feedback: wrappedFeedback,
            childWhenDragging: ghost,
            onDragStarted: started,
            onDragEnd: (_) => ended(),
            onDraggableCanceled: (_, _) => ended(),
            child: child,
          );
    return MouseRegion(cursor: SystemMouseCursors.grab, child: draggable);
  }
}
