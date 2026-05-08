import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final client = Supabase.instance.client;

  // ✅ fetch foods
  static Future<List<dynamic>> getFoods(String canteen) async {
    final response = await client
        .from('foods')
        .select()
        .eq('canteen', canteen);

    return response;
  }
  // ✅ SAVE ORDER
static Future<void> saveOrder({
  required String email,
  required List items,
  required int total,
}) async {
  await client.from('orders').insert({
    'user_email': email,
    'items': items,
    'total': total,
  });
}
// ✅ FETCH ORDERS
static Future<List<dynamic>> getOrders(String email) async {
  final response = await client
      .from('orders')
      .select()
      .eq('user_email', email)
      .order('created_at', ascending: false);

  return response;
}
}