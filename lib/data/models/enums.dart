enum Unit { kg, l, pc }

enum Kind { goods, money, opening }

enum Method { cash, bkash, nagad, bank }

const letterPic = 'abc';

T pickEnum<T extends Enum>(List<T> all, Object? name, T other) =>
    all.asNameMap()[name] ?? other;
