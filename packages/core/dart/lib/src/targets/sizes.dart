import 'package:code_builder/code_builder.dart';

import '../ir_model.dart';
import 'literals.dart';
import 'specs.dart';
import 'target.dart';

Iterable<Spec> sizesLibrary(DartTarget target) => [
  holder(
    target.symbol('sizes').dart.type,
    target.model.size.map((token) {
      if (token.value.unit != DimensionUnit.px) {
        throw FormatException(
          'ir: Flutter size must be in px: ${token.name.dart.member}',
        );
      }
      return staticConst(
        token.name.dart.member,
        number(token.value.value),
        type: refer('double'),
      );
    }),
  ),
];
