import 'package:flutter/material.dart';
import 'package:ids_flutter/ids.dart';
import 'package:widgetbook/widgetbook.dart';

import '../catalog/strings.dart';
import 'themed.dart';

const _shortcuts = [
  'Mod+K',
  'Mod+Shift+P',
  'Alt+Enter',
  'Control+Alt+Delete',
  'Meta+E',
];

const _platforms = [
  ('mac', TargetPlatform.macOS),
  ('windows', TargetPlatform.windows),
  ('linux', TargetPlatform.linux),
];

final kbdUseCases = [
  WidgetbookUseCase(
    name: 'Playground',
    builder: (context) => themed(
      context,
      Center(
        child: Kbd(
          keys: context.knobs.string(label: 'keys', initialValue: 'Mod+K'),
          platform: context.knobs.object.dropdown(
            label: 'platform',
            options: [for (final (_, platform) in _platforms) platform],
          ),
          size: context.knobs.object.segmented(
            label: 'size',
            options: IdsSize.values,
          ),
        ),
      ),
    ),
  ),
  WidgetbookUseCase(
    name: 'Usage',
    builder: (context) =>
        themed(context, const Center(child: Kbd(keys: 'Mod+K'))),
  ),
  WidgetbookUseCase(
    name: 'Gallery',
    builder: (context) => themed(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            const Text('Platform × Shortcut'),
            Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    const SizedBox.shrink(),
                    for (final shortcut in _shortcuts) Text(shortcut),
                  ],
                ),
                for (final (label, platform) in _platforms)
                  TableRow(
                    children: [
                      Text(label),
                      for (final shortcut in _shortcuts)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Kbd(keys: shortcut, platform: platform),
                        ),
                    ],
                  ),
              ],
            ),
            const Text('Size'),
            for (final size in IdsSize.values)
              galleryRow(size.name, [
                Kbd(child: 'K', size: size),
                Kbd(keys: 'Enter', platform: TargetPlatform.macOS, size: size),
                Kbd(keys: 'Escape', size: size),
                Kbd(keys: 'Mod+K', platform: TargetPlatform.macOS, size: size),
                Kbd(
                  keys: 'Mod+K',
                  platform: TargetPlatform.windows,
                  size: size,
                ),
              ]),
            const Text('Surface'),
            galleryRow('text', [
              Text(context.strings.demo.kbdSample.toOpenSearch),
              Kbd(keys: 'Mod+K', platform: TargetPlatform.macOS),
              Text(context.strings.demo.kbdSample.pressThisKey),
            ]),
            galleryRow('button', [
              Button(
                onPressed: () {},
                trailing: const Kbd(
                  keys: 'Mod+S',
                  platform: TargetPlatform.macOS,
                ),
                child: Text(context.strings.demo.kbdSample.save),
              ),
              Button(
                onPressed: () {},
                variant: IdsVariant.outline,
                trailing: const Kbd(
                  keys: 'Mod+K',
                  platform: TargetPlatform.windows,
                ),
                child: Text(context.strings.demo.kbdSample.search),
              ),
              Button(
                onPressed: () {},
                size: IdsSize.tiny,
                variant: IdsVariant.soft,
                trailing: const Kbd(
                  keys: 'Enter',
                  platform: TargetPlatform.macOS,
                  size: IdsSize.tiny,
                ),
                child: Text(context.strings.demo.kbdSample.send),
              ),
            ]),
            galleryRow('glyph text', const [
              Kbd(child: '⌘K'),
              Kbd(child: '⇧⌘P'),
              Kbd(child: 'Ctrl+C'),
            ]),
          ],
        ),
      ),
      width: 920,
    ),
  ),
];
