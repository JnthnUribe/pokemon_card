import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';

abstract class PokemonCardRepository {
  Future<PokemonCard> getCardById({required String id});
  Future<List<PokemonCard>> queryCards({
    String? name,
    Set<String>? types,
    required int page,
    int pageSize = 20,
  });
}
