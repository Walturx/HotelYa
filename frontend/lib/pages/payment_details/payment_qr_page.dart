// lib/pages/payment_details/payment_qr_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:hotel_ya/components/wallet_bottom_nav.dart';
import 'package:hotel_ya/cubits/payment_qr/payment_qr_cubit.dart';
import 'package:hotel_ya/cubits/payment_qr/payment_qr_state.dart';
import 'package:hotel_ya/repositories/payment_repository.dart';
import 'package:hotel_ya/services/reservation_pdf_service.dart';

class PaymentQRPage extends StatelessWidget {
  final String qrData;
  final String reservationId;
  final String hotelName;
  final int roomNumber;
  final int adults;
  final int children;
  final DateTime checkIn;
  final DateTime checkOut;
  final double pricePerNight;
  final List<Map<String, dynamic>> guests;

  const PaymentQRPage({
    super.key,
    required this.qrData,
    required this.reservationId,
    required this.hotelName,
    required this.roomNumber,
    required this.adults,
    required this.children,
    required this.checkIn,
    required this.checkOut,
    required this.pricePerNight,
    required this.guests,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PaymentQRCubit(PaymentRepository(), ReservationPdfService())
            ..verifyPayment(reservationId),
      child: _PaymentQRView(
        qrData: qrData,
        hotelName: hotelName,
        roomNumber: roomNumber,
        adults: adults,
        children: children,
        checkIn: checkIn,
        checkOut: checkOut,
        pricePerNight: pricePerNight,
        guests: guests,
      ),
    );
  }
}

class _PaymentQRView extends StatelessWidget {
  final String qrData;
  final String hotelName;
  final int roomNumber;
  final int adults;
  final int children;
  final DateTime checkIn;
  final DateTime checkOut;
  final double pricePerNight;
  final List<Map<String, dynamic>> guests;

  const _PaymentQRView({
    required this.qrData,
    required this.hotelName,
    required this.roomNumber,
    required this.adults,
    required this.children,
    required this.checkIn,
    required this.checkOut,
    required this.pricePerNight,
    required this.guests,
  });

  @override
  Widget build(BuildContext context) {
    final nights = checkOut.difference(checkIn).inDays;
    final total = nights * pricePerNight;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFDDBE5C),
        elevation: 0,
        centerTitle: true,
        title: const Text("Detalles Reserva"),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: const WalletBottomNav(),
      body: SafeArea(
        child: BlocConsumer<PaymentQRCubit, PaymentQRState>(
          // El snackbar de estrellas se dispara una sola vez (Loading -> Loaded).
          listenWhen: (prev, curr) =>
              prev is PaymentQRLoading && curr is PaymentQRLoaded,
          listener: (context, state) {
            final loaded = state as PaymentQRLoaded;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              content: Text(
                "⭐ Ganaste ${loaded.starsAwarded} estrellas",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ));
          },
          builder: (context, state) {
            final loaded = state is PaymentQRLoaded ? state : null;
            final isLoadingStars = state is PaymentQRLoading ||
                state is PaymentQRInitial;
            final isSavingPdf = loaded?.isSavingPdf ?? false;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: ListView(
                children: [
                  Container(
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
                        // ── Header ───────────────────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.lightBlue[200],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Text(
                              "RESUMEN RESERVA",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Datos de reserva ──────────────────────────────
                        Text("Hotel: $hotelName"),
                        const SizedBox(height: 6),
                        Text("Número habitación: $roomNumber"),
                        const SizedBox(height: 6),
                        Text("Adultos: $adults"),
                        const SizedBox(height: 6),
                        Text("Infantes: $children"),
                        const SizedBox(height: 6),
                        Text(
                            "Check-in: ${checkIn.day}/${checkIn.month}/${checkIn.year}"),
                        const SizedBox(height: 6),
                        Text(
                            "Check-out: ${checkOut.day}/${checkOut.month}/${checkOut.year}"),
                        const SizedBox(height: 6),
                        Text(
                            "Precio por noche: \$${pricePerNight.toStringAsFixed(2)}"),
                        const SizedBox(height: 6),
                        Text("Noches: $nights"),
                        const SizedBox(height: 6),
                        Text("Total: \$${total.toStringAsFixed(2)}"),

                        const SizedBox(height: 12),

                        // ── Badge estrellas ───────────────────────────────
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: const Color(0xFFDDBE5C)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star,
                                  color: Color(0xFFDDBE5C), size: 20),
                              const SizedBox(width: 8),
                              isLoadingStars
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : Text(
                                      "Estrellas totales: ${loaded?.totalStars ?? 0}  (+${loaded?.starsAwarded ?? 0})",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF7A6000),
                                      ),
                                    ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 12),

                        // ── Invitados ─────────────────────────────────────
                        const Text(
                          "INFORMACIÓN INVITADOS",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        ...guests.asMap().entries.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                "Inv. ${e.key + 1}: ${e.value['name']} ${e.value['lastName'] ?? ''} (${e.value['age']} años)",
                              ),
                            )),

                        const SizedBox(height: 30),

                        // ── QR ────────────────────────────────────────────
                        Center(
                          child: QrImageView(
                            data: qrData,
                            version: QrVersions.auto,
                            size: 250,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // ── Botón GUARDAR RESERVA (genera PDF) ────────────
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: (loaded == null || isSavingPdf)
                                ? null
                                : () => context.read<PaymentQRCubit>().savePdf(
                                      hotelName: hotelName,
                                      roomNumber: roomNumber,
                                      adults: adults,
                                      children: children,
                                      checkIn: checkIn,
                                      checkOut: checkOut,
                                      pricePerNight: pricePerNight,
                                      guests: guests,
                                    ),
                            icon: isSavingPdf
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.picture_as_pdf),
                            label: Text(
                              isSavingPdf ? "Guardando..." : "GUARDAR RESERVA",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              backgroundColor: const Color(0xFF6CB4EE),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── Botón HOME ────────────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => context.go('/home'),
                            icon: const Icon(Icons.home),
                            label: const Text("Regresar al inicio"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              backgroundColor: const Color(0xFF6CB4EE),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
