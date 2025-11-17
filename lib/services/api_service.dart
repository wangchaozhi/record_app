import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/record.dart';

import '../config/api_config.dart';

// 统一 API 响应格式
class ApiResponse<T> {
  final int code;
  final String msg;
  final T? data;

  ApiResponse({
    required this.code,
    required this.msg,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromJsonT) {
    return ApiResponse<T>(
      code: json['code'] as int,
      msg: json['msg'] as String,
      data: json['data'] != null && fromJsonT != null ? fromJsonT(json['data']) : json['data'] as T?,
    );
  }

  bool get isSuccess => code >= 200 && code < 300;
}

class ApiService {
  static String get _apiBase => ApiConfig.apiBase;

  // 获取所有记录
  static Future<List<Record>> listRecords() async {
    try {
      final response = await http.get(Uri.parse('$_apiBase/records'));
      final body = response.body;
      if (body.isEmpty || body.trim().isEmpty) {
        return [];
      }
      final decoded = json.decode(body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<List<Record>>.fromJson(
        decoded,
        (data) {
          if (data == null) return [];
          if (data is List) {
            return data.map((json) => Record.fromJson(json as Map<String, dynamic>)).toList();
          }
          return [];
        },
      );
      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.msg);
      }
      return apiResponse.data ?? [];
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 获取单条记录
  static Future<Record> getRecord(int id) async {
    try {
      final response = await http.get(Uri.parse('$_apiBase/records/$id'));
      final body = response.body;
      if (body.isEmpty) {
        throw Exception('Empty response body');
      }
      final decoded = json.decode(body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<Record>.fromJson(
        decoded,
        (data) => Record.fromJson(data as Map<String, dynamic>),
      );
      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.msg);
      }
      if (apiResponse.data == null) {
        throw Exception('Record not found');
      }
      return apiResponse.data!;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 创建记录
  static Future<Record> createRecord({
    required DateTime occurredAt,
    required int durationMinutes,
    String note = '',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiBase/records'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          'durationMinutes': durationMinutes,
          'note': note,
        }),
      );
      final body = response.body;
      if (body.isEmpty) {
        throw Exception('Empty response body');
      }
      final decoded = json.decode(body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<Record>.fromJson(
        decoded,
        (data) => Record.fromJson(data as Map<String, dynamic>),
      );
      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.msg);
      }
      if (apiResponse.data == null) {
        throw Exception('Failed to create record');
      }
      return apiResponse.data!;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 更新记录
  static Future<Record> updateRecord({
    required int id,
    required DateTime occurredAt,
    required int durationMinutes,
    String note = '',
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$_apiBase/records/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          'durationMinutes': durationMinutes,
          'note': note,
        }),
      );
      final body = response.body;
      if (body.isEmpty) {
        throw Exception('Empty response body');
      }
      final decoded = json.decode(body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<Record>.fromJson(
        decoded,
        (data) => Record.fromJson(data as Map<String, dynamic>),
      );
      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.msg);
      }
      if (apiResponse.data == null) {
        throw Exception('Failed to update record');
      }
      return apiResponse.data!;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 删除记录
  static Future<void> deleteRecord(int id) async {
    try {
      final response = await http.delete(Uri.parse('$_apiBase/records/$id'));
      final body = response.body;
      if (body.isNotEmpty) {
        final decoded = json.decode(body) as Map<String, dynamic>;
        final apiResponse = ApiResponse.fromJson(decoded, null);
        if (!apiResponse.isSuccess) {
          throw Exception(apiResponse.msg);
        }
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 统计指定时间区间内的记录数量
  static Future<int> countRecordsBetween(DateTime start, DateTime end) async {
    try {
      final startStr = start.toUtc().toIso8601String();
      final endStr = end.toUtc().toIso8601String();
      final response = await http.get(
        Uri.parse('$_apiBase/stats?start=$startStr&end=$endStr'),
      );
      final body = response.body;
      if (body.isEmpty) {
        return 0;
      }
      final decoded = json.decode(body) as Map<String, dynamic>;
      final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
        decoded,
        (data) => data as Map<String, dynamic>,
      );
      if (!apiResponse.isSuccess) {
        throw Exception(apiResponse.msg);
      }
      if (apiResponse.data == null) {
        return 0;
      }
      return (apiResponse.data!['count'] as int?) ?? 0;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}

