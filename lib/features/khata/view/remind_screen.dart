import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/widgets.dart';
import '../view_model/khata_bloc.dart';
import 'khata_scope.dart';

/// A polite message, ready to send. The shopkeeper presses send in the other app.
class RemindScreen extends StatelessWidget {
  const RemindScreen(this.customer, {super.key});
  final String customer;

  /// 01711-223344 becomes 8801711223344, as WhatsApp wants it.
  static String abroad(String tel) {
    final d = latinDigits(tel).replaceAll(RegExp(r'\D'), '');
    return d.startsWith('0') ? '88$d' : d;
  }

  @override
  Widget build(BuildContext context) {
    return KhataScope(customer, builder: _build);
  }

  Widget _build(BuildContext context, KhataState khata) {
    final t = context.t, name = context.shop.name, c = khata.customer!, due = khata.due, notices = context.notices;
    final shop = name.isEmpty ? t('আমাদের দোকান', 'our shop') : name;
    final text = t(
      'আসসালামু আলাইকুম ${c.name}। $shop-এ আপনার বাকি ${t.taka(due)}। সুবিধামতো দিয়ে যাবেন। ধন্যবাদ।',
      'Hello ${c.name}. Your due at $shop is ${t.taka(due)}. Please pay when it suits you. Thank you.',
    );
    Future<void> open(Uri uri) async {
      var ok = false;
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('$e');
      }
      if (!ok) notices.warn(t('এই ফোনে খোলা গেল না', 'This phone could not open it'));
    }

    final tel = latinDigits(c.tel).replaceAll(RegExp(r'[^0-9+]'), ''), body = Uri.encodeComponent(text);
    return Sheet(
      top: TopBar(t('তাগাদা পাঠান', 'Send a reminder'), face: c.face),
      children: due <= 0
          ? [
              const SizedBox(height: 60),
              const Center(child: Ic('full', size: 76, color: C.green)),
              Text(
                t('কোনো বাকি নেই। তাগাদা লাগবে না।', 'Nothing is due, so no reminder is needed.'),
                textAlign: TextAlign.center,
                style: ts(20),
              ),
            ]
          : [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: C.edge),
                ),
                child: Text(text, style: ts(20)),
              ),
              Text(
                tel.isEmpty
                    ? t('মোবাইল নম্বর লেখা নেই। পাঠানোর সময় বেছে নিন।', 'No mobile number is saved. Choose one when sending.')
                    : t('যাবে এই নম্বরে: ${t.digits(c.tel)}', 'It goes to: ${c.tel}'),
                style: ts(17, 500, C.quiet),
              ),
              RowButton(
                icon: 'share',
                text: 'WhatsApp',
                onTap: () => open(Uri.parse('https://wa.me/${tel.isEmpty ? '' : abroad(tel)}?text=$body')),
              ),
              RowButton(icon: 'msg', text: 'SMS', onTap: () => open(Uri.parse('smsto:$tel?body=$body'))),
              if (tel.isNotEmpty) RowButton(icon: 'phone', text: t('ফোন করুন', 'Call'), onTap: () => open(Uri.parse('tel:$tel'))),
            ],
    );
  }
}
