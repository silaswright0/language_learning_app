import 'package:flutter/material.dart';

// this class stores user profile data in order for the user to login or sign up
class UserProvider extends ChangeNotifier {
    String username;
    String password;

    // constructor sets default username to "User" and password to " "
    UserProvider({
        this.username = "User",
        this.password = " ",
    });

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
}