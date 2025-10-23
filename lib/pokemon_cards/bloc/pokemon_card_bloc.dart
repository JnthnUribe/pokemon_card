import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:stream_transform/stream_transform.dart';

part 'pokemon_card_event.dart';
part 'pokemon_card_state.dart';

const _throttleDuration = Duration(milliseconds: 100);
const _debounceDuration = Duration(milliseconds: 500);

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) {
    return droppable<E>().call(events.throttle(duration), mapper);
  };
}

EventTransformer<E> debounce<E>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

class PokemonCardBloc extends Bloc<PokemonCardEvent, PokemonCardState> {
  PokemonCardBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const PokemonCardState()) {
    on<CardsFetched>(
      _onCardsFetched,
      transformer: throttleDroppable(_throttleDuration),
    );
    on<CardsRefreshed>(_onCardsRefreshed);
    on<CardsSearched>(
      _onCardsSearched,
      transformer: debounce(_debounceDuration),
    );
    on<FilterChanged>(_onFilterChanged);
  }

  final PokemonCardRepository _pokemonCardRepository;

  void _onFilterChanged(
    FilterChanged event,
    Emitter<PokemonCardState> emit,
  ) {
    emit(state.copyWith(
      activeFilters: event.newFilters,
      status: PokemonCardStatus.initial,
      cards: [],
      hasReachedMax: false,
    ));
    add(CardsFetched());
  }

  Future<void> _onCardsSearched(
    CardsSearched event,
    Emitter<PokemonCardState> emit,
  ) async {
    emit(state.copyWith(
      searchQuery: event.query,
      status: PokemonCardStatus.initial,
      cards: [],
      hasReachedMax: false,
    ));
    add(CardsFetched());
  }

  Future<void> _onCardsRefreshed(
    CardsRefreshed event,
    Emitter<PokemonCardState> emit,
  ) async {
    emit(state.copyWith(
      status: PokemonCardStatus.initial,
      cards: [],
      hasReachedMax: false,
    ));
    add(CardsFetched());
  }

  Future<void> _onCardsFetched(
    CardsFetched event,
    Emitter<PokemonCardState> emit,
  ) async {
    if (state.hasReachedMax) return;

    try {
      final page = (state.cards.length / 20).floor() + 1;
      final cards = await _pokemonCardRepository.queryCards(
        name: state.searchQuery,
        types: state.activeFilters,
        page: page,
      );

      if (cards.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(
          state.copyWith(
            status: PokemonCardStatus.success,
            cards: List.of(state.cards)..addAll(cards),
            hasReachedMax: false,
          ),
        );
      }
    } on Exception catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }
}
