import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';

/// "+ Add something" row. The +, the Add button and the keyboard's done key all add
/// the typed text, and the keyboard stays open so several can be added in a row.
class InlineAddField extends StatefulWidget {
  const InlineAddField({
    super.key,
    required this.hint,
    required this.onAdd,
    this.controller,
    this.padding = const EdgeInsets.only(left: 8, right: 12),
  });

  final String hint;
  final ValueChanged<String> onAdd;

  /// Pass one to read text that was typed but not added yet.
  final TextEditingController? controller;
  final EdgeInsets padding;

  @override
  State<InlineAddField> createState() => _InlineAddFieldState();
}

class _InlineAddFieldState extends State<InlineAddField> {
  TextEditingController? _own;
  TextEditingController get _controller => widget.controller ?? (_own ??= TextEditingController());
  final _focus = FocusNode();

  @override
  void dispose() {
    _own?.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    widget.onAdd(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: widget.padding,
      child: Row(children: [
        IconButton(
          tooltip: widget.hint,
          icon: Icon(Icons.add_rounded, size: 20, color: c.muted),
          onPressed: () {
            _submit();
            _focus.requestFocus();
          },
        ),
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: AppText.body.copyWith(color: c.text),
            decoration: InputDecoration(hintText: widget.hint),
            // Done on an empty field closes the keyboard.
            onEditingComplete: () => _controller.text.trim().isEmpty ? _focus.unfocus() : _submit(),
          ),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _controller.text.trim().isEmpty
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: _submit,
                  child: Text('Add', style: AppText.bodyMedium.copyWith(color: c.text)),
                ),
        ),
      ]),
    );
  }
}
