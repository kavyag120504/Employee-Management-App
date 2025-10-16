// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthResult {
  final bool success;
  final String? message;
  final User? user;

  AuthResult({
    required this.success,
    this.message,
    this.user,
  });
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<AuthResult> signInWithEmailAndPassword(String email, String password) async {
    try {
      // First, check for demo accounts
      if (await _handleDemoAccount(email, password)) {
        return AuthResult(success: true, message: 'Demo login successful');
      }

      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return AuthResult(
        success: true,
        message: 'Login successful',
        user: result.user,
      );
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      print('Unexpected error during sign in: $e');
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Create user with email and password
  Future<AuthResult> createUserWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Send email verification
      if (result.user != null && !result.user!.emailVerified) {
        await result.user!.sendEmailVerification();
      }

      return AuthResult(
        success: true,
        message: 'Account created successfully',
        user: result.user,
      );
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      print('Unexpected error during sign up: $e');
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Send password reset email
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult(
        success: true,
        message: 'Password reset email sent successfully',
      );
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Delete current user
  Future<AuthResult> deleteCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        return AuthResult(success: true, message: 'User deleted successfully');
      }
      return AuthResult(success: false, message: 'No user to delete');
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Handle demo accounts by creating them if they don't exist
  Future<bool> _handleDemoAccount(String email, String password) async {
    final demoAccounts = {
      'admin@company.com': {
        'password': '123456',
        'profile': {
          'fullName': 'System Administrator',
          'employeeId': 'ADMIN001',
          'role': 'Admin',
          'department': 'IT',
          'position': 'System Administrator',
          'phoneNumber': '+1-234-567-8900',
          'isAdmin': true,
          'joinDate': DateTime.now().toIso8601String(),
        }
      },
      'employee@company.com': {
        'password': '123456',
        'profile': {
          'fullName': 'Demo Employee',
          'employeeId': 'EMP001',
          'role': 'Employee',
          'department': 'HR',
          'position': 'HR Assistant',
          'phoneNumber': '+1-234-567-8901',
          'isAdmin': false,
          'joinDate': DateTime.now().toIso8601String(),
        }
      },
    };

    if (demoAccounts.containsKey(email) && demoAccounts[email]!['password'] == password) {
      try {
        // Check if demo user already exists
        final List<String> signInMethods = await _auth.fetchSignInMethodsForEmail(email);

        if (signInMethods.isEmpty) {
          // Create demo user
          final UserCredential result = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );

          // Create profile for demo user
          if (result.user != null) {
            final profile = demoAccounts[email]!['profile'] as Map<String, dynamic>;
            profile['email'] = email;

            await _firestore
                .collection('employees')
                .doc(result.user!.uid)
                .set(profile);
          }
        } else {
          // Sign in existing demo user
          await _auth.signInWithEmailAndPassword(email: email, password: password);
        }
        return true;
      } catch (e) {
        print('Error handling demo account: $e');
        return false;
      }
    }
    return false;
  }

  // Get user-friendly error messages
  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'operation-not-allowed':
        return 'Operation not allowed. Please contact support.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-token-expired':
        return 'Your session has expired. Please sign in again.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action.';
      default:
        return 'An authentication error occurred. Please try again.';
    }
  }

  // Update user password
  Future<AuthResult> updatePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult(success: false, message: 'No user signed in');
      }

      await user.updatePassword(newPassword);
      return AuthResult(success: true, message: 'Password updated successfully');
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Reauthenticate user
  Future<AuthResult> reauthenticateWithPassword(String password) async {
    try {
      final user = _auth.currentUser;
      if (user == null || user.email == null) {
        return AuthResult(success: false, message: 'No user signed in');
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      return AuthResult(success: true, message: 'Reauthentication successful');
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }

  // Check if email is verified
  bool get isEmailVerified {
    return _auth.currentUser?.emailVerified ?? false;
  }

  // Send email verification
  Future<AuthResult> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult(success: false, message: 'No user signed in');
      }

      await user.sendEmailVerification();
      return AuthResult(success: true, message: 'Verification email sent');
    } catch (e) {
      return AuthResult(success: false, message: 'Failed to send verification email');
    }
  }

  // Change password
  Future<AuthResult> changePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult(success: false, message: 'No user signed in');
      }
      await user.updatePassword(newPassword);
      return AuthResult(success: true, message: 'Password changed successfully');
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult(success: false, message: message);
    } catch (e) {
      return AuthResult(success: false, message: 'An unexpected error occurred');
    }
  }
}