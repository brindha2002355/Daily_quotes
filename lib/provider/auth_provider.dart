// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:hive/hive.dart';
//
// import '../models/registeruser_model.dart';
// import '../models/loginuser_model.dart';
// import '../models/forgotuser_mode.dart';
// import '../models/logout_model.dart';
// import '../models/deleteAccount_model.dart';
// import '../services/notification_service.dart';
//
// class AuthProvider extends ChangeNotifier {
//
//   // ─────────────────────────────
//   // HIVE CONSTANTS
//   // ─────────────────────────────
//
//   static const String _keyLogin = 'isLoggedIn';
//   static const String _keyToken = 'token';
//   static const String boxName = 'authBox';
//   static const String _keyEmail = 'email';
//
//   static const String keyUserId = 'userId';
//
//   final Dio dio = Dio(
//     BaseOptions(
//       baseUrl: "https://quotes-backend-ch9z.onrender.com/api/auth",
//       headers: {"Content-Type": "application/json"},
//     ),
//   );
//
//   // ─────────────────────────────
//   // LOADING STATES
//   // ─────────────────────────────
//   bool registerLoading = false;
//   bool loginLoading    = false;
//   bool forgotLoading   = false;
//   bool logoutLoading   = false;
//   bool deleteLoading   = false;
//
//   String errorMessage = '';
//   Map<String, dynamic>? currentUser;
//
//   void clearError() {
//     errorMessage = '';
//     notifyListeners();
//   }
//
//   // ─────────────────────────────
//   // HIVE HELPERS
//   // ─────────────────────────────
//
//   /// Called from SplashScreen to decide where to route
//   Future<bool> isLoggedIn() async {
//     final box = Hive.box(boxName);
//     return box.get(_keyLogin, defaultValue: false) as bool;
//   }
//
//   Future<void> _saveSession({
//     String? token,
//     String? userId,
//     String? email,
//   }) async {
//
//     final box = Hive.box(boxName);
//
//     await box.put(_keyLogin, true);
//
//     if (token != null) {
//       await box.put(_keyToken, token);
//     }
//
//     if (userId != null) {
//       await box.put(keyUserId, userId);
//     }
//
//     if (email != null) {
//       await box.put(_keyEmail, email);
//     }
//   }
//   Future<void> loadCurrentUser() async {
//
//     final box = Hive.box(boxName);
//
//     currentUser = {
//       'id': box.get(keyUserId),
//       'email': box.get(_keyEmail),
//     };
//
//     notifyListeners();
//   }
//   Future<void> clearSession() async {
//
//     final box = Hive.box(boxName);
//
//     await box.put(_keyLogin, false);
//
//     await box.delete(_keyToken);
//     await box.delete(keyUserId);
//     await box.delete(_keyEmail);
//
//     currentUser = null;
//
//     notifyListeners();
//   }
//
//   // ═════════════════ REGISTER ═════════════════
//   Future<bool> registerUser(RegisterUser user) async {
//     try {
//
//       registerLoading = true;
//       errorMessage = '';
//       notifyListeners();
//
//       final response = await dio.post(
//         "/register",
//         data: user.toJson(),
//       );
//
//       print("REGISTER SUCCESS: ${response.data}");
//
//       final token = response.data['token'];
//
//       final userData = response.data['user'];
//
//       currentUser = userData;
//
//       await _saveSession(
//         token: token?.toString(),
//         userId: userData['id'],
//         email: userData['email'],
//       );
//       await NotificationService.scheduleForUser(
//         userData['id'],
//       );
//       return true;
//
//     } on DioException catch (e) {
//
//       errorMessage =
//           e.response?.data['message'] ??
//               "Register Failed";
//
//       return false;
//
//     } catch (e) {
//
//       errorMessage = e.toString();
//       return false;
//
//     } finally {
//
//       registerLoading = false;
//       notifyListeners();
//     }
//   }
//
//   // ═════════════════ LOGIN ═════════════════
//   Future<bool> loginUser(Loginuser user) async {
//
//     try {
//
//       loginLoading = true;
//       errorMessage = '';
//       notifyListeners();
//
//       final response = await dio.post(
//         "/login",
//         data: user.toJson(),
//       );
//
//       print("LOGIN SUCCESS: ${response.data}");
//
//       final token = response.data['token'];
//
//       final userData = response.data['user'];
//
//       currentUser = userData;
//
//       await _saveSession(
//         token: token?.toString(),
//         userId: userData['id'],
//         email: userData['email'],
//       );
//       await NotificationService.scheduleForUser(
//         userData['id'],
//       );
//       return true;
//
//     } on DioException catch (e) {
//
//       errorMessage =
//           e.response?.data['message'] ??
//               "Login Failed";
//
//       return false;
//
//     } catch (e) {
//
//       errorMessage = e.toString();
//       return false;
//
//     } finally {
//
//       loginLoading = false;
//       notifyListeners();
//     }
//   }
//
//   // ═════════════════ FORGOT PASSWORD ═════════════════
//   Future<bool> forgotPassword(ForgotPasswordModel user) async {
//     try {
//       forgotLoading = true;
//       errorMessage = '';
//       notifyListeners();
//
//       final response = await dio.post("/forgot-password", data: user.toJson());
//       print("FORGOT PASSWORD SUCCESS: ${response.data}");
//       return true;
//
//     } on DioException catch (e) {
//       errorMessage = e.response?.data['message'] ?? "Reset Failed";
//       return false;
//     } catch (e) {
//       errorMessage = e.toString();
//       return false;
//     } finally {
//       forgotLoading = false;
//       notifyListeners();
//     }
//   }
//
//   // ═════════════════ LOGOUT ═════════════════
//   Future<bool> logoutUser(logout user) async {
//     try {
//       logoutLoading = true;
//       errorMessage = '';
//       notifyListeners();
//
//       final response = await dio.post("/logout", data: user.toJson());
//       print("LOGOUT SUCCESS: ${response.data}");
//
//       // ✅ Clear Hive session on logout
//       await clearSession();
//
//       return true;
//
//     } on DioException catch (e) {
//       errorMessage = e.response?.data['message'] ?? "Logout Failed";
//       return false;
//     } catch (e) {
//       errorMessage = e.toString();
//       return false;
//     } finally {
//       logoutLoading = false;
//       notifyListeners();
//     }
//   }
//
//   // ═════════════════ DELETE ACCOUNT ═════════════════
//   Future<bool> deleteAccount(DeleteAccount user) async {
//     try {
//       deleteLoading = true;
//       errorMessage = '';
//       notifyListeners();
//
//       final response = await dio.post("/delete-account", data: user.toJson());
//       print("DELETE ACCOUNT SUCCESS: ${response.data}");
//
//       // ✅ Clear Hive session on account deletion
//       await clearSession();
//
//       return true;
//
//     } on DioException catch (e) {
//       errorMessage = e.response?.data['message'] ?? "Delete Failed";
//       return false;
//     } catch (e) {
//       errorMessage = e.toString();
//       return false;
//     } finally {
//       deleteLoading = false;
//       notifyListeners();
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';

import '../models/registeruser_model.dart';
import '../models/loginuser_model.dart';
import '../models/forgotuser_mode.dart';
import '../models/logout_model.dart';
import '../models/deleteAccount_model.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {

  static const String _keyLogin = 'isLoggedIn';
  static const String _keyToken = 'token';
  static const String boxName = 'authBox';
  static const String _keyEmail = 'email';
  static const String keyUserId = 'userId';

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://quotes-backend-ch9z.onrender.com/api/auth",
      headers: {"Content-Type": "application/json"},
    ),
  );

  bool registerLoading = false;
  bool loginLoading    = false;
  bool forgotLoading   = false;
  bool logoutLoading   = false;
  bool deleteLoading   = false;

  String errorMessage = '';
  Map<String, dynamic>? currentUser;

  void clearError() {
    errorMessage = '';
    notifyListeners();
  }

  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(boxName)) {
      return await Hive.openBox(boxName);
    }
    return Hive.box(boxName);
  }

  // ✅ userId & email கட்டாயம் save ஆகும்
  Future<void> _saveSession({
    required String token,
    required String userId,
    required String email,
  }) async {
    final box = await _getBox();
    await box.put(_keyLogin, true);
    await box.put(_keyToken, token);
    await box.put(keyUserId, userId);
    await box.put(_keyEmail, email);
    print("✅ SESSION SAVED - userId: $userId | email: $email");
  }

  Future<bool> isLoggedIn() async {
    final box = await _getBox();
    return box.get(_keyLogin, defaultValue: false) as bool;
  }

  Future<void> loadCurrentUser() async {
    final box = await _getBox();
    currentUser = {
      'id': box.get(keyUserId),
      'email': box.get(_keyEmail),
    };
    notifyListeners();
  }

  Future<void> clearSession() async {
    final box = await _getBox();
    await box.put(_keyLogin, false);
    await box.delete(_keyToken);
    await box.delete(keyUserId);
    await box.delete(_keyEmail);
    currentUser = null;
    notifyListeners();
  }

  // ═════════════════ REGISTER ═════════════════
  Future<bool> registerUser(RegisterUser user) async {
    try {
      registerLoading = true;
      errorMessage = '';
      notifyListeners();

      final response = await dio.post("/register", data: user.toJson());
      print("REGISTER SUCCESS: ${response.data}");

      final token = response.data['token']?.toString() ?? '';
      final userData = response.data['user'];

      // ✅ id அல்லது _id எதுவும் handle ஆகும்
      final userId = userData['id']?.toString()
          ?? userData['_id']?.toString()
          ?? '';
      final email = userData['email']?.toString() ?? '';

      currentUser = userData;

      await _saveSession(token: token, userId: userId, email: email);

      // ✅ Notification error வந்தாலும் login போகும்
      try {
        if (userId.isNotEmpty) {
          await NotificationService.scheduleForUser(userId);
        }
      } catch (e) {
        print("⚠️ NOTIFICATION ERROR: $e");
      }

      return true;

    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? "Register Failed";
      return false;
    } catch (e) {
      print("❌ REGISTER ERROR: $e");
      errorMessage = e.toString();
      return false;
    } finally {
      registerLoading = false;
      notifyListeners();
    }
  }

  // ═════════════════ LOGIN ═════════════════
  Future<bool> loginUser(Loginuser user) async {
    try {
      loginLoading = true;
      errorMessage = '';
      notifyListeners();

      final response = await dio.post("/login", data: user.toJson());
      print("LOGIN SUCCESS: ${response.data}");

      final token = response.data['token']?.toString() ?? '';
      final userData = response.data['user'];

      // ✅ id அல்லது _id எதுவும் handle ஆகும்
      final userId = userData['id']?.toString()
          ?? userData['_id']?.toString()
          ?? '';
      final email = userData['email']?.toString() ?? '';

      currentUser = userData;

      await _saveSession(token: token, userId: userId, email: email);

      // ✅ Notification error வந்தாலும் login போகும்
      try {
        if (userId.isNotEmpty) {
          await NotificationService.scheduleForUser(userId);
        }
      } catch (e) {
        print("⚠️ NOTIFICATION ERROR: $e");
      }

      return true;

    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? "Login Failed";
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      loginLoading = false;
      notifyListeners();
    }
  }

  // ═════════════════ FORGOT PASSWORD ═════════════════
  Future<bool> forgotPassword(ForgotPasswordModel user) async {
    try {
      forgotLoading = true;
      errorMessage = '';
      notifyListeners();

      final response = await dio.post("/forgot-password", data: user.toJson());
      print("FORGOT PASSWORD SUCCESS: ${response.data}");
      return true;

    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? "Reset Failed";
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      forgotLoading = false;
      notifyListeners();
    }
  }

  // ═════════════════ LOGOUT ═════════════════
  Future<bool> logoutUser(logout user) async {
    try {
      logoutLoading = true;
      errorMessage = '';
      notifyListeners();

      final response = await dio.post("/logout", data: user.toJson());
      print("LOGOUT SUCCESS: ${response.data}");
      await clearSession();
      return true;

    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? "Logout Failed";
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      logoutLoading = false;
      notifyListeners();
    }
  }

  // ═════════════════ DELETE ACCOUNT ═════════════════
  Future<bool> deleteAccount(DeleteAccount user) async {
    try {
      deleteLoading = true;
      errorMessage = '';
      notifyListeners();

      final response = await dio.post("/delete-account", data: user.toJson());
      print("DELETE ACCOUNT SUCCESS: ${response.data}");
      await clearSession();
      return true;

    } on DioException catch (e) {
      errorMessage = e.response?.data['message'] ?? "Delete Failed";
      return false;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      deleteLoading = false;
      notifyListeners();
    }
  }
}