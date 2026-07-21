// lib/pages/reservation/reservation_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:hotel_ya/components/wallet_bottom_nav.dart';
import 'package:hotel_ya/cubits/reservation/reservation_cubit.dart';
import 'package:hotel_ya/cubits/reservation/reservation_state.dart';

class ReservationPage extends StatelessWidget {
  final Map<String, dynamic> hotel;
  final Map<String, dynamic> room;
  final Map<String, dynamic> roomType;

  const ReservationPage({
    super.key,
    required this.hotel,
    required this.room,
    required this.roomType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReservationCubit(),
      child: _ReservationView(hotel: hotel, room: room, roomType: roomType),
    );
  }
}

class _ReservationView extends StatelessWidget {
  final Map<String, dynamic> hotel;
  final Map<String, dynamic> room;
  final Map<String, dynamic> roomType;

  const _ReservationView({
    required this.hotel,
    required this.room,
    required this.roomType,
  });

  // ── Getters ────────────────────────────────────────────────────────────────
  String get hotelName => hotel['name']?.toString() ?? 'Hotel';
  String get roomNumber => room['room_number']?.toString() ?? '---';
  String get roomImageUrl => room['image_url']?.toString() ?? '';
  String get roomTypeName =>
      roomType['name']?.toString() ??
      roomType['type_name']?.toString() ??
      'Habitación';

  double get pricePerNight {
    final v = roomType['base_price'];
    if (v is int) return v.toDouble();
    if (v is double) return v;
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  int get roomCapacity {
    final v = roomType['capacity'];
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 1;
    return 1;
  }

  int get maxCompanions => (roomCapacity - 1).clamp(0, 99);

  // ── Helpers ────────────────────────────────────────────────────────────────
  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  Future<void> _pickDate(BuildContext context, {required bool isCheckIn}) async {
    final cubit = context.read<ReservationCubit>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    if (isCheckIn) {
      cubit.setCheckIn(picked);
    } else {
      cubit.setCheckOut(picked);
    }
  }

  void _continueReservation(BuildContext context) {
    final state = context.read<ReservationCubit>().state;

    if (state.checkIn == null || state.checkOut == null) {
      _showSnack(context, "Por favor seleccione check-in y check-out");
      return;
    }
    if (!state.checkOut!.isAfter(state.checkIn!)) {
      _showSnack(context, "El check-out debe ser después del check-in");
      return;
    }
    for (final g in state.guests) {
      if (g.name.trim().isEmpty ||
          g.lastname.trim().isEmpty ||
          g.documentNumber.trim().isEmpty ||
          g.relation.trim().isEmpty ||
          g.age <= 0) {
        _showSnack(context, "Complete todos los datos de los acompañantes");
        return;
      }
      if (g.documentNumber.length != 8) {
        _showSnack(context, "El DNI debe tener 8 dígitos");
        return;
      }
    }

    final guestData = state.getGuestData();
    final nights = state.checkOut!.difference(state.checkIn!).inDays;

    context.push('/reservation/details', extra: {
      'hotelName': hotelName,
      'roomId': room['id']?.toString() ?? '',
      'roomNumber': int.tryParse(roomNumber) ?? 0,
      'roomType': roomTypeName,
      'totalGuests': guestData.length + 1,
      'total': pricePerNight * nights,
      'guests': guestData,
      'checkIn': state.checkIn!,
      'checkInHour': 12,
      'checkOut': state.checkOut!,
      'checkOutHour': 12,
      'pricePerNight': pricePerNight,
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFDDBE5C),
        elevation: 0,
        title: const Text("Reservar habitación"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      bottomNavigationBar: const WalletBottomNav(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Tarjeta del hotel ──────────────────────────────────────
            _Card(children: [
              Text(hotelName,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text("$roomTypeName - HABITACIÓN $roomNumber",
                  style: const TextStyle(fontSize: 16, letterSpacing: 0.5)),
              const SizedBox(height: 12),
              if (roomImageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(
                    roomImageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                  ),
                ),
              const SizedBox(height: 16),
              _IconRow(Icons.king_bed, "Capacidad: $roomCapacity hospedantes"),
              const SizedBox(height: 8),
              _IconRow(Icons.attach_money,
                  "Precio por noche: \$${pricePerNight.toStringAsFixed(2)}",
                  bold: true),
            ]),

            const SizedBox(height: 22),

            // ── Fechas ─────────────────────────────────────────────────
            BlocBuilder<ReservationCubit, ReservationState>(
              builder: (context, state) => Column(
                children: [
                  _DateCard(
                    title: "Check-in",
                    date: state.checkIn,
                    onTap: () => _pickDate(context, isCheckIn: true),
                  ),
                  const SizedBox(height: 14),
                  _DateCard(
                    title: "Check-out",
                    date: state.checkOut,
                    onTap: () => _pickDate(context, isCheckIn: false),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Hospedantes ────────────────────────────────────────────
            _Card(children: [
              BlocBuilder<ReservationCubit, ReservationState>(
                builder: (context, state) {
                  final companions = state.numberOfGuests;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Hospedantes",
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text("Usuario principal: 1",
                          style: TextStyle(color: Colors.grey.shade700)),
                      Text("Acompañantes: $companions de $maxCompanions",
                          style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: companions >= maxCompanions
                              ? null
                              : () => context
                                  .read<ReservationCubit>()
                                  .addGuest(maxCompanions),
                          icon: const Icon(Icons.person_add),
                          label: const Text("Agregar acompañante"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6CB4EE),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18)),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ]),

            const SizedBox(height: 20),

            // ── Formularios de acompañantes ────────────────────────────
            BlocBuilder<ReservationCubit, ReservationState>(
              buildWhen: (prev, curr) =>
                  prev.guests.length != curr.guests.length,
              builder: (context, state) => Column(
                children: List.generate(
                  state.numberOfGuests,
                  (i) => _GuestForm(
                    key: ValueKey('guest_$i'),
                    index: i,
                    guest: state.guests[i],
                    cubit: context.read<ReservationCubit>(),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ── Botón continuar ────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _continueReservation(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue[200],
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text("CONTINUAR",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.image_not_supported_outlined, size: 50),
      );
}

// ── Widgets privados ──────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) => Container(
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
          children: children,
        ),
      );
}

class _IconRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool bold;
  const _IconRow(this.icon, this.text, {this.bold = false});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: const Color(0xFFD4AF37)),
          const SizedBox(width: 8),
          Text(text,
              style: TextStyle(
                fontSize: bold ? 17 : 15,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      );
}

class _DateCard extends StatelessWidget {
  final String title;
  final DateTime? date;
  final VoidCallback onTap;
  const _DateCard(
      {required this.title, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_month, color: Color(0xFFD4AF37)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(
                      date != null
                          ? DateFormat("dd/MM/yyyy").format(date!)
                          : "Seleccionar día",
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text("Hora fija: 12:00",
                        style: TextStyle(fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _GuestForm extends StatelessWidget {
  final int index;
  final dynamic guest;
  final ReservationCubit cubit;
  const _GuestForm({
    super.key,
    required this.index,
    required this.guest,
    required this.cubit,
  });

  static final _lettersOnly = FilteringTextInputFormatter.allow(
    RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'),
  );
  static final _digitsOnly = FilteringTextInputFormatter.digitsOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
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
          // Header
          Row(
            children: [
              const Icon(Icons.person, color: Color(0xFFD4AF37)),
              const SizedBox(width: 8),
              Expanded(
                child: Text("Acompañante ${index + 1}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                onPressed: () => cubit.removeGuest(index),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Nombre / Apellidos
          Row(children: [
            Expanded(
                child: _field(
              label: "Nombre",
              icon: Icons.badge_outlined,
              initial: guest.name,
              formatters: [_lettersOnly],
              onChanged: (v) => cubit.updateGuest(index, name: v),
            )),
            const SizedBox(width: 10),
            Expanded(
                child: _field(
              label: "Apellidos",
              icon: Icons.badge,
              initial: guest.lastname,
              formatters: [_lettersOnly],
              onChanged: (v) => cubit.updateGuest(index, lastName: v),
            )),
          ]),
          const SizedBox(height: 10),

          // DNI / Edad
          Row(children: [
            Expanded(
                child: _field(
              label: "DNI",
              icon: Icons.credit_card,
              initial: guest.documentNumber,
              keyboard: TextInputType.number,
              maxLength: 8,
              formatters: [_digitsOnly, LengthLimitingTextInputFormatter(8)],
              onChanged: (v) => cubit.updateGuest(index, dni: v),
            )),
            const SizedBox(width: 10),
            Expanded(
                child: _field(
              label: "Edad",
              icon: Icons.cake_outlined,
              initial: guest.age == 0 ? "" : guest.age.toString(),
              keyboard: TextInputType.number,
              maxLength: 3,
              formatters: [_digitsOnly, LengthLimitingTextInputFormatter(3)],
              onChanged: (v) =>
                  cubit.updateGuest(index, age: int.tryParse(v) ?? 0),
            )),
          ]),
          const SizedBox(height: 10),

          // Parentesco
          _field(
            label: "Parentesco",
            icon: Icons.group_outlined,
            initial: guest.relation,
            formatters: [_lettersOnly],
            onChanged: (v) => cubit.updateGuest(index, relation: v),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required IconData icon,
    required String initial,
    required ValueChanged<String> onChanged,
    List<TextInputFormatter> formatters = const [],
    TextInputType keyboard = TextInputType.name,
    int? maxLength,
  }) =>
      TextFormField(
        initialValue: initial,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          counterText: "",
        ),
        keyboardType: keyboard,
        maxLength: maxLength,
        inputFormatters: formatters,
        onChanged: onChanged,
      );
}
