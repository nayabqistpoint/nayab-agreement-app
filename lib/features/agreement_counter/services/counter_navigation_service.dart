import 'package:flutter/material.dart';
import '../../stamp_agreement/stamp_studio_page.dart';

class CounterNavigationService {
  static Future<T?> openStudio<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  static Future<T?> openEditor<T>(BuildContext context, String templateTitle) {
    return Navigator.push<T>(
      context,
      MaterialPageRoute(
        builder: (_) => StampStudioPage(initialTitle: templateTitle),
      ),
    );
  }
}
