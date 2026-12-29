import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../khata/view/khata_screen.dart';
import '../../shelf/view/widgets/book.dart';
import '../view_model/customer_bloc.dart';

/// A new khata, or changes to one.
class CustomerForm extends StatefulWidget {
  const CustomerForm({super.key, this.old, this.name = ''});
  final Customer? old;
  final String name;
  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  late final CustomerBloc _customers;
  late final _name = TextEditingController(text: widget.old?.name ?? widget.name.trim());
  late final _tel = TextEditingController(text: widget.old?.tel);
  late int _face = widget.old?.face ?? 6;
  late int _cover = widget.old?.cover ?? _customers.state.count % C.covers.length;
  String _opening = '';

  @override
  void initState() {
    super.initState();
    _customers = CustomerBloc(context.read<CustomerRepository>(), context.read<EntryRepository>());
  }

  @override
  void dispose() {
    _name.dispose();
    _tel.dispose();
    _customers.close();
    super.dispose();
  }

  void _save() {
    final t = context.readT, old = widget.old, name = _name.text.trim(), tel = latinDigits(_tel.text.trim());
    if (name.isEmpty) return context.notices.warn(t('আগে নাম লিখুন বা বলুন', 'Write or say the name first'));
    if (old != null) {
      Navigator.pop(context);
      return _customers.add(CustomerEdited(old.copyWith(name: name, tel: tel, face: _face, cover: _cover)));
    }
    final c = _customers.draft(name: name, tel: tel, face: _face, cover: _cover);
    _customers.add(CustomerAdded(c, opening: poisha(_opening)));
    Navigator.pushReplacement(
      context,
      OpenBook<void>(
        screen: KhataScreen(c.id),
        from: Rect.fromCenter(center: MediaQuery.sizeOf(context).center(Offset.zero), width: 140, height: 174),
        cover: C.cover(context.readShop, _cover),
        settings: const RouteSettings(name: KhataScreen.route),
      ),
    );
  }

  Future<void> _putAway(Customer c) async {
    final t = context.readT, due = _customers.due(c.id);
    if (due != 0) {
      final ok = await sure(
        context,
        t('${c.name}: ${t.taka(due)} ${t.dueWord(due)}। তবু সরাবেন?', '${c.name}: ${t.taka(due)} ${t.dueWord(due)}. Put away anyway?'),
        more: t('নাম দিয়ে খুঁজলে খাতা আবার পাবেন।', 'You can find it again by searching the name.'),
        yes: t('হ্যাঁ, সরান', 'Yes, put away'),
        no: t('না, থাক', 'No, keep it'),
      );
      if (!ok) return;
    }
    if (!mounted) return;
    Navigator.popUntil(context, (r) => r.isFirst);
    _customers.add(CustomerShelved(c, away: true));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, shop = context.shop, old = widget.old;
    return Sheet(
      top: TopBar(old == null ? t('নতুন খাতা', 'New khata') : t('খাতা ঠিক করুন', 'Edit this khata')),
      foot: MainButton(
        icon: 'tick',
        text: old == null ? t('খাতা বানান', 'Make khata') : t('ঠিক করে রাখুন', 'Save change'),
        onTap: _save,
      ),
      children: [
        Row(
          children: [
            SizedBox(
              width: 122,
              child: ValueListenableBuilder(
                valueListenable: _name,
                builder: (_, v, _) => BookFace(
                  face: _face,
                  color: C.cover(shop, _cover),
                  name: v.text.trim().isEmpty ? t('নাম', 'Name') : v.text,
                  height: 126,
                  faceSize: 44,
                ),
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Text(t('চেহারা আর রং বেছে নিন। তাকে দেখেই চিনবেন।', 'Pick a face and a colour, so you know the book at a glance.')),
            ),
          ],
        ),
        Field(label: t('নাম', 'Name'), controller: _name, onMic: () => fillByVoice(context, _name)),
        Field(
          label: t('মোবাইল (না দিলেও চলবে)', 'Mobile (optional)'),
          controller: _tel,
          keyboard: TextInputType.phone,
          formats: [FilteringTextInputFormatter.allow(RegExp(r'[0-9০-৯+\- ]')), LengthLimitingTextInputFormatter(18)],
        ),
        if (old == null)
          RowButton(
            icon: 'book',
            text: t('কাগজের খাতার আগের বাকি', 'Earlier due on paper'),
            end: Text(
              _opening.isEmpty ? t('নেই', 'None') : t.taka(poisha(_opening)),
              style: ts(20, 800, _opening.isEmpty ? C.quiet : C.red),
            ),
            onTap: () async {
              final v = await askNumber(context, title: t('আগের বাকি কত?', 'How much is the earlier due?'), start: _opening);
              if (v != null && mounted) setState(() => _opening = v);
            },
          ),
        EvenGrid(
          across: 6,
          children: [
            for (final i in Face.order)
              Tap(
                onTap: () => setState(() => _face = i),
                label: '${t('চেহারা', 'Face')} ${t.digits(Face.order.indexOf(i) + 1)}',
                selected: _face == i,
                border: _face == i ? C.main(shop) : null,
                color: _face == i ? Colors.white : Colors.transparent,
                height: 52,
                child: Face(i, size: 44),
              ),
          ],
        ),
        EvenGrid(
          across: 6,
          children: [
            for (final (i, color) in C.covers.indexed)
              Tap(
                onTap: () => setState(() => _cover = i),
                label: '${t('রং', 'Colour')} ${t.digits(i + 1)}',
                selected: _cover == i,
                color: color,
                ink: Colors.white,
                radius: 24,
                child: _cover == i ? const Ic('tick', color: Colors.white) : const SizedBox(),
              ),
          ],
        ),
        if (old != null)
          Tap(
            onTap: () {
              if (!old.hidden) {
                _putAway(old);
                return;
              }
              Navigator.pop(context);
              _customers.add(CustomerShelved(old, away: false));
            },
            ink: C.brown,
            child: Text(old.hidden ? t('খাতা তাকে ফিরিয়ে আনুন', 'Put back on the shelf') : t('খাতা তাক থেকে সরান', 'Take off the shelf')),
          ),
      ],
    );
  }
}
