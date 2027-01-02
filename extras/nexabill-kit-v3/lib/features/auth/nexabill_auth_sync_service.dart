import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NexaBillAuthSyncService {
  final SupabaseClient _supabase;

  NexaBillAuthSyncService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  Session? get currentSession => _supabase.auth.currentSession;
  User? get currentUser => _supabase.auth.currentUser;

  String get _platformName {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isWindows) return 'windows';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isIOS) return 'ios';
    return 'web';
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
    required String tenantId,
    required String deviceId,
    required String deviceName,
  }) async {
    final res = await _supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    if (res.user != null) {
      await _supabase.from('tenant_devices').upsert({
        'tenant_id': tenantId,
        'user_id': res.user!.id,
        'device_id': deviceId,
        'device_name': deviceName,
        'platform': _platformName,
        'role': 'owner',
        'can_view_cost': true,
        'last_synced_at': DateTime.now().toUtc().toIso8601String(),
        'is_active': true,
      }, onConflict: 'tenant_id,device_id');
    }
    return res;
  }

  Future<List<Map<String, dynamic>>> pullUpdatedRows({
    required String table,
    required String tenantId,
    required DateTime lastSyncedAt,
  }) async {
    final rows = await _supabase
        .from(table)
        .select()
        .eq('tenant_id', tenantId)
        .gt('updated_at', lastSyncedAt.toUtc().toIso8601String())
        .order('updated_at', ascending: true);
    return List<Map<String, dynamic>>.from(rows as List);
  }
}
