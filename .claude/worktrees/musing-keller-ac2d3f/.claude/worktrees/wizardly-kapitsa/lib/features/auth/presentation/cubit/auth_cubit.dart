import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binarix/core/sync/sync_service.dart';
import 'package:binarix/features/auth/domain/repositories/auth_repository.dart';
import 'package:binarix/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final SyncService _syncService;
  StreamSubscription? _authSub;

  AuthCubit({
    required AuthRepository authRepository,
    required SyncService syncService,
  })  : _authRepository = authRepository,
        _syncService = syncService,
        super(const AuthInitial());

  /// Uygulama başlarken çağrılır — mevcut oturumu dinler.
  void initialize() {
    _authSub = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    });
  }

  Future<void> signInWithGoogle() async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.signInWithGoogle();
      // Giriş başarılı — kullanıcıyı hemen göster
      emit(AuthAuthenticated(user));
      // Sync ayrıca dene; başarısız olursa giriş etkilenmesin
      try {
        await _syncService.sync(user.uid);
      } catch (syncError) {
        debugPrint('=== SYNC ERROR (giriş geçerli): $syncError ===');
      }
    } catch (e) {
      debugPrint('=== AUTH ERROR: $e ===');
      emit(AuthError(e.toString()));
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    emit(const AuthUnauthenticated());
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
