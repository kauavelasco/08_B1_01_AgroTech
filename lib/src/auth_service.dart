import 'dart:convert';
import 'package:flutter/services.dart';

class AuthService {
  static Future<bool> login(String email, String senha) async {
    final String response = await rootBundle.loadString('media_files/users.json');

    final List<dynamic> users = jsonDecode(response);

    for(var user in users) {
      if(user['email'] == email && user['password'] == senha) {
        return true;
      }
    }
    return false;
  }
}