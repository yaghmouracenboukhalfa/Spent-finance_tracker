import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

import '../models/user.dart';
import '../models/accounts.dart';
import 'budgeting.dart';

class AppData {
  User user;
  Accounts accounts;
  Budgeting budgeting;

  AppData({
    required this.user,
    required this.accounts,
    required this.budgeting,
  });

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'accounts': accounts.toJson(),
        'budgeting': budgeting.toJson(),
      };

  factory AppData.fromJson(Map<String, dynamic> json) => AppData(
        user: User.fromJson(json['user']),
        accounts: Accounts.fromJson(json['accounts']),
        budgeting: Budgeting.fromJson(json['budgeting']),
      );
}

class StorageService {
  Future<String> get _filePath async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/app_data.json';
  }

  Future<void> save(AppData data) async {
    final path = await _filePath;
    final file = File(path);
    await file.writeAsString(jsonEncode(data.toJson()));
    print('Data saved to $path');
  }

  Future<AppData?> load() async {
    final path = await _filePath;
    final file = File(path);
    if (!await file.exists()) {
      print('No saved data found at $path');
      return null;
    }
    final jsonString = await file.readAsString();
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return AppData.fromJson(json);
  }
}