// hotel_ya/lib/pages/rooms/rooms_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hotel_ya/cubits/rooms/rooms_cubit.dart';
import 'package:hotel_ya/cubits/rooms/rooms_state.dart';
import 'package:hotel_ya/repositories/hotel_repository.dart';
import '../../models/hotel_model.dart';
import '../../models/room_model.dart';

class RoomPage extends StatelessWidget {
  final RoomModel room;
  final HotelModel hotel;
  const RoomPage({super.key, required this.room, required this.hotel});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RoomsCubit(HotelRepository())
        ..loadRoomData(room: room, hotel: hotel),
      child: const _RoomView(),
    );
  }
}

class _RoomView extends StatelessWidget {
  const _RoomView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation: 0),
      body: BlocBuilder<RoomsCubit, RoomsState>(
        builder: (context, state) {
          if (state is RoomsLoading || state is RoomsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RoomsError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          final loaded = state as RoomsLoaded;
          final roomData = loaded.room;
          final hotelData = loaded.hotel;
          final typeData = loaded.roomType;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotelData.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text('HABITACIÓN ${roomData.roomNumber}'),

                  const SizedBox(height: 10),

                  Image.network(
                    roomData.imageUrl,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    cacheWidth: 800,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                            ? child
                            : Container(
                                height: 200,
                                width: double.infinity,
                                color: Colors.grey.shade100,
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.bed, size: 60, color: Colors.grey),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(typeData?.description ?? ''),

                  const SizedBox(height: 20),

                  Text(
                    'Precio: \$${typeData?.basePrice ?? roomData.basePrice}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: () {
                      context.go(
                        '/reservation',
                        extra: {
                          'hotel': hotelData.toJson(),
                          'room': roomData.toJson(),
                          'roomType': typeData?.toJson() ?? roomData.toJson(),
                        },
                      );
                    },
                    child: const Text(
                      'RESERVAR',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Theme.of(context).primaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'CALIFICAR',
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
