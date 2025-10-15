import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_event.dart';
import 'login_state.dart';
import '../../services/auth_service.dart';
import '../../services/network_service.dart';
import '../../services/storage_service.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final NetworkService networkService;
  final AuthService authService;
  final StorageService storageService;

  LoginBloc(this.networkService, this.authService, this.storageService)
    : super(const LoginState()) {
    on<UrlChanged>(_onUrlChanged);
    on<DatabaseSelected>(_onDatabaseSelected);
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  // Future<void> _onUrlChanged(UrlChanged event, Emitter<LoginState> emit) async {
  //   emit(
  //     state.copyWith(
  //       loading: true,
  //       databases: [],
  //       selectedDatabase: null,
  //       error: null,
  //     ),
  //   );
  //
  //   try {
  //     print("ssssssssssssqwrg${event.url}");
  //     final dbList = await networkService.fetchDatabaseList(event.url);
  //     emit(
  //       state.copyWith(
  //         loading: false,
  //         databases: dbList,
  //         selectedDatabase: dbList.isNotEmpty ? dbList.first : null,
  //       ),
  //     );
  //   } catch (e) {
  //     emit(
  //       state.copyWith(loading: false, error: "Error fetching databases: $e"),
  //     );
  //   }
  // }
  Future<void> _onUrlChanged(UrlChanged event, Emitter<LoginState> emit) async {
    emit(
      state.copyWith(
        loading: true,
        databases: [],
        selectedDatabase: null,
        error: null,
      ),
    );

    try {
      String normalizedUrl = event.url.trim();

      // Ensure scheme
      if (!normalizedUrl.startsWith("http://") &&
          !normalizedUrl.startsWith("https://")) {
        normalizedUrl = "https://$normalizedUrl";
      }

      // Simulate loading for UX (optional)
      await Future.delayed(const Duration(seconds: 1));

      // Fetch DB list
      final dbList = await networkService.fetchDatabaseList(normalizedUrl);

      emit(
        state.copyWith(
          loading: false,
          databases: dbList,
          selectedDatabase: dbList.isNotEmpty ? dbList.first : null,
        ),
      );
    } catch (e) {
      // Optional: delay here too for smoother UX
      await Future.delayed(const Duration(milliseconds: 500));

      emit(
        state.copyWith(
          loading: false,
          error: _mapError(e),
        ),
      );
    }
  }

  // Future<void> _onUrlChanged(UrlChanged event, Emitter<LoginState> emit) async {
  //   emit(
  //     state.copyWith(
  //       loading: true,
  //       databases: [],
  //       selectedDatabase: null,
  //       error: null,
  //     ),
  //   );
  //
  //   try {
  //     String normalizedUrl = event.url.trim();
  //
  //     // Ensure scheme
  //     if (!normalizedUrl.startsWith("http://") &&
  //         !normalizedUrl.startsWith("https://")) {
  //       normalizedUrl = "https://$normalizedUrl";
  //     }
  //
  //     // Try fetching DB list
  //     final dbList = await networkService.fetchDatabaseList(normalizedUrl);
  //
  //     emit(
  //       state.copyWith(
  //         loading: false,
  //         databases: dbList,
  //         selectedDatabase: dbList.isNotEmpty ? dbList.first : null,
  //       ),
  //     );
  //   } catch (e) {
  //     emit(
  //       state.copyWith(
  //         loading: false,
  //         error: _mapError(e),
  //       ),
  //     );
  //   }
  // }
  // String _mapError(Object e) {
  //   if (e.toString().contains("HandshakeException")) {
  //     return "Secure connection failed. Please check HTTPS certificate.";
  //   } else if (e.toString().contains("SocketException")) {
  //     return "Network error. Please check your internet connection.";
  //   } else if (e.toString().contains("FormatException")) {
  //     return "Invalid server URL format.";
  //   }
  //   return "Unexpected error: $e";
  // }

  void _onDatabaseSelected(DatabaseSelected event, Emitter<LoginState> emit) {
    emit(state.copyWith(selectedDatabase: event.database));
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event,
      Emitter<LoginState> emit,
      ) async {
    emit(state.copyWith(loading: true, error: null));

    try {
      String url = event.url.trim();
      print("xxxxxxxxxxxxxxxx$url");
      if (!url.startsWith("http://") && !url.startsWith("https://")) {
        url = "https://$url";
        print("ssssssssssssssssssssss");
      }

      final session = await authService.authenticateOdoo(
        url: url,
        database: event.database,
        username: event.username,
        password: event.password,
      );

      if (session != null) {
        await storageService.saveSession(session);
        await storageService.saveLoginState(
          isLoggedIn: true,
          database: event.database,
          url: url,
          password: event.password,
        );
        await storageService.saveAccount({
          'userName': session.userName,
          'userLogin': session.userLogin,
          'userId': session.userId,
          'sessionId': session.sessionId,
          'serverVersion': session.serverVersion,
          'userLang': session.userLang,
          'partnerId': session.partnerId,
          'userTimezone': session.userTimezone,
          'companyId': session.companyId,
          'companyName': session.companyName,
          'isSystem': session.isSystem,
          'url': url,
          'database': event.database,
          'password': event.password,
          'image': '',
        });

        emit(LoginSuccess(session));
      } else {
        emit(state.copyWith(
          loading: false,
          error: "Invalid username or password",
        ));
      }
    } catch (e) {
      final message = _mapError(e);
      emit(state.copyWith(loading: false, error: message));
    }
  }
  String _mapError(Object e) {
    print("ddddddddddddddddddddddddee$e");
    final errorStr = e.toString();
    if (errorStr.contains("401") || errorStr.contains("Invalid credentials")) {
      return "Invalid username or password";
    } else if (errorStr.contains("HandshakeException")) {
      return "Secure connection failed. Please check HTTPS certificate.";
    } else if (errorStr.contains("Error fetching database")) {
      return "Invalid server URL format.";
    } else if (errorStr.contains("SocketException")) {
      return "Network error. Please check your internet connection.";
    } else if (errorStr.contains("FormatException")) {
      return "Invalid server URL format.";
    }else if (errorStr.contains("AccessDenied")) {
      return "Invalid username or password";
    }
    return "Unexpected error! please try again later";
  }

// Future<void> _onLoginSubmitted(
  //   LoginSubmitted event,
  //   Emitter<LoginState> emit,
  // ) async {
  //   emit(state.copyWith(loading: true, error: null));
  //
  //   try {
  //     print(event.url);
  //     print(event.database);
  //     final session = await authService.authenticateOdoo(
  //       url: event.url,
  //       database: event.database,
  //       username: event.username,
  //       password: event.password,
  //     );
  //     print(session);
  //     print("12345678");
  //
  //     if (session != null) {
  //       print("sdfghj");
  //       await storageService.saveSession(session);
  //       print("000000000000000000000");
  //       await storageService.saveLoginState(
  //         isLoggedIn: true,
  //         database: event.database,
  //         url: event.url,
  //         password: event.password,
  //       );
  //       await storageService.saveAccount({
  //         'userName': session.userName,
  //         'userLogin': session.userLogin,
  //         'userId': session.userId,
  //         'sessionId': session.sessionId,
  //         'serverVersion': session.serverVersion,
  //         'userLang': session.userLang,
  //         'partnerId': session.partnerId,
  //         'userTimezone': session.userTimezone,
  //         'companyId': session.companyId,
  //         'companyName': session.companyName,
  //         'isSystem': session.isSystem,
  //         'url': event.url,
  //         'database': event.database,
  //         'password': event.password,
  //         'image': '', // optional base64 profile image
  //       });
  //
  //       print("session$session");
  //       emit(LoginSuccess(session));
  //     } else {
  //       emit(state.copyWith(loading: false, error: "Authentication failed"));
  //     }
  //   } catch (e) {
  //     print("sdfghjk$e");
  //     emit(
  //       state.copyWith(
  //         loading: false,
  //         error: "Please check your URL or network",
  //       ),
  //     );
  //   }
  // }
}
