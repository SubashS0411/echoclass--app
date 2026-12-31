import 'package:flutter/material.dart';

/// Minimal error fallback shown when Firebase, App Check, or local bootstrap fails.
///
/// Uses EchoClass palette values directly so Phase 1 does not pull in Phase 2
/// theme modules early.
class BootstrapErrorApp extends StatelessWidget {
  const BootstrapErrorApp({
    super.key,
    required this.message,
    required this.onRetry,
    this.details,
  });

  final String message;
  final String? details;
  final VoidCallback onRetry;

  static const Color _background = Color(0xFFF5F3FF);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _onSurface = Color(0xFF14163A);
  static const Color _outline = Color(0xFF5E6282);
  static const Color _primary = Color(0xFF6C4CF1);
  static const Color _error = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EchoClass',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primary,
          surface: _surface,
        ),
        scaffoldBackgroundColor: _background,
      ),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x246C4CF1),
                        blurRadius: 32,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: _error.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.error_outline,
                          size: 32,
                          color: _error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Couldn't start EchoClass",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: _outline,
                        ),
                      ),
                      if (details != null && details!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _background,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: SelectableText(
                            details!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _onSurface,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: onRetry,
                          style: FilledButton.styleFrom(
                            backgroundColor: _primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(48),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Retry'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
