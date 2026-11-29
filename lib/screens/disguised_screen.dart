import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/evidence.dart';
import '../services/evidence_service.dart';
import '../state/app_state.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/pin_dialog.dart';

class DisguisedScreen extends StatefulWidget {
  const DisguisedScreen({super.key, required this.mode, this.alertId});

  final EvidenceMode mode;
  final String? alertId;

  @override
  State<DisguisedScreen> createState() => _DisguisedScreenState();
}

class _DisguisedScreenState extends State<DisguisedScreen> {
  static const Color _background = Color(0xFF0B0B0C);
  static const Color _digitColor = Color(0xFF2C2C2E);
  static const Color _functionColor = Color(0xFFA5A5A5);
  static const Color _operatorColor = Color(0xFFFF9F0A);

  final EvidenceService _service = EvidenceService();

  String _display = '0';
  double? _accumulator;
  String? _pendingOp;
  bool _resetOnNext = false;
  bool _stopping = false;

  @override
  void initState() {
    super.initState();
    unawaited(WakelockPlus.enable());
    unawaited(_service.start(widget.mode));
  }

  @override
  void dispose() {
    unawaited(_service.dispose());
    unawaited(WakelockPlus.disable());
    super.dispose();
  }

  static String _format(double value) {
    if (value.isNaN || value.isInfinite) return 'Erreur';
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toStringAsFixed(0);
    }
    var text = value.toStringAsFixed(8);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }

  void _resetAll() {
    _display = '0';
    _accumulator = null;
    _pendingOp = null;
    _resetOnNext = false;
  }

  void _clear() {
    setState(_resetAll);
  }

  void _digit(String digit) {
    setState(() {
      if (_display == 'Erreur') _resetAll();
      if (_resetOnNext || _display == '0') {
        _display = digit;
        _resetOnNext = false;
      } else if (_display.replaceAll(RegExp(r'[^0-9]'), '').length < 12) {
        _display += digit;
      }
    });
  }

  void _dot() {
    setState(() {
      if (_display == 'Erreur') _resetAll();
      if (_resetOnNext) {
        _display = '0.';
        _resetOnNext = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _toggleSign() {
    setState(() {
      if (_display.startsWith('-')) {
        _display = _display.substring(1);
      } else if (_display != '0' && _display != 'Erreur') {
        _display = '-$_display';
      }
    });
  }

  void _percent() {
    setState(() {
      final value = (double.tryParse(_display) ?? 0) / 100;
      _display = _format(value);
      _resetOnNext = true;
    });
  }

  void _operator(String op) {
    final value = double.tryParse(_display) ?? 0;
    setState(() {
      if (_pendingOp != null && !_resetOnNext && _accumulator != null) {
        final result = _apply(_accumulator!, value, _pendingOp!);
        _accumulator = result;
        _display = _format(result);
      } else {
        _accumulator = value;
      }
      _pendingOp = op;
      _resetOnNext = true;
    });
  }

  void _equals() {
    final value = double.tryParse(_display) ?? 0;
    setState(() {
      if (_pendingOp != null && _accumulator != null) {
        final result = _apply(_accumulator!, value, _pendingOp!);
        _display = _format(result);
        _accumulator = result;
        _pendingOp = null;
        _resetOnNext = true;
      }
    });
  }

  double _apply(double a, double b, String op) => switch (op) {
    '+' => a + b,
    '−' => a - b,
    '×' => a * b,
    '÷' => b == 0 ? double.nan : a / b,
    _ => b,
  };

  Future<void> _requestStop() async {
    if (_stopping) return;
    final state = context.read<AppState>();
    final l10n = state.l10n;
    final confirmed = await showPinDialog(
      context,
      l10n: l10n,
      validate: (pin) => pin == state.profile.pin,
      title: l10n.t('evidence_stop_title'),
      body: l10n.t('evidence_stop_body'),
    );
    if (!confirmed || !mounted) return;

    setState(() => _stopping = true);
    final evidence = await _service.stop();
    if (!mounted) return;
    if (evidence != null) {
      evidence.alertId = widget.alertId;
      await state.addEvidence(evidence);
    }
    HapticFeedback.mediumImpact();
    await WakelockPlus.disable();
    if (!mounted) return;

    final failed = evidence == null || evidence.status == EvidenceStatus.failed;
    if (failed) {
      showAppSnackBar(context, l10n.t('evidence_start_failed'), error: true);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _display,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 74,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      _row([
                        _button('C', _functionColor, Colors.black, onTap: _clear),
                        _button('±', _functionColor, Colors.black, onTap: _toggleSign),
                        _button('%', _functionColor, Colors.black, onTap: _percent),
                        _button('÷', _operatorColor, Colors.white, onTap: () => _operator('÷')),
                      ]),
                      _row([
                        _digitButton('7'),
                        _digitButton('8'),
                        _digitButton('9'),
                        _button('×', _operatorColor, Colors.white, onTap: () => _operator('×')),
                      ]),
                      _row([
                        _digitButton('4'),
                        _digitButton('5'),
                        _digitButton('6'),
                        _button('−', _operatorColor, Colors.white, onTap: () => _operator('−')),
                      ]),
                      _row([
                        _digitButton('1'),
                        _digitButton('2'),
                        _digitButton('3'),
                        _button('+', _operatorColor, Colors.white, onTap: () => _operator('+')),
                      ]),
                      _row([
                        _digitButton('0', flex: 2),
                        _button(
                          '.',
                          _digitColor,
                          Colors.white,
                          onTap: _dot,
                        ),
                        _button(
                          '=',
                          _operatorColor,
                          Colors.white,
                          onTap: _equals,
                          onLongPress: _requestStop,
                        ),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Expanded(child: Row(children: children));
  }

  Widget _digitButton(String digit, {int flex = 1}) {
    return _button(
      digit,
      _digitColor,
      Colors.white,
      onTap: () => _digit(digit),
      flex: flex,
    );
  }

  Widget _button(
    String label,
    Color background,
    Color foreground, {
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    int flex = 1,
    double fontSize = 28,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
          color: background,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
