import 'package:flutter_helper/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/services/wear_item_service.dart';
import 'package:todo/wear/wear_home_page.dart';

/// The app on a Wear OS watch: lists triaged item titles and creates items,
/// both through the paired phone.
class WearApp extends StatelessWidget {
  const WearApp({super.key, this.service, this.rotaryScroll});

  /// Injected by tests; a real [WearItemService] otherwise.
  final WearItemService? service;

  /// Crown scroll deltas; the platform stream when null.
  final Stream<double>? rotaryScroll;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo',
      // Watches use a dark theme: black saves power on OLED screens.
      theme: themesFromSeed(Colors.cyan).dark,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: WearHomePage(
        service: service ?? WearItemService(),
        rotaryScroll: rotaryScroll ?? rotaryScrollDeltas(),
      ),
    );
  }
}

/// Padding that keeps content inside a round screen: about 15% of the width
/// on each side, which clears the curve for a list of text rows.
EdgeInsets roundScreenPadding(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return EdgeInsets.symmetric(
    horizontal: size.width * 0.15,
    vertical: size.height * 0.12,
  );
}
