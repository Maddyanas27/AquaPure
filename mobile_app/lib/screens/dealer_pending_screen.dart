import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../providers.dart';

/// Shown to dealers until an admin approves them. Updates live on approval.
class DealerPendingScreen extends ConsumerWidget {
  const DealerPendingScreen({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rejected = user.dealerStatus == 'rejected';
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                rejected ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
                size: 72,
                color: rejected ? scheme.error : scheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                rejected ? 'Dealer application not approved' : 'Application under review',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                rejected
                    ? 'Sorry, we couldn\'t approve ${user.businessName ?? 'your business'} as a dealer. '
                        'Contact AquaPure support for details.'
                    : 'Thanks, ${user.name}. We\'re reviewing ${user.businessName ?? 'your business'} '
                        '(GST ${user.gstNumber ?? '—'}). This screen opens the dealer store '
                        'automatically once you\'re approved.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: () => ref.read(authServiceProvider).signOut(),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
