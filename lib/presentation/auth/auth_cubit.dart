import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/user_session.dart';

class AuthState {
  const AuthState({this.session, this.isBusy = false, this.error});

  final UserSession? session;
  final bool isBusy;
  final String? error;

  bool get isUnlocked => session != null && !session!.isLocked;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, UserSession? initial)
    : super(AuthState(session: initial)) {
    _subscription = _auth.watchSession().listen(
      (session) => emit(
        AuthState(session: session, isBusy: state.isBusy, error: state.error),
      ),
    );
  }

  final AuthRepository _auth;
  late final StreamSubscription<UserSession?> _subscription;

  Future<bool> login(String email, String password) async {
    emit(AuthState(session: state.session, isBusy: true));
    String? error;
    try {
      await _auth.login(email, password);
    } on AppException catch (e) {
      error = e.message;
    }
    final session = await _auth.currentSession();
    if (!isClosed) emit(AuthState(session: session, error: error));
    return error == null;
  }

  Future<void> logout() async {
    emit(AuthState(session: state.session, isBusy: true));
    await _auth.logout();
    final session = await _auth.currentSession();
    if (!isClosed) emit(AuthState(session: session));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
