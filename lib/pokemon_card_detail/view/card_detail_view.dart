import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokecard_dex/pokemon_card_detail/bloc/pokemon_card_detail_bloc.dart';

class CardDetailView extends StatelessWidget {
  const CardDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card Details')),
      body: BlocBuilder<PokemonCardDetailBloc, PokemonCardDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case PokemonCardDetailStatus.failure:
              return const Center(child: Text('Failed to fetch card details'));
            case PokemonCardDetailStatus.initial:
            case PokemonCardDetailStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case PokemonCardDetailStatus.success:
              if (state.card == null) {
                return const Center(child: Text('Card not found'));
              }
              final card = state.card!;
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.network(
                        card.imageUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.error, size: 50),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        card.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'HP: ${card.hp ?? 'N/A'} - ${card.supertype ?? 'Unknown'}',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
          }
        },
      ),
    );
  }
}
