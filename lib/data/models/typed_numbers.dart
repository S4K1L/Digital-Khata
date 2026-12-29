String latinDigits(String s) =>
    s.replaceAllMapped(RegExp('[০-৯]'), (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x09E6 + 0x30));

/// "2.5" typed on the pad becomes 2500.
int milli(String typed) => ((double.tryParse(typed) ?? 0) * 1000).round();

/// "140" typed on the pad becomes 14000 poisha.
int poisha(String typed) => ((double.tryParse(typed) ?? 0) * 100).round();
