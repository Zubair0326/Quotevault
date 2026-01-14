import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quote_model.dart';

class FavoriteRepository {
  final _supabase = Supabase.instance.client;

  Future<List<Quote>> getFavorites() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('user_favorites')
          .select('quote_id, quotes(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (response as List).map((item) {
        final quote = Quote.fromJson(item['quotes']);
        return quote.copyWith(isFavorite: true);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> addFavorite(String quoteId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      await _supabase.from('user_favorites').insert({
        'user_id': user.id,
        'quote_id': quoteId,
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeFavorite(String quoteId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      await _supabase
          .from('user_favorites')
          .delete()
          .eq('user_id', user.id)
          .eq('quote_id', quoteId);

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isFavorite(String quoteId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      final response = await _supabase
          .from('user_favorites')
          .select()
          .eq('user_id', user.id)
          .eq('quote_id', quoteId);

      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<List<String>> getFavoriteIds() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('user_favorites')
          .select('quote_id')
          .eq('user_id', user.id);

      return (response as List)
          .map((item) => item['quote_id'] as String)
          .toList();
    } catch (e) {
      return [];
    }
  }
}