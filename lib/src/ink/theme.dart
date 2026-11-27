import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// Makes the Ink palette and type scale available below it.
class Ink extends InheritedWidget {
  const Ink({super.key, required this.palette, required super.child});
  final InkPalette palette;

  static InkPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Ink>()!.palette;
  static InkType typeOf(BuildContext context) => InkType(of(context));

  @override
  bool updateShouldNotify(Ink old) => old.palette != palette;
}
