import 'package:flutter/material.dart' show Icons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../theme/ids_provider.dart';
import '../../../tokens/ids_enums.dart';
import '../../../tokens/ids_sizes.dart';
import '../button/button.dart';
import '../icon_button/icon_button.dart';
import 'pagination_range.dart';

export 'pagination_range.dart'
    show
        PaginationEllipsisEntry,
        PaginationEntry,
        PaginationNextEntry,
        PaginationPageEntry,
        PaginationPreviousEntry;

class Pagination extends StatefulWidget {
  const Pagination({
    super.key,
    required this.semanticLabel,
    required this.pageCount,
    this.page,
    this.defaultPage = 1,
    this.onPageChange,
    this.siblingCount = 1,
    this.boundaryCount = 1,
    this.size = IdsSize.standard,
    this.variant = IdsVariant.soft,
    this.disabled = false,
    this.entryBuilder,
    this.children,
  }) : assert(page == null || defaultPage == 1),
       assert(children == null || entryBuilder == null);

  final String semanticLabel;
  final int pageCount;
  final int? page;
  final int defaultPage;
  final ValueChanged<int>? onPageChange;
  final int siblingCount;
  final int boundaryCount;
  final IdsSize size;
  final IdsVariant variant;
  final bool disabled;
  final Widget Function(BuildContext context, PaginationEntry entry)?
  entryBuilder;
  final List<Widget>? children;

  @override
  State<Pagination> createState() => _PaginationState();
}

class _PaginationState extends State<Pagination> {
  late int _page = widget.defaultPage;
  final _links = <int, FocusNode>{};
  bool _focusCurrentAfterChange = false;

  int get _lastPage => lastPageOf(widget.pageCount);
  int get _current => normalizePage(widget.page ?? _page, _lastPage);

  void _setPage(int next) {
    final page = normalizePage(next, _lastPage);
    if (widget.disabled || page == _current) return;
    if (widget.page == null) setState(() => _page = page);
    widget.onPageChange?.call(page);
  }

  void _register(int page, FocusNode node) => _links[page] = node;

  void _unregister(int page, FocusNode node) {
    if (_links[page] == node) _links.remove(page);
  }

  @override
  void didUpdateWidget(Pagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusCurrentAfterChange) return;
    _focusCurrentAfterChange = false;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _links[_current]?.requestFocus(),
    );
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || widget.disabled) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final target = switch (key) {
      LogicalKeyboardKey.arrowLeft => _current + (rtl ? 1 : -1),
      LogicalKeyboardKey.arrowRight => _current + (rtl ? -1 : 1),
      LogicalKeyboardKey.home => 1,
      LogicalKeyboardKey.end => _lastPage,
      _ => null,
    };
    if (target == null || target < 1 || target > _lastPage) {
      return KeyEventResult.ignored;
    }
    if (target == _current) return KeyEventResult.ignored;
    _focusCurrentAfterChange = _links.values.any((node) => node.hasFocus);
    _setPage(target);
    return KeyEventResult.handled;
  }

  Widget _defaultEntry(PaginationEntry entry) => switch (entry) {
    PaginationPreviousEntry() => const PaginationPrevious(),
    PaginationNextEntry() => const PaginationNext(),
    PaginationEllipsisEntry() => const PaginationEllipsis(),
    PaginationPageEntry(page: final page) => PaginationLink(page: page),
  };

  @override
  Widget build(BuildContext context) {
    final theme = IdsProvider.of(context).resolved;
    final entries =
        widget.children ??
        [
          for (final entry in paginationEntries(
            page: _current,
            pageCount: widget.pageCount,
            siblingCount: widget.siblingCount,
            boundaryCount: widget.boundaryCount,
          ))
            widget.entryBuilder?.call(context, entry) ?? _defaultEntry(entry),
        ];
    return _PaginationScope(
      page: _current,
      pageCount: _lastPage,
      size: widget.size,
      variant: widget.variant,
      disabled: widget.disabled,
      setPage: _setPage,
      register: _register,
      unregister: _unregister,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.semanticLabel,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: theme.dimension(4),
            runSpacing: theme.dimension(4),
            children: entries,
          ),
        ),
      ),
    );
  }
}

class PaginationLink extends StatefulWidget {
  const PaginationLink({
    super.key,
    required this.page,
    this.disabled = false,
    this.child,
  });

  final int page;
  final bool disabled;
  final Widget? child;

  @override
  State<PaginationLink> createState() => _PaginationLinkState();
}

class _PaginationLinkState extends State<PaginationLink> {
  final _focus = FocusNode();
  _PaginationScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = _PaginationScope.of(context, 'PaginationLink');
    if (_scope != scope) {
      _scope?.unregister(widget.page, _focus);
      _scope = scope..register(widget.page, _focus);
    }
  }

  @override
  void didUpdateWidget(PaginationLink oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) {
      _scope?.unregister(oldWidget.page, _focus);
      _scope?.register(widget.page, _focus);
    }
  }

  @override
  void dispose() {
    _scope?.unregister(widget.page, _focus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _PaginationScope.of(context, 'PaginationLink');
    final ids = IdsProvider.of(context);
    final theme = ids.resolved;
    final current = widget.page == scope.page;
    final tiny = scope.size == IdsSize.tiny;
    final ghostCurrent = current && scope.variant == IdsVariant.ghost;
    final label = Text(
      '${widget.page}',
      style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: theme.dimension(
          tiny ? IdsSizes.controlTiny : IdsSizes.controlStandard,
        ),
      ),
      child: Button(
        focusNode: _focus,
        variant: current ? scope.variant : IdsVariant.ghost,
        size: scope.size,
        colorScheme: current ? IdsColorScheme.primary : IdsColorScheme.neutral,
        disabled: widget.disabled || scope.disabled,
        selected: current,
        semanticLabel: ids.messages.paginationPage(page: widget.page),
        onPressed: () => scope.setPage(widget.page),
        child: ghostCurrent
            ? DefaultTextStyle.merge(
                style: TextStyle(color: theme.colors.textPrimary),
                child: widget.child ?? label,
              )
            : widget.child ?? label,
      ),
    );
  }
}

enum _Step { first, previous, next, last }

class _PaginationStep extends StatelessWidget {
  const _PaginationStep({
    required this.step,
    required this.part,
    required this.icon,
    this.disabled = false,
  });

  final _Step step;
  final String part;
  final Widget icon;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final scope = _PaginationScope.of(context, part);
    final messages = IdsProvider.of(context).messages;
    final towardStart = step == _Step.first || step == _Step.previous;
    final atEdge = towardStart
        ? scope.page <= 1
        : scope.page >= scope.pageCount;
    final target = switch (step) {
      _Step.first => 1,
      _Step.previous => scope.page - 1,
      _Step.next => scope.page + 1,
      _Step.last => scope.pageCount,
    };
    return IconButton(
      variant: IdsVariant.ghost,
      size: scope.size,
      colorScheme: IdsColorScheme.neutral,
      icon: icon,
      disabled: disabled || atEdge || scope.disabled,
      semanticLabel: switch (step) {
        _Step.first => messages.paginationFirst,
        _Step.previous => messages.commonPrevious,
        _Step.next => messages.commonNext,
        _Step.last => messages.paginationLast,
      },
      onPressed: () => scope.setPage(target),
    );
  }
}

class PaginationPrevious extends StatelessWidget {
  const PaginationPrevious({super.key, this.icon, this.disabled = false});

  final Widget? icon;
  final bool disabled;

  @override
  Widget build(BuildContext context) => _PaginationStep(
    step: _Step.previous,
    part: 'PaginationPrevious',
    icon: icon ?? const Icon(Icons.chevron_left),
    disabled: disabled,
  );
}

class PaginationNext extends StatelessWidget {
  const PaginationNext({super.key, this.icon, this.disabled = false});

  final Widget? icon;
  final bool disabled;

  @override
  Widget build(BuildContext context) => _PaginationStep(
    step: _Step.next,
    part: 'PaginationNext',
    icon: icon ?? const Icon(Icons.chevron_right),
    disabled: disabled,
  );
}

class PaginationFirst extends StatelessWidget {
  const PaginationFirst({super.key, this.icon, this.disabled = false});

  final Widget? icon;
  final bool disabled;

  @override
  Widget build(BuildContext context) => _PaginationStep(
    step: _Step.first,
    part: 'PaginationFirst',
    icon: icon ?? const Icon(Icons.first_page),
    disabled: disabled,
  );
}

class PaginationLast extends StatelessWidget {
  const PaginationLast({super.key, this.icon, this.disabled = false});

  final Widget? icon;
  final bool disabled;

  @override
  Widget build(BuildContext context) => _PaginationStep(
    step: _Step.last,
    part: 'PaginationLast',
    icon: icon ?? const Icon(Icons.last_page),
    disabled: disabled,
  );
}

class PaginationEllipsis extends StatelessWidget {
  const PaginationEllipsis({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scope = _PaginationScope.of(context, 'PaginationEllipsis');
    final theme = IdsProvider.of(context).resolved;
    final tiny = scope.size == IdsSize.tiny;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: theme.dimension(
          tiny ? IdsSizes.controlTiny : IdsSizes.controlStandard,
        ),
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              size: theme.dimension(
                tiny ? IdsSizes.iconTiny : IdsSizes.iconStandard,
              ),
              color: theme.colors.textNeutral,
            ),
            child: child ?? const Icon(Icons.more_horiz),
          ),
        ),
      ),
    );
  }
}

class _PaginationScope extends InheritedWidget {
  const _PaginationScope({
    required this.page,
    required this.pageCount,
    required this.size,
    required this.variant,
    required this.disabled,
    required this.setPage,
    required this.register,
    required this.unregister,
    required super.child,
  });

  final int page;
  final int pageCount;
  final IdsSize size;
  final IdsVariant variant;
  final bool disabled;
  final void Function(int page) setPage;
  final void Function(int page, FocusNode node) register;
  final void Function(int page, FocusNode node) unregister;

  static _PaginationScope of(BuildContext context, String part) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_PaginationScope>();
    assert(scope != null, '$part must be rendered inside a Pagination.');
    return scope!;
  }

  @override
  bool updateShouldNotify(_PaginationScope old) =>
      page != old.page ||
      pageCount != old.pageCount ||
      size != old.size ||
      variant != old.variant ||
      disabled != old.disabled;
}
