import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import 'dealer_pending_screen.dart';
import 'home_shell.dart';
import 'login_screen.dart';

/// Picks the first screen: login, dealer-pending, or the shop.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      loading: () => const _Splash(),
      error: (e, _) => _Problem('Could not check sign-in: $e'),
      data: (user) {
        if (user == null) return const LoginScreen();
        final profile = ref.watch(currentUserProvider);
        return profile.when(
          loading: () => const _Splash(),
          error: (e, _) => _Problem('Could not load your profile: $e'),
          data: (p) {
            // Right after sign-up the profile doc may not exist for a moment.
            if (p == null) return const _Splash();
            if (p.isDealer && !p.isApprovedDealer) return DealerPendingScreen(user: p);
            return HomeShell(key: ValueKey(p.uid));
          },
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class _Problem extends ConsumerWidget {
  const _Problem(this.message);

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => ref.read(authServiceProvider).signOut(),
                child: const Text('Sign out'),
              ),
            ]),
          ),
        ),
      );
}
