import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokecard_dex/pokemon_cards/widgets/bottom_loader.dart';
import 'package:pokecard_dex/pokemon_cards/widgets/card_list_item.dart';

class CardsView extends StatefulWidget {
  const CardsView({super.key});

  @override
  State<CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<CardsView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  // Hardcoded list of Pokémon types for the filter drawer
  final List<String> _pokemonTypes = [
    'Colorless', 'Darkness', 'Dragon', 'Fairy', 'Fighting', 'Fire',
    'Grass', 'Lightning', 'Metal', 'Psychic', 'Water'
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search Pokémon by name...',
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  context.read<PokemonCardBloc>().add(CardsRefreshed());
                },
              ),
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: BlocBuilder<PokemonCardBloc, PokemonCardState>(
          builder: (context, state) {
            return ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Filter by Type',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ..._pokemonTypes.map((type) {
                  return CheckboxListTile(
                    title: Text(type),
                    value: state.activeFilters.contains(type),
                    onChanged: (bool? value) {
                      final currentFilters = Set<String>.from(state.activeFilters);
                      if (value == true) {
                        currentFilters.add(type);
                      } else {
                        currentFilters.remove(type);
                      }
                      context.read<PokemonCardBloc>().add(FilterChanged(currentFilters));
                    },
                  );
                }).toList(),
              ],
            );
          },
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<PokemonCardBloc>().add(CardsRefreshed());
        },
        child: BlocBuilder<PokemonCardBloc, PokemonCardState>(
          builder: (context, state) {
            switch (state.status) {
              case PokemonCardStatus.failure:
                return const Center(child: Text('Fallo al obtener las cartas'));
              case PokemonCardStatus.success:
                if (state.cards.isEmpty) {
                  return const Center(child: Text('No se encontraron cartas'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: state.hasReachedMax
                      ? state.cards.length
                      : state.cards.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    return index >= state.cards.length
                        ? const BottomLoader()
                        : CardListItem(card: state.cards[index]);
                  },
                );
              case PokemonCardStatus.initial:
                return const Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<PokemonCardBloc>().add(CardsFetched());
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    if (query.isNotEmpty) {
      context.read<PokemonCardBloc>().add(CardsSearched(query));
    } else {
      // Optional: refresh to all cards if search is cleared
      // This is handled by the clear button for now
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    return currentScroll >= (maxScroll * 0.9);
  }
}
