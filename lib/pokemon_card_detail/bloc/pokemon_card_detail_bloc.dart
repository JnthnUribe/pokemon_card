import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

part 'pokemon_card_detail_event.dart';
part 'pokemon_card_detail_state.dart';

class PokemonCardDetailBloc
    extends Bloc<PokemonCardDetailEvent, PokemonCardDetailState> {
  PokemonCardDetailBloc({required PokemonCardRepository pokemonCardRepository})
    : _pokemonCardRepository = pokemonCardRepository,
      super(const PokemonCardDetailState()) {
    on<CardDetailFetched>(_onCardDetailFetched);
  }

  final PokemonCardRepository _pokemonCardRepository;

  Future<void> _onCardDetailFetched(
    CardDetailFetched event,
    Emitter<PokemonCardDetailState> emit,
  ) async {
    emit(state.copyWith(status: PokemonCardDetailStatus.loading));
    try {
      final card = await _pokemonCardRepository.getCardById(id: event.id);
      emit(state.copyWith(status: PokemonCardDetailStatus.success, card: card));
    } on Exception catch (_) {
      emit(state.copyWith(status: PokemonCardDetailStatus.failure));
    }
  }
}
