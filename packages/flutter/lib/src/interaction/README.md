# Control surface

`button_control.dart` renders the shared button semantics, interaction and surface for `Button` and `IconButton`. The icon button uses the same control height as its width and omits text button padding.

`control_surface.dart` supplies the foreground, fill, border, shadow, and focus ring for `Button`. It reads colors and corner shapes from `IdsTheme` and prioritizes pressed and active states over hover. Flat fills use a gradient with identical endpoints so Flutter can interpolate them with the glossy variant. The focus ring uses nested contours with even-odd filling so Flutter Web keeps the inside transparent.

`Interactive` handles pointer and keyboard activation. `focusableWhenDisabled` keeps the control in the focus order while it blocks activation, which lets a button retain focus during a save.

`TextField` uses `focusOnTap: false` so the shell observes focus from the native input without taking it. This preserves text selection and keyboard editing inside the shell.
