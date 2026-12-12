import 'package:material_ui/material_ui.dart';

/// Text people typed, such as a name, shown in its own direction (#77).
///
/// In a right-to-left language a Latin name that ends in punctuation, such as "Disney+", would
/// show as "+Disney". A Unicode first-strong isolate lets the name pick its own direction. Only
/// added in RTL, so English screens keep the plain string.
String isolated(BuildContext context, String text) => isRtl(context) ? '\u2068$text\u2069' : text;

/// Whether [context] lays out right to left, as in Arabic.
bool isRtl(BuildContext context) => Directionality.of(context) == TextDirection.rtl;
