import 'package:flutter_test/flutter_test.dart';
import 'package:selfcraft/core/widgets/n_checkbox.dart';
import 'package:material_ui/material_ui.dart';

Finder box(String label) => find.byWidgetPredicate((w) => w is NCheckbox && w.label == label);
Finder labeled(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
