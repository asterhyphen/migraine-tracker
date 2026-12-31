import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_motion.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';
import 'package:migraine_tracker/core/utils/string_utils.dart';

class CauseManagerSheet extends StatefulWidget {
  const CauseManagerSheet({
    super.key,
    required this.initialCauses,
    this.onChanged,
  });

  final List<String> initialCauses;
  final ValueChanged<List<String>>? onChanged;

  @override
  State<CauseManagerSheet> createState() => _CauseManagerSheetState();
}

class _CauseManagerSheetState extends State<CauseManagerSheet> {
  late List<String> _causes;
  final TextEditingController _newCauseController = TextEditingController();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _causes = List<String>.from(widget.initialCauses);
    _newCauseController.addListener(_onTextChanged);
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _newCauseController.removeListener(_onTextChanged);
    _newCauseController.dispose();
    super.dispose();
  }

  void _commitPendingText() {
    final value = StringUtils.toTitleCase(_newCauseController.text);
    if (value.isEmpty) return;
    final exists = _causes.any((c) => c.toLowerCase() == value.toLowerCase());
    if (!exists) {
      final otherIndex = _causes.indexWhere((c) => c.toLowerCase() == 'other');
      if (otherIndex != -1) {
        _causes.insert(otherIndex, value);
      } else {
        _causes.add(value);
      }
      _newCauseController.clear();
      widget.onChanged?.call(_causes);
    }
  }

  void _addCause() {
    final value = StringUtils.toTitleCase(_newCauseController.text);
    if (value.isEmpty) return;
    final exists = _causes.any((c) => c.toLowerCase() == value.toLowerCase());
    if (exists) {
      setState(() {
        _errorMessage = '"$value" is already in your list';
      });
      return;
    }
    setState(() {
      _errorMessage = null;
      final otherIndex = _causes.indexWhere((c) => c.toLowerCase() == 'other');
      if (otherIndex != -1) {
        _causes.insert(otherIndex, value);
      } else {
        _causes.add(value);
      }
      _newCauseController.clear();
    });
    widget.onChanged?.call(_causes);
  }

  void _deleteCause(int index) {
    if (_causes.length <= 1) return;
    setState(() => _causes.removeAt(index));
    widget.onChanged?.call(_causes);
  }

  void _moveCause(int index, int delta) {
    final next = index + delta;
    if (next < 0 || next >= _causes.length) return;
    setState(() {
      final item = _causes.removeAt(index);
      _causes.insert(next, item);
    });
    widget.onChanged?.call(_causes);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final hasValidInput = _newCauseController.text.trim().isNotEmpty;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        _commitPendingText();
        widget.onChanged?.call(_causes);
      },
      child: SafeArea(
        child: AnimatedPadding(
          duration: reduced ? Duration.zero : AppMotion.fast,
          curve: AppMotion.curve,
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Manage causes',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _commitPendingText();
                        Navigator.of(context).pop(_causes);
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newCauseController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          labelText: 'Add cause',
                          hintText: 'Caffeine, perfume, bright light',
                          errorText: _errorMessage,
                        ),
                        onChanged: (_) {
                          if (_errorMessage != null) {
                            setState(() => _errorMessage = null);
                          }
                        },
                        onSubmitted: hasValidInput ? (_) => _addCause() : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: AnimatedOpacity(
                        duration: AppMotion.normal,
                        curve: AppMotion.curve,
                        opacity: hasValidInput ? 1.0 : 0.42,
                        child: AnimatedScale(
                          duration: reduced ? Duration.zero : AppMotion.normal,
                          curve: AppMotion.curve,
                          scale: (!reduced && !hasValidInput) ? 0.94 : 1.0,
                          child: FilledButton(
                            onPressed: hasValidInput ? _addCause : null,
                            child: const Text('Add'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _causes.length,
                    itemBuilder: (context, index) {
                      final cause = _causes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: scheme.hairline),
                          color: scheme.raisedSurface,
                        ),
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.only(
                            left: 14,
                            right: 4,
                          ),
                          leading: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: scheme.mutedText,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          title: Text(
                            cause,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Move up',
                                onPressed: index == 0
                                    ? null
                                    : () => _moveCause(index, -1),
                                icon: const Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Move down',
                                onPressed: index == _causes.length - 1
                                    ? null
                                    : () => _moveCause(index, 1),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Remove cause',
                                onPressed: _causes.length <= 1
                                    ? null
                                    : () => _deleteCause(index),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: _causes.length <= 1
                                      ? null
                                      : scheme.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
