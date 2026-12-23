import 'package:flutter/material.dart';
import '../core/texts/app_texts.dart';
import '../core/texts/message_templates.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../widgets/contact_chooser.dart';
import '../data/store/app_store.dart';
import '../features/account/account_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/home/home_screen.dart';
import '../widgets/kafaf_logo.dart';
import '../widgets/shop_banner.dart';
class AppShell extends StatefulWidget {
  final AppStore store;
  const AppShell(this.store, {super.key});
  @override State<AppShell> createState() => _State();
}
class _State extends State<AppShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final store = widget.store, t = Texts(store.arabic);
    final pages = [
      HomeScreen(store), CatalogScreen(store),
      FavoritesScreen(store), CartScreen(store), AccountScreen(store),
    ];
    return Directionality(
      textDirection: store.arabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
            const KafafLogo(size: 44),
            const SizedBox(width: 10),
            Column(children: [
            Text(store.settings.shopName, style: const TextStyle(
              fontFamily: titleFont, fontSize: 26,
              fontWeight: FontWeight.bold, color: AppColors.goldLight)),
            Text(store.settings.slogan, style: const TextStyle(
              fontSize: 12, color: AppColors.beige)),
            ]),
          ])),
          toolbarHeight: 74,
          actions: [
            IconButton(icon: const Icon(Icons.search),
              onPressed: () => setState(() => index = 1)),
            IconButton(icon: Badge(
              isLabelVisible: store.notifications.isNotEmpty,
              label: Text('${store.notifications.length}'),
              child: const Icon(Icons.notifications)),
              onPressed: () => setState(() => index = 4)),
          ]),
        body: ListenableBuilder(listenable: store, builder: (_, __) =>
          Column(children: [ShopBanner(store),
            Expanded(child: IndexedStack(index: index, children: pages))])),
        floatingActionButton: store.settings.showContactFab
          ? FloatingActionButton(
            backgroundColor: AppColors.whatsapp,
            tooltip: t.t('contactUs'),
            onPressed: () => showContact(context, store, Msg.hello()),
            child: const Icon(Icons.chat, color: AppColors.ink))
          : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home),
              label: t.t('home')),
            NavigationDestination(icon: const Icon(Icons.category),
              label: t.t('categories')),
            NavigationDestination(icon: const Icon(Icons.favorite_border),
              label: t.t('favorites')),
            NavigationDestination(
              icon: Badge(isLabelVisible: store.cartCount > 0,
                label: Text('${store.cartCount}'),
                child: const Icon(Icons.shopping_cart)),
              label: t.t('cart')),
            NavigationDestination(icon: const Icon(Icons.person),
              label: t.t('account')),
          ]),
      ));
  }
}
