import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';
import '../../../data/repositories/journal.dart';
import '../view_model/khata_bloc.dart';

/// Gives the screens below one customer's [KhataBloc].
class KhataScope extends StatelessWidget {
  const KhataScope(this.customer, {super.key, required this.builder});
  final String customer;
  final Widget Function(BuildContext context, KhataState state) builder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (c) => KhataBloc(customer, c.read<CustomerRepository>(), c.read<EntryRepository>(), c.read<Journal>()),
    child: BlocBuilder<KhataBloc, KhataState>(builder: builder),
  );
}
