import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_persona.dart';

class AuthNotifier extends Notifier<UserPersona?> {
  @override
  UserPersona? build() {
    return null; // Initially not logged in
  }

  void login(UserPersona persona) {
    state = persona;
  }

  void logout() {
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserPersona?>(
  AuthNotifier.new,
);
