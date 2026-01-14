import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/collection_model.dart';
import '../models/quote_model.dart';

class CollectionRepository {
  final _supabase = Supabase.instance.client;

  Future<List<Collection>> getCollections() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('collections')
          .select('*, collection_quotes(count)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (response as List).map((json) {
        final collection = Collection.fromJson(json);
        final count = json['collection_quotes'] as List;
        return Collection(
          id: collection.id,
          userId: collection.userId,
          name: collection.name,
          description: collection.description,
          createdAt: collection.createdAt,
          quoteCount: count.isNotEmpty ? count[0]['count'] ?? 0 : 0,
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Collection?> createCollection(String name, String? description) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase.from('collections').insert({
        'user_id': user.id,
        'name': name,
        'description': description,
      }).select().single();

      return Collection.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteCollection(String collectionId) async {
    try {
      await _supabase.from('collections').delete().eq('id', collectionId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateCollection(
    String collectionId,
    String name,
    String? description,
  ) async {
    try {
      await _supabase.from('collections').update({
        'name': name,
        'description': description,
      }).eq('id', collectionId);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Quote>> getCollectionQuotes(String collectionId) async {
    try {
      final response = await _supabase
          .from('collection_quotes')
          .select('quote_id, quotes(*)')
          .eq('collection_id', collectionId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => Quote.fromJson(item['quotes']))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> addQuoteToCollection(String collectionId, String quoteId) async {
    try {
      await _supabase.from('collection_quotes').insert({
        'collection_id': collectionId,
        'quote_id': quoteId,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeQuoteFromCollection(
    String collectionId,
    String quoteId,
  ) async {
    try {
      await _supabase
          .from('collection_quotes')
          .delete()
          .eq('collection_id', collectionId)
          .eq('quote_id', quoteId);
      return true;
    } catch (e) {
      return false;
    }
  }
}