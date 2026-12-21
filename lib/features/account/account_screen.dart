import 'package:flutter/material.dart';
import '../../core/texts/app_texts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/store/app_store.dart';
import '../admin/admin_screen.dart';
import '../info/info_screen.dart';
import 'account_header.dart';
import 'account_sections.dart';
import 'addresses_screen.dart';
import 'orders_screen.dart';
import 'story_screen.dart';
class AccountScreen extends StatelessWidget {
  final AppStore store;
  const AccountScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) =>
    ListenableBuilder(listenable: store, builder: (_, __) {
      final t = Texts(store.arabic);
      final loggedIn = store.isCustomerLoggedIn;
      return ListView(padding: const EdgeInsets.all(16), children: [
        AccountHeader(store),
        if (loggedIn) LoyaltyCard(store),
        FontSizeRow(store),
        if (loggedIn) ...[
          _tile(Icons.receipt_long, t.t('myOrders'), () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) =>
              Scaffold(appBar: AppBar(title: Text(t.t('myOrders'))),
                body: OrdersScreen(store))))),
          _tile(Icons.location_on, t.t('savedAddresses'), () =>
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => AddressesScreen(store)))),
          _tile(Icons.calendar_month, t.t('subscriptions'), () =>
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => SubscriptionsScreen(store)))),
        ],
        _tile(Icons.notifications, t.t('notifications'), () =>
          _showNotifications(context, t)),
        _tile(Icons.eco, t.t('aboutKafaf'), () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => StoryScreen(store)))),
        _tile(Icons.help_outline, t.t('faq'), () =>
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => InfoScreen(t, 'faq', 'faqBody', bodyOverride: store.settings.faqText)))),
        _tile(Icons.local_shipping, t.t('shippingInfo'), () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) =>
            InfoScreen(t, 'shippingInfo', 'shippingBody',
              bodyOverride: '${store.settings.shippingText}\n'
                '${store.settings.outsideEgyptText}')))),
        _tile(Icons.assignment_return, t.t('returns'), () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) =>
            InfoScreen(t, 'returns', 'returnsBody',
              bodyOverride: store.settings.returnsText)))),
        _tile(Icons.language, t.t('language'), store.toggleArabic),
        const SizedBox(height: 24),
        const Divider(),
        Card(color: AppColors.wood, child: ListTile(
          leading: const Icon(Icons.storefront,
            color: AppColors.goldLight),
          title: Text(t.t('ownerLogin'),
            style: const TextStyle(color: AppColors.goldLight,
              fontSize: 17, fontWeight: FontWeight.bold)),
          subtitle: Text(t.t('ownerHint'),
            style: const TextStyle(color: AppColors.beige)),
          trailing: const Icon(Icons.lock,
            color: AppColors.goldLight),
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => AdminScreen(store))))),
      ]);
    });
  Widget _tile(IconData icon, String title, VoidCallback onTap) =>
    Card(child: ListTile(leading: Icon(icon), title: Text(title,
      style: const TextStyle(fontSize: 17)),
      trailing: const Icon(Icons.chevron_right), onTap: onTap));
  void _showNotifications(BuildContext context, Texts t) {
    showModalBottomSheet(context: context, builder: (_) => ListView(
      padding: const EdgeInsets.all(20), shrinkWrap: true, children: [
        Text(t.t('notifications'), style: const TextStyle(
          fontSize: 20, fontWeight: FontWeight.bold)),
        if (store.notifications.isEmpty)
          Padding(padding: const EdgeInsets.all(16),
            child: Text(t.t('noNotifications'))),
        for (final n in store.notifications)
          ListTile(leading: const Icon(Icons.notifications_active),
            title: Text(n)),
      ]));
  }
}
