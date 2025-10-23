part of 'pokemon_card_detail_bloc.dart';

sealed class PokemonCardDetailEvent extends Equatable {
  const PokemonCardDetailEvent();

  @override
  List<Object> get props => [];
}

final class CardDetailFetched extends PokemonCardDetailEvent {
  const CardDetailFetched({required this.id});
  final String id;

  @override
  List<Object> get props => [id];
}
