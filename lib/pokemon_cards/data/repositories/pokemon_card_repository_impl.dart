import 'package:dio/dio.dart';
import 'package:pokecard_dex/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  PokemonCardRepositoryImpl({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  final String _baseUrl = 'https://api.pokemontcg.io/v2';

  @override
  Future<PokemonCard> getCardById({required String id}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/cards/$id',
      );
      if (response.statusCode == 200 && response.data != null) {
        final result = response.data!['data'] as Map<String, dynamic>;
        final card = PokemonCardModel.fromJson(result).toEntity();
        return card;
      } else {
        throw Exception('Failed to load Pokémon card');
      }
    } on DioException catch (e) {
      throw Exception('Failed to load Pokémon card: ${e.message}');
    }
  }

  @override
  Future<List<PokemonCard>> queryCards({
    String? name,
    Set<String>? types,
    required int page,
    int pageSize = 20,
  }) async {
    try {
      final queryParts = <String>[];
      if (name != null && name.isNotEmpty) {
        queryParts.add('name:${name}*');
      }
      if (types != null && types.isNotEmpty) {
        queryParts.add('types:(${types.join(' OR ')})');
      }

      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/cards',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          'orderBy': 'name',
          if (queryParts.isNotEmpty) 'q': queryParts.join(' '),
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data!['data'] as List;
        return results
            .map((cardData) =>
                PokemonCardModel.fromJson(cardData as Map<String, dynamic>)
                    .toEntity())
            .toList();
      } else {
        throw Exception('Failed to load Pokémon cards');
      }
    } on DioException catch (e) {
      throw Exception('Failed to load Pokémon cards: ${e.message}');
    }
  }
}