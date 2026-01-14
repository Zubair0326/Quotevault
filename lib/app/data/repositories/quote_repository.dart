import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quote_model.dart';

class QuoteRepository {
  final _supabase = Supabase.instance.client;

  Future<List<Quote>> getQuotes({
    int page = 0,
    int limit = 20,
    String? category,
    String? searchQuery,
    String? author,
  }) async {
    try {
      var query = _supabase.from('quotes').select();

      if (category != null && category.isNotEmpty) {
        query = query.eq('category', category);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('text', '%$searchQuery%');
      }

      if (author != null && author.isNotEmpty) {
        query = query.ilike('author', '%$author%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      return (response as List).map((json) => Quote.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Quote?> getDailyQuote() async {
    try {
      // Get a random quote
      final response = await _supabase
          .from('quotes')
          .select()
          .limit(1)
          .order('created_at', ascending: false);

      if (response.isNotEmpty) {
        return Quote.fromJson(response.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _supabase
          .from('quotes')
          .select('category')
          .order('category');

      final categories = (response as List)
          .map((item) => item['category'] as String)
          .toSet()
          .toList();

      return categories;
    } catch (e) {
      return ['Motivation', 'Love', 'Success', 'Wisdom', 'Humor'];
    }
  }

  Future<List<String>> getAuthors() async {
    try {
      final response = await _supabase
          .from('quotes')
          .select('author')
          .order('author');

      final authors = (response as List)
          .map((item) => item['author'] as String)
          .toSet()
          .toList();

      return authors;
    } catch (e) {
      return [];
    }
  }
}