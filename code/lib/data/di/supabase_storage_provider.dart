import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'supabase_storage_provider.g.dart';

@riverpod
SupabaseStorageClient supabaseStorage(SupabaseStorageRef ref) {
  return Supabase.instance.client.storage;
}
