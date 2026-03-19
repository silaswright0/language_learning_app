import 'package:flutter/material.dart';

// this class stores user profile data in order for the user to login or sign up
class UserProvider extends ChangeNotifier {
    String username;
    String password;
    final Map<String, String> _accounts = {
        'demo': 'demo1234',
    };

    // constructor sets default username to "User" and password to " "
    UserProvider({
        this.username = "User",
        this.password = " ",
    });

    int get accountCount => _accounts.length;

    // update username method
    void updateUsername({
        required String newUsername,
    }) async {
        username = newUsername;
        notifyListeners();
    }

    // update password method
    void updatePassword({
        required String newPassword,
    }) {
        password = newPassword;
        notifyListeners();
    }

    bool createAccount({
        required String newUsername,
        required String newPassword,
    }) {
        final normalizedUsername = newUsername.trim();

        if (normalizedUsername.isEmpty || newPassword.isEmpty) {
            return false;
        }
        if (_accounts.containsKey(normalizedUsername)) {
            return false;
        }

        _accounts[normalizedUsername] = newPassword;
        username = normalizedUsername;
        password = newPassword;
        notifyListeners();
        return true;
    }

    bool signIn({
        required String newUsername,
        required String newPassword,
    }) {
        final normalizedUsername = newUsername.trim();
        final storedPassword = _accounts[normalizedUsername];

        if (storedPassword == null || storedPassword != newPassword) {
            return false;
        }

        username = normalizedUsername;
        password = newPassword;
        notifyListeners();
        return true;
    }

    void logout() {
        username = 'User';
        password = ' ';
        notifyListeners();
    }
}