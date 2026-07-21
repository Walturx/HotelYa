// lib/cubits/search/search_state.dart

import 'package:hotel_ya/models/hotel_model.dart';

/// Estados posibles de la pantalla de búsqueda.
/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class SearchState {}

/// Estado inicial, antes de cargar nada.
class SearchInitial extends SearchState {}

/// Cargando hoteles desde el service.
class SearchLoading extends SearchState {}

/// Hoteles cargados. Expone la lista filtrada y el query actual.
class SearchLoaded extends SearchState {
  final List<HotelModel> hotels;
  final String query;

  SearchLoaded({required this.hotels, this.query = ''});

  SearchLoaded copyWith({List<HotelModel>? hotels, String? query}) {
    return SearchLoaded(
      hotels: hotels ?? this.hotels,
      query: query ?? this.query,
    );
  }
}

/// Error al cargar los hoteles.
class SearchError extends SearchState {
  final String message;
  SearchError({required this.message});
}
