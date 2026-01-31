import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/security_service.dart';

/// PIN Kilit Ekranı
/// Uygulama açılışında PIN girişi için
class PinLockScreen extends ConsumerStatefulWidget {
  final VoidCallback onUnlock;

  const PinLockScreen({
    super.key,
    required this.onUnlock,
  });

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  final List<String> _enteredPin = [];
  bool _isVerifying = false;
  String? _errorMessage;
  int _remainingAttempts = 5;

  @override
  void initState() {
    super.initState();
    _loadRemainingAttempts();
  }

  Future<void> _loadRemainingAttempts() async {
    final attempts = await ref.read(securityServiceProvider).getRemainingAttempts();
    setState(() {
      _remainingAttempts = attempts;
    });
  }

  void _onKeyPressed(String key) {
    if (_enteredPin.length >= 6) return;
    if (_isVerifying) return;

    setState(() {
      _enteredPin.add(key);
      _errorMessage = null;
    });

    HapticFeedback.lightImpact();

    // 4+ hanede otomatik doğrulama
    if (_enteredPin.length >= 4) {
      _verifyPin();
    }
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    if (_isVerifying) return;

    setState(() {
      _enteredPin.removeLast();
      _errorMessage = null;
    });

    HapticFeedback.lightImpact();
  }

  Future<void> _verifyPin() async {
    if (_enteredPin.length < 4) return;

    setState(() {
      _isVerifying = true;
    });

    final pin = _enteredPin.join();
    final isValid = await ref.read(securityServiceProvider).verifyPin(pin);

    if (isValid) {
      HapticFeedback.heavyImpact();
      widget.onUnlock();
    } else {
      HapticFeedback.vibrate();
      final remaining = await ref.read(securityServiceProvider).getRemainingAttempts();
      
      setState(() {
        _enteredPin.clear();
        _isVerifying = false;
        _remainingAttempts = remaining;
        _errorMessage = remaining > 0
            ? 'Yanlış PIN. $remaining deneme kaldı.'
            : 'Çok fazla hatalı deneme!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            // Logo veya ikon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_outline,
                size: 48,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),

            // Başlık
            Text(
              'PIN Girin',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Uygulamaya erişmek için PIN\'inizi girin',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
              ),
            ),

            const Spacer(),

            // PIN gösterimi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                final isFilled = index < _enteredPin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                    border: Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                );
              }),
            ),

            // Hata mesajı
            const SizedBox(height: 24),
            SizedBox(
              height: 20,
              child: _errorMessage != null
                  ? Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: _remainingAttempts > 0 ? Colors.orange : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            const Spacer(),

            // Numpad
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(
                children: [
                  _buildNumpadRow(['1', '2', '3'], colorScheme),
                  _buildNumpadRow(['4', '5', '6'], colorScheme),
                  _buildNumpadRow(['7', '8', '9'], colorScheme),
                  _buildNumpadRow(['', '0', 'back'], colorScheme),
                ],
              ),
            ),

            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildNumpadRow(List<String> keys, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: keys.map((key) {
          if (key.isEmpty) {
            return const SizedBox(width: 72, height: 72);
          }

          if (key == 'back') {
            return _NumpadKey(
              child: Icon(
                Icons.backspace_outlined,
                color: colorScheme.onSurface,
              ),
              onPressed: _onBackspace,
            );
          }

          return _NumpadKey(
            child: Text(
              key,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
            onPressed: () => _onKeyPressed(key),
          );
        }).toList(),
      ),
    );
  }
}

class _NumpadKey extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;

  const _NumpadKey({
    required this.child,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(36),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
