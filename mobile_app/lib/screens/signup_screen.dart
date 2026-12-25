import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import '../services/auth_service.dart';

final _gstPattern = RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$');

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _business = TextEditingController();
  final _gst = TextEditingController();
  bool _dealer = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _business, _gst]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authServiceProvider).signUp(
            name: _name.text,
            email: _email.text,
            phone: _phone.text,
            password: _password.text,
            asDealer: _dealer,
            businessName: _business.text,
            gstNumber: _gst.text,
          );
      // AuthGate now shows the shop, or the pending screen for dealers.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(authErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) => v == null || v.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Customer'), icon: Icon(Icons.person_outline)),
                  ButtonSegment(value: true, label: Text('Dealer'), icon: Icon(Icons.storefront_outlined)),
                ],
                selected: {_dealer},
                onSelectionChanged: (s) => setState(() => _dealer = s.first),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: _dealer
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Card(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'Dealers buy at wholesale prices in bulk. Your account will be '
                              'reviewed by our team before you can order.',
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: _required,
              ),
              gap,
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email',
              ),
              gap,
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
                validator: (v) =>
                    RegExp(r'^[6-9]\d{9}$').hasMatch(v ?? '') ? null : 'Enter a 10-digit mobile number',
              ),
              gap,
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => v != null && v.length >= 6 ? null : 'At least 6 characters',
              ),
              if (_dealer) ...[
                gap,
                TextFormField(
                  controller: _business,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Business name'),
                  validator: _required,
                ),
                gap,
                TextFormField(
                  controller: _gst,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 15,
                  decoration: const InputDecoration(labelText: 'GST number'),
                  validator: (v) => _gstPattern.hasMatch((v ?? '').trim().toUpperCase())
                      ? null
                      : 'Enter a valid 15-character GSTIN',
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(_dealer ? 'Apply as dealer' : 'Create account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
