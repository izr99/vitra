import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/glass.dart';
import '../../engine/editor_ops.dart';
import '../../engine/coordinates.dart';
import '../../state/editor_state.dart';
import '../../state/tabs_state.dart';

/// Overlay de formulario AcroForm: campos rellenables posicionados sobre la
/// página con sus rect reales (convertidos con PageTransform).
class FormOverlay extends StatelessWidget {
  const FormOverlay({
    super.key,
    required this.tab,
    required this.page,
    required this.pageRect,
  });

  final DocumentTab tab;
  final dynamic page; // PdfPage (pdfrx)
  final Rect pageRect;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final fields = tab.formFields;
    if (fields.isEmpty) return const SizedBox.shrink();
    final t = PageTransform.fromPage(page, pageRect);
    final pageIndex = page.pageNumber - 1;

    final relevant = <Widget>[];
    for (final f in fields) {
      for (final (fPageIndex, rect) in f.widgets) {
        if (fPageIndex != pageIndex) continue;
        final local = t.pdfRectToLocal(rect);
        if (local.width < 6 || local.height < 6) continue;
        relevant.add(Positioned(
          left: local.left,
          top: local.top,
          width: local.width,
          height: local.height,
          child: _FormFieldWidget(
            field: f,
            editor: tab.editor,
            palette: p,
          ),
        ));
      }
    }
    if (relevant.isEmpty) return const SizedBox.shrink();
    return Stack(children: relevant);
  }
}

class _FormFieldWidget extends StatelessWidget {
  const _FormFieldWidget({
    required this.field,
    required this.editor,
    required this.palette,
  });

  final FormExtractData field;
  final EditorState editor;
  final GlassPalette palette;

  @override
  Widget build(BuildContext context) {
    switch (field.type) {
      case FormFieldType.text:
        final value =
            editor.formTextValue(field.name) ?? field.value ?? '';
        return _TextField(
          initialValue: value,
          palette: palette,
          onSubmit: (v) => editor.fillField(EditOpData(
            kind: OpKind.fillText,
            fieldName: field.name,
            value: v,
          )),
        );
      case FormFieldType.checkbox:
        final checked = editor.formChecked(
            field.name, field.value != null && field.value!.isNotEmpty);
        return Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: checked,
              visualDensity: VisualDensity.compact,
              onChanged: (v) => editor.fillField(EditOpData(
                kind: OpKind.fillCheck,
                fieldName: field.name,
                checked: v ?? false,
              )),
            ),
          ),
        );
      case FormFieldType.radio:
        final current = editor.formChoiceValue(field.name, field.value);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            final onState = field.onStates.isNotEmpty
                ? field.onStates.first
                : 'Yes';
            editor.fillField(EditOpData(
              kind: OpKind.fillRadio,
              fieldName: field.name,
              value: current != null && current != 'Off' ? 'Off' : onState,
            ));
          },
          child: Center(
            child: Icon(
              current != null && current != 'Off'
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              size: 16,
              color: palette.accent,
            ),
          ),
        );
      case FormFieldType.choice:
        final current = editor.formChoiceValue(field.name, field.value) ??
            (field.options.isNotEmpty ? field.options.first.$1 : null);
        return Container(
          decoration: BoxDecoration(
            color: palette.panel.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: palette.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: current,
              isExpanded: true,
              isDense: true,
              dropdownColor: palette.brightness == Brightness.dark
                  ? GlassColors.darkCardActive
                  : GlassColors.lightCardActive,
              icon: Icon(AppIcons.chevronDown,
                  size: 12, color: palette.textSecondary),
              items: [
                for (final (exportValue, display) in field.options)
                  DropdownMenuItem(
                    value: exportValue,
                    child: Text(
                      display,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11,
                          color: palette.textPrimary,
                          fontFamily: 'KodeMono'),
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v == null) return;
                editor.fillField(EditOpData(
                  kind: OpKind.fillChoice,
                  fieldName: field.name,
                  value: v,
                ));
              },
            ),
          ),
        );
      case FormFieldType.other:
        return const SizedBox.shrink();
    }
  }
}

class _TextField extends StatefulWidget {
  const _TextField({
    required this.initialValue,
    required this.palette,
    required this.onSubmit,
  });

  final String initialValue;
  final GlassPalette palette;
  final ValueChanged<String> onSubmit;

  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.panel.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: p.accent.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      child: TextField(
        controller: _controller,
        onSubmitted: widget.onSubmit,
        style: TextStyle(
            fontSize: 11, color: p.textPrimary, fontFamily: 'KodeMono'),
        cursorColor: p.accent,
        textAlignVertical: TextAlignVertical.center,
        decoration: const InputDecoration(
          isCollapsed: true,
          isDense: true,
          border: InputBorder.none,
        ),
      ),
    );
  }
}
