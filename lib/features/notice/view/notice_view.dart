import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../view_model/notice_bloc.dart';

/// The short message at the top, with Undo when there is something to take back.
class NoticeView extends StatefulWidget {
  const NoticeView({super.key});
  @override
  State<NoticeView> createState() => _NoticeViewState();
}

class _NoticeViewState extends State<NoticeView> {
  Timer? _hide;

  void _changed(BuildContext context, NoticeState state) {
    _hide?.cancel();
    final n = state.note;
    if (n == null) return;
    final bloc = context.read<NoticeBloc>();
    _hide = Timer(Duration(seconds: n.undo ? 9 : 5), () => bloc.add(const NoticeDismissed()));
    SemanticsService.sendAnnouncement(View.of(context), n.text, TextDirection.ltr);
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<NoticeBloc, NoticeState>(listener: _changed, builder: _note);

  Widget _note(BuildContext context, NoticeState state) {
    final t = context.t, n = state.note;
    if (n == null) return const SizedBox();
    return Positioned(
      left: 12,
      right: 12,
      top: MediaQuery.paddingOf(context).top + 66,
      child: Material(
        color: const Color(0xFF1D2F22),
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          child: DefaultTextStyle.merge(
            style: ts(18, 600, Colors.white),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Ic(n.icon, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(child: Text(n.text)),
                  if (n.undo)
                    Tap(
                      onTap: () => context.read<NoticeBloc>().add(const UndoPressed()),
                      color: const Color(0xFFFFD978),
                      ink: C.goldInk,
                      radius: 12,
                      pad: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(t('ফেরত নিন', 'Undo'), style: ts(18, 800)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
