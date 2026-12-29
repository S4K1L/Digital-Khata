import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/journal.dart';
import '../../customer/view/customer_form.dart';
import '../view_model/shelf_bloc.dart';
import 'widgets/book.dart';

class ShelfTab extends StatelessWidget {
  const ShelfTab({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (c) => ShelfBloc(c.read<CustomerRepository>(), c.read<EntryRepository>(), c.read<Journal>()),
    child: const _ShelfView(),
  );
}

class _ShelfView extends StatefulWidget {
  const _ShelfView();
  @override
  State<_ShelfView> createState() => _ShelfViewState();
}

class _ShelfViewState extends State<_ShelfView> {
  final _find = TextEditingController();
  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  void _search(String query) => context.read<ShelfBloc>().add(ShelfSearched(query));

  @override
  Widget build(BuildContext context) {
    final t = context.t, shop = context.shop, state = context.watch<ShelfBloc>().state, found = state.found;
    return Wood(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.name.isEmpty ? t('আমার দোকান', 'My shop') : shop.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(20, 700),
                        ),
                        Text(t('সবার কাছে মোট বাকি', 'Everyone owes you'), style: ts(16, 500, const Color(0xFFF7E4C4))),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(t.taka(state.owed), style: ts(31, 800, const Color(0xFFFFDF94))),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.only(left: 14),
              decoration: BoxDecoration(color: C.paper, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  const Ic('find', color: C.ink),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _find,
                      onChanged: _search,
                      style: ts(19, 600, C.ink),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: t('নাম বা মোবাইল নম্বর', 'Name or mobile number'),
                        hintStyle: ts(19, 500, const Color(0xFF75614F)),
                      ),
                    ),
                  ),
                  DefaultTextStyle.merge(
                    style: const TextStyle(color: C.ink),
                    child: state.query.isEmpty
                        ? RoundIcon(
                            'mic',
                            label: t('বলে খুঁজুন', 'Say the name'),
                            onTap: () => fillByVoice(context, _find, _search),
                          )
                        : RoundIcon('del', label: t('মুছুন', 'Clear'), onTap: () {
                            _find.clear();
                            _search('');
                          }),
                  ),
                ],
              ),
            ),
            Expanded(
              child: found.isEmpty
                  ? _Empty(shelf: state.query.trim().isEmpty)
                  : LayoutBuilder(
                      builder: (context, box) {
                        final across = (box.maxWidth / 190).floor().clamp(2, 5);
                        return ListView.builder(
                          padding: const EdgeInsets.only(top: 8),
                          itemCount: (found.length / across).ceil(),
                          itemBuilder: (context, row) => _Plank(
                            children: [
                              for (var i = row * across; i < (row + 1) * across; i++)
                                Expanded(child: i < found.length ? BookCover(found[i], due: state.dues[found[i].id] ?? 0) : const SizedBox()),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
              child: SizedBox(
                width: double.infinity,
                child: GoldButton(
                  icon: 'plus',
                  text: t('নতুন খাতা', 'New khata'),
                  onTap: () => push(context, CustomerForm(name: _find.text)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.shelf});
  final bool shelf;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Text(
              shelf ? t('তাক খালি', 'The shelf is empty') : t('এই নামে খাতা নেই', 'No khata with this name'),
              textAlign: TextAlign.center,
              style: ts(25, 700),
            ),
            const SizedBox(height: 8),
            Text(
              shelf
                  ? t('প্রথম কাস্টমারের খাতা বানান। নাম দিলেই হবে।', 'Make the first customer’s khata. Only a name is needed.')
                  : t('নিচের বোতামে চাপ দিয়ে নতুন খাতা বানান।', 'Press the button below to make one.'),
              textAlign: TextAlign.center,
              style: ts(19, 500, const Color(0xFFF7E4C4)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Plank extends StatelessWidget {
  const _Plank({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 26, 0),
          child: Row(
            children: [
              for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 24), c],
            ],
          ),
        ),
        Container(
          height: 14,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFC98A4C), Color(0xFF8A5326), Color(0xFF4F2A10)],
              stops: [0, .45, 1],
            ),
            boxShadow: [BoxShadow(color: Color(0x88000000), offset: Offset(0, 9), blurRadius: 10)],
          ),
        ),
      ],
    ),
  );
}
