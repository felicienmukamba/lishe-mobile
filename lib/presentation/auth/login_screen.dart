import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../sync_queue/sync_cubit.dart';
import '../widgets/common.dart';
import 'auth_cubit.dart';

/// Connexion, déverrouillage hors ligne, ou renouvellement d'un jeton expiré
/// ([isRenewal]) sans quitter la session locale.
class LoginScreen extends StatefulWidget {
  const LoginScreen({this.isRenewal = false, super.key});

  final bool isRenewal;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(
    text: context.read<AuthCubit>().state.session?.email,
  );
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final sync = context.read<SyncCubit>();
    final router = GoRouter.of(context);
    final ok = await context.read<AuthCubit>().login(
      _email.text,
      _password.text,
    );
    if (ok && widget.isRenewal) {
      router.go('/');
      unawaited(sync.push());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final session = state.session;
    return Scaffold(
      appBar: widget.isRenewal
          ? AppBar(
              title: const Text('Se reconnecter'),
              leading: BackButton(onPressed: () => context.go('/')),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!widget.isRenewal) ...[
                      const Icon(
                        Icons.assignment_turned_in,
                        size: 56,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'LISHE Collecte',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    NoticeBox(
                      message: widget.isRenewal
                          ? 'Votre session en ligne a expiré. Reconnectez-vous '
                                'pour envoyer vos fiches : rien n\'est perdu.'
                          : session == null
                          ? 'La première connexion nécessite internet. '
                                'Ensuite, l\'application fonctionne sans '
                                'réseau.'
                          : 'Session de ${session.name} verrouillée. Vous '
                                'pouvez la rouvrir sans réseau.',
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Adresse e-mail',
                      ),
                      validator: (value) =>
                          value == null || !value.contains('@')
                          ? 'Saisissez votre adresse e-mail'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('password'),
                      controller: _password,
                      obscureText: _hidePassword,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        suffixIcon: IconButton(
                          tooltip: _hidePassword ? 'Afficher' : 'Masquer',
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Saisissez votre mot de passe'
                          : null,
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: 14),
                      NoticeBox(
                        message: state.error!,
                        color: AppColors.error,
                        icon: Icons.error_outline,
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: state.isBusy ? null : _submit,
                      child: Text(state.isBusy ? 'Connexion…' : 'Se connecter'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
