// lib/cubits/payment_qr/payment_qr_state.dart

/// Patrón de 4 estados: Initial -> Loading -> Loaded / Error
abstract class PaymentQRState {}

class PaymentQRInitial extends PaymentQRState {}

/// Sumando estrellas al usuario.
class PaymentQRLoading extends PaymentQRState {}

class PaymentQRLoaded extends PaymentQRState {
  final int starsAwarded;
  final int totalStars;
  final bool isSavingPdf;

  PaymentQRLoaded({
    required this.starsAwarded,
    required this.totalStars,
    this.isSavingPdf = false,
  });

  PaymentQRLoaded copyWith({
    int? starsAwarded,
    int? totalStars,
    bool? isSavingPdf,
  }) {
    return PaymentQRLoaded(
      starsAwarded: starsAwarded ?? this.starsAwarded,
      totalStars: totalStars ?? this.totalStars,
      isSavingPdf: isSavingPdf ?? this.isSavingPdf,
    );
  }
}

class PaymentQRError extends PaymentQRState {
  final String message;
  PaymentQRError({required this.message});
}
