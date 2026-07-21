// lib/cubits/search/search_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/search/search_state.dart';
import 'package:hotel_ya/models/hotel_model.dart';
import 'package:hotel_ya/repositories/hotel_repository.dart';

class SearchCubit extends Cubit<SearchState> {
  final HotelRepository _hotelRepository;

  SearchCubit(this._hotelRepository) : super(SearchInitial());

  /// Lista completa en memoria (fuente de verdad para el filtrado).
  List<HotelModel> _allHotels = [];

  /// Carga los hoteles desde el service.
  Future<void> loadHotels() async {
    emit(SearchLoading());
    try {
      _allHotels = await _hotelRepository.getHotels();
      emit(SearchLoaded(hotels: _allHotels));
    } catch (e) {
      emit(SearchError(message: 'Error al cargar hoteles: $e'));
    }
  }

  /// Filtra por nombre o descripción sin volver a llamar al service.
  void updateSearch(String value) {
    if (state is! SearchLoaded) return;
    final current = state as SearchLoaded;

    if (value.trim().isEmpty) {
      emit(current.copyWith(hotels: _allHotels, query: ''));
      return;
    }

    final query = value.toLowerCase();
    final filtered = _allHotels.where((hotel) {
      return hotel.name.toLowerCase().contains(query) ||
          hotel.description.toLowerCase().contains(query);
    }).toList();

    emit(current.copyWith(hotels: filtered, query: value));
  }
}
