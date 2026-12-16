import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/config/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/stockflow_3d_cube.dart';

/// Employee Code sign-in screen connected to POST /user-service/api/v1/auth/login.
/// Implements Screen 2 of the StockFlow 3D Mobile UI/UX Design Specification
/// with a full-screen 9:16 3D-animated HEG facility backdrop and an elevated
/// sign-in card.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authStore,
    required this.themeStore,
  });

  final AuthStore authStore;
  final ThemeStore themeStore;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _empCodeController = TextEditingController();

  bool _rememberMe = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _empCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final empCode = int.parse(_empCodeController.text.trim());
    setState(() => _isLoading = true);

    try {
      await widget.authStore.login(empCode, rememberMe: _rememberMe);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen 9:16 3D-animated HEG facility backdrop
          _HegFullscreen3dBackdrop(isDark: isDark),

          // Foreground safe-area controls & sign-in card
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 32),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopBar(context),
                        // Let the HEG building & flag breathe in the upper half
                        const SizedBox(height: 150),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(26),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 22,
                                      sigmaY: 22,
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.black.withValues(alpha: 0.44),
                                            Colors.black.withValues(alpha: 0.30),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(26),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.24),
                                          width: 1.1,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.35),
                                            blurRadius: 28,
                                            offset: const Offset(0, 14),
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.fromLTRB(
                                        22,
                                        22,
                                        22,
                                        22,
                                      ),
                                      child: Form(
                                        key: _formKey,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Row(
                                              children: [
                                                const StockFlow3dCube(
                                                  size: 40,
                                                  animate: true,
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Welcome to StockFlow',
                                                        style: theme.textTheme
                                                            .titleLarge
                                                            ?.copyWith(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        'Sign in with your Employee Code',
                                                        style: theme.textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                          color: Colors.white
                                                              .withValues(
                                                            alpha: 0.78,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 18),
                                            TextFormField(
                                              controller: _empCodeController,
                                              enabled: !_isLoading,
                                              keyboardType:
                                                  TextInputType.number,
                                              textInputAction:
                                                  TextInputAction.done,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              cursorColor: Colors.white,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              onFieldSubmitted: (_) =>
                                                  _submit(),
                                              decoration: InputDecoration(
                                                labelText: 'Employee Code',
                                                hintText: 'e.g. 1001',
                                                labelStyle: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.80),
                                                ),
                                                hintStyle: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.50),
                                                ),
                                                prefixIcon: Icon(
                                                  Icons.badge_outlined,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.85),
                                                ),
                                                filled: true,
                                                fillColor: Colors.white
                                                    .withValues(alpha: 0.12),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  borderSide: BorderSide(
                                                    color: Colors.white
                                                        .withValues(
                                                      alpha: 0.28,
                                                    ),
                                                  ),
                                                ),
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 1.5,
                                                  ),
                                                ),
                                                errorBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFFFDA4AF),
                                                  ),
                                                ),
                                                focusedErrorBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFFFDA4AF),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                errorStyle: const TextStyle(
                                                  color: Color(0xFFFECDD3),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              validator: (value) {
                                                final raw =
                                                    (value ?? '').trim();
                                                if (raw.isEmpty) {
                                                  return 'Employee Code is required';
                                                }
                                                final parsed =
                                                    int.tryParse(raw);
                                                if (parsed == null ||
                                                    parsed <= 0) {
                                                  return 'Enter a valid positive Employee Code';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 10),
                                            InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              onTap: _isLoading
                                                  ? null
                                                  : () => setState(
                                                        () => _rememberMe =
                                                            !_rememberMe,
                                                      ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 4,
                                                ),
                                                child: Row(
                                                  children: [
                                                    SizedBox(
                                                      width: 24,
                                                      height: 24,
                                                      child: Checkbox(
                                                        value: _rememberMe,
                                                        side: BorderSide(
                                                          color: Colors.white
                                                              .withValues(
                                                            alpha: 0.75,
                                                          ),
                                                          width: 1.5,
                                                        ),
                                                        checkColor:
                                                            Colors.white,
                                                        activeColor: AppTheme
                                                            .brandPrimary,
                                                        onChanged: _isLoading
                                                            ? null
                                                            : (v) => setState(
                                                                  () =>
                                                                      _rememberMe =
                                                                          v ??
                                                                              true,
                                                                ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        'Keep me signed in',
                                                        style: theme.textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                          color: Colors.white
                                                              .withValues(
                                                            alpha: 0.92,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            if (_errorMessage != null) ...[
                                              const SizedBox(height: 12),
                                              _ErrorBanner(
                                                message: _errorMessage!,
                                              ),
                                            ],
                                            const SizedBox(height: 16),
                                            FilledButton(
                                              style: FilledButton.styleFrom(
                                                backgroundColor:
                                                    AppTheme.brandPrimary,
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed:
                                                  _isLoading ? null : _submit,
                                              child: _isLoading
                                                  ? const SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2.2,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : const Text('Sign In'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _buildFooter(),
                              ],
                            ),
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
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppTheme.spotlightBgDeep.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.successGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'HEG StockFlow IMS',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.spotlightBgDeep.withValues(alpha: 0.56),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
            ),
          ),
          child: IconButton(
            tooltip: widget.themeStore.isDark
                ? 'Switch to Light Mode'
                : 'Switch to Dark Mode',
            onPressed: widget.themeStore.toggle,
            color: Colors.white,
            icon: Icon(
              widget.themeStore.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.spotlightBgDeep.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    'assets/images/heg logo.jpg',
                    height: 18,
                    width: 18,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'HEG Limited · Inventory & Asset Management',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Gateway: ${ApiConfig.gatewayBaseUrl}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen 9:16 3D-animated backdrop showcasing `assets/images/heg.png`
/// with ambient 3D perspective motion, Ken Burns depth zoom, and drag-to-tilt.
class _HegFullscreen3dBackdrop extends StatefulWidget {
  const _HegFullscreen3dBackdrop({required this.isDark});

  final bool isDark;

  @override
  State<_HegFullscreen3dBackdrop> createState() =>
      _HegFullscreen3dBackdropState();
}

class _HegFullscreen3dBackdropState extends State<_HegFullscreen3dBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset _pointerTilt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateTilt(Offset localPosition, Size size) {
    final dx = ((localPosition.dx / size.width) - 0.5) * 2;
    final dy = ((localPosition.dy / size.height) - 0.5) * 2;
    setState(() {
      _pointerTilt = Offset(
        dx.clamp(-1.0, 1.0),
        dy.clamp(-1.0, 1.0),
      );
    });
  }

  void _resetTilt() {
    if (_pointerTilt != Offset.zero) {
      setState(() => _pointerTilt = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final screenSize = MediaQuery.sizeOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanDown:
          reduceMotion ? null : (d) => _updateTilt(d.localPosition, screenSize),
      onPanUpdate:
          reduceMotion ? null : (d) => _updateTilt(d.localPosition, screenSize),
      onPanEnd: reduceMotion ? null : (_) => _resetTilt(),
      onPanCancel: reduceMotion ? null : _resetTilt,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final angle = _controller.value * 2 * math.pi;
          final autoPitch = reduceMotion ? 0.0 : math.sin(angle) * 0.022;
          final autoYaw = reduceMotion ? 0.0 : math.cos(angle) * 0.030;
          // Overscan scale ensures 3D tilt never reveals background edges
          final kenBurnsScale =
              reduceMotion ? 1.06 : 1.12 + math.sin(angle) * 0.035;
          final panX = reduceMotion ? 0.0 : math.cos(angle) * 8.0;
          final panY = reduceMotion ? 0.0 : math.sin(angle) * 5.0;

          final pitch = autoPitch - (_pointerTilt.dy * 0.035);
          final yaw = autoYaw + (_pointerTilt.dx * 0.045);

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0009)
            ..rotateX(pitch)
            ..rotateY(yaw);

          return Stack(
            fit: StackFit.expand,
            children: [
              // Solid Midnight fallback behind 3D transform
              const ColoredBox(color: AppTheme.spotlightBgDeep),
              Transform(
                alignment: Alignment.center,
                transform: transform,
                child: Transform.translate(
                  offset: Offset(panX, panY),
                  child: Transform.scale(
                    scale: kenBurnsScale,
                    child: AspectRatio(
                      aspectRatio: 9 / 16,
                      child: Image.asset(
                        'assets/images/heg.png',
                        fit: BoxFit.cover,
                        cacheWidth: 1080,
                        alignment: const Alignment(0.0, -0.10),
                        errorBuilder: (_, _, _) => Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppTheme.spotlightBg,
                                AppTheme.spotlightBgDeep,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Subtle navy atmospheric scrim: preserves sky/building clarity at top,
              // deepens contrast behind the sign-in card & footer at bottom.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.35, 0.72, 1.0],
                    colors: [
                      AppTheme.spotlightBgDeep.withValues(
                        alpha: widget.isDark ? 0.42 : 0.24,
                      ),
                      AppTheme.spotlightBgDeep.withValues(
                        alpha: widget.isDark ? 0.28 : 0.12,
                      ),
                      AppTheme.spotlightBgDeep.withValues(
                        alpha: widget.isDark ? 0.62 : 0.44,
                      ),
                      AppTheme.spotlightBgDeep.withValues(
                        alpha: widget.isDark ? 0.82 : 0.68,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: scheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
