import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupState();
}

class _SetupState extends State<SetupScreen> {
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _begin(String name) {
    context.read<ShopBloc>().add(ShopBegun(name));
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AnnotatedRegion(
      value: darkIcons,
      child: Scaffold(
        backgroundColor: C.ground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 40),
                        Text(t('আপনার দোকানের নাম কী?', 'What is your shop called?'), style: ts(30, 800)),
                        const SizedBox(height: 16),
                        Field(
                          label: t('দোকানের নাম', 'Shop name'),
                          hint: t('যেমন: মান্নান স্টোর', 'e.g. Mannan Store'),
                          controller: _name,
                          onMic: () => fillByVoice(context, _name),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          t('লিখতে না চাইলে মাইকে চাপ দিয়ে নাম বলুন।', 'Don’t want to type? Press the mic and say the name.'),
                          style: ts(17, 500, C.quiet),
                        ),
                      ],
                    ),
                  ),
                ),
                MainButton(icon: 'tick', text: t('ঠিক আছে', 'Done'), onTap: () => _begin(_name.text)),
                Tap(onTap: () => _begin(''), ink: C.brown, height: 52, child: Text(t('পরে লিখব', 'Later'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
