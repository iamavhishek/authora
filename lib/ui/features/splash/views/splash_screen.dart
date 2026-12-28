import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/authora_logo.dart';
import 'package:authora/ui/core/design/app_status_view.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 180),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onComplete();
      });
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.value = 1;
      });
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _controller, curve: Motion.easeOut),
        // Same place and size as on the lock screen, so the logo stays put
        // when one replaces the other.
        child: AppStatusView(
          leading: const AuthoraLogo(size: 64),
          title: context.l10n.appTitle,
          message: context.l10n.privateByDesign,
        ),
      ),
    ),
  );
}
