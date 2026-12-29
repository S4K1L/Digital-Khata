/// One saved thing. [json] is what goes to the phone and, unchanged, to Firestore.
class Doc {
  const Doc(this.kind, this.id, this.json, [this.rev = 0]);
  final String kind, id;
  final Map<String, Object?> json;
  final int rev;

  static const shop = 'shop', customers = 'customers', goods = 'goods', entries = 'entries', wants = 'wants';
}

/// Sums for one customer, always added up from the entries.
class Sum {
  const Sum(this.due, this.pages, this.lastDate, this.lastWritten, this.lastPaid, this.firstDate);
  final int due, pages, lastWritten;
  final String lastDate, firstDate;
  final String? lastPaid;
}
