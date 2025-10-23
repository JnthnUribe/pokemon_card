import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

class MockPokemonCardRepository extends Mock implements PokemonCardRepository {}

void main() {
  group('PokemonCardBloc', () {
    late MockPokemonCardRepository mockPokemonCardRepository;

    const mockCard = PokemonCard(id: '1', name: 'Pikachu', imageUrl: 'url');
    final mockCardsPage1 = List.generate(
      20,
      (i) => PokemonCard(id: 'p1-$i', name: 'Card $i', imageUrl: 'url'),
    );
    final mockCardsPage2 = List.generate(
      10,
      (i) => PokemonCard(id: 'p2-$i', name: 'Card ${i + 20}', imageUrl: 'url'),
    );

    setUp(() {
      mockPokemonCardRepository = MockPokemonCardRepository();
      when(() => mockPokemonCardRepository.getCards(page: 1))
          .thenAnswer((_) async => mockCardsPage1);
      when(() => mockPokemonCardRepository.getCards(page: 2))
          .thenAnswer((_) async => mockCardsPage2);
      when(() => mockPokemonCardRepository.searchCards(name: 'pika', page: 1))
          .thenAnswer((_) async => [mockCard]);
    });

    PokemonCardBloc buildBloc() =>
        PokemonCardBloc(pokemonCardRepository: mockPokemonCardRepository);

    test('initial state is correct', () {
      expect(buildBloc().state, const PokemonCardState());
    });

    group('CardsFetched', () {
      blocTest<PokemonCardBloc, PokemonCardState>(
        'emits [success] with cards on initial fetch',
        build: buildBloc,
        act: (bloc) => bloc.add(CardsFetched()),
        expect: () => [
          PokemonCardState(
            status: PokemonCardStatus.success,
            cards: mockCardsPage1,
          ),
        ],
      );

      blocTest<PokemonCardBloc, PokemonCardState>(
        'emits more cards on subsequent fetch (pagination)',
        build: buildBloc,
        seed: () => PokemonCardState(
          status: PokemonCardStatus.success,
          cards: mockCardsPage1,
        ),
        act: (bloc) => bloc.add(CardsFetched()),
        expect: () => [
          PokemonCardState(
            status: PokemonCardStatus.success,
            cards: [...mockCardsPage1, ...mockCardsPage2],
          ),
        ],
      );
    });

    group('CardsSearched', () {
      blocTest<PokemonCardBloc, PokemonCardState>(
        'emits [initial, success] with search results',
        setUp: () {
          when(() => mockPokemonCardRepository.searchCards(name: 'pika', page: 1))
              .thenAnswer((_) async => [mockCard]);
        },
        build: buildBloc,
        act: (bloc) async {
          bloc.add(const CardsSearched('pika'));
          await Future.delayed(const Duration(milliseconds: 500));
        },
        expect: () => [
          const PokemonCardState(status: PokemonCardStatus.initial, cards: []),
          const PokemonCardState(
            status: PokemonCardStatus.success,
            cards: [mockCard],
            hasReachedMax: true,
            searchQuery: 'pika',
          ),
        ],
      );
    });

    group('CardsRefreshed', () {
      blocTest<PokemonCardBloc, PokemonCardState>(
        'emits [initial, success] with page 1 when not searching',
        build: buildBloc,
        seed: () => PokemonCardState(status: PokemonCardStatus.success, cards: mockCardsPage2),
        act: (bloc) => bloc.add(CardsRefreshed()),
        expect: () => [
          const PokemonCardState(status: PokemonCardStatus.initial, cards: []),
          PokemonCardState(
            status: PokemonCardStatus.success,
            cards: mockCardsPage1,
            hasReachedMax: false,
          ),
        ],
      );

      blocTest<PokemonCardBloc, PokemonCardState>(
        'emits [initial, success] with search results when searching',
        build: buildBloc,
        seed: () => const PokemonCardState(
          status: PokemonCardStatus.success,
          cards: [],
          searchQuery: 'pika',
        ),
        act: (bloc) => bloc.add(CardsRefreshed()),
        expect: () => [
          const PokemonCardState(
            status: PokemonCardStatus.initial,
            cards: [],
            searchQuery: 'pika',
          ),
          const PokemonCardState(
            status: PokemonCardStatus.success,
            cards: [mockCard],
            hasReachedMax: true,
            searchQuery: 'pika',
          ),
        ],
      );
    });
  });
}