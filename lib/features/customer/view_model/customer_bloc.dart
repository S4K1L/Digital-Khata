import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/entry_repository.dart';

sealed class CustomerEvent {
  const CustomerEvent();
}

class CustomerAdded extends CustomerEvent {
  const CustomerAdded(this.customer, {this.opening = 0});
  final Customer customer;
  final int opening;
}

class CustomerEdited extends CustomerEvent {
  const CustomerEdited(this.customer);
  final Customer customer;
}

class CustomerShelved extends CustomerEvent {
  const CustomerShelved(this.customer, {required this.away});
  final Customer customer;
  final bool away;
}

class CustomerState {
  const CustomerState(this.count);
  final int count;
}

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  CustomerBloc(this._customers, this._entries) : super(CustomerState(_customers.all.length)) {
    on<CustomerAdded>((e, emit) => _customers.add(e.customer, opening: e.opening));
    on<CustomerEdited>((e, emit) => _customers.change(e.customer));
    on<CustomerShelved>((e, emit) => _customers.putAway(e.customer, e.away));
  }

  final CustomerRepository _customers;
  final EntryRepository _entries;

  Customer draft({required String name, required String tel, required int face, required int cover}) =>
      _customers.draft(name: name, tel: tel, face: face, cover: cover);

  int due(String customer) => _entries.due(customer);
}
