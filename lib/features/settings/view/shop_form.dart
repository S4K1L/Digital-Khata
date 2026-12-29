import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';

class ShopForm extends StatefulWidget {
  const ShopForm({super.key});
  @override
  State<ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends State<ShopForm> {
  late final _name = TextEditingController(text: context.readShop.name);
  late final _address = TextEditingController(text: context.readShop.address);
  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Sheet(
      top: TopBar(t('দোকানের নাম ও ঠিকানা', 'Shop name and address')),
      foot: MainButton(
        icon: 'tick',
        text: t('ঠিক করে রাখুন', 'Save change'),
        onTap: () {
          context.read<ShopBloc>().add(ShopSaved(context.readShop.copyWith(name: _name.text.trim(), address: _address.text.trim())));
          Navigator.pop(context);
        },
      ),
      children: [
        Field(label: t('দোকানের নাম', 'Shop name'), controller: _name, onMic: () => fillByVoice(context, _name)),
        Field(label: t('ঠিকানা', 'Address'), controller: _address, onMic: () => fillByVoice(context, _address)),
        Text(t('হিসাবের কাগজ আর তাগাদায় এই নাম থাকে।', 'This name is on statements and reminders.')),
      ],
    );
  }
}
