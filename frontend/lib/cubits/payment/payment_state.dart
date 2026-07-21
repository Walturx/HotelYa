// lib/cubits/payment/payment_state.dart
//
// Estado de FORMULARIO: un solo estado con copyWith (sin Loading/Loaded/Error).

class PaymentState {
  final String country;
  final String email;
  final String firstName;
  final String lastName;
  final String cardNumber;
  final String cardType;
  final String cvv;
  final String expiryDate;

  PaymentState({
    this.country = '',
    this.email = '',
    this.firstName = '',
    this.lastName = '',
    this.cardNumber = '',
    this.cardType = '',
    this.cvv = '',
    this.expiryDate = '',
  });

  PaymentState copyWith({
    String? country,
    String? email,
    String? firstName,
    String? lastName,
    String? cardNumber,
    String? cardType,
    String? cvv,
    String? expiryDate,
  }) {
    return PaymentState(
      country: country ?? this.country,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      cardNumber: cardNumber ?? this.cardNumber,
      cardType: cardType ?? this.cardType,
      cvv: cvv ?? this.cvv,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  /// Validación pura del formulario.
  bool get isValid {
    if (country.trim().isEmpty ||
        email.trim().isEmpty ||
        firstName.trim().isEmpty ||
        lastName.trim().isEmpty ||
        cardNumber.trim().isEmpty ||
        cvv.trim().isEmpty ||
        expiryDate.trim().isEmpty) {
      return false;
    }
    if (!email.contains('@')) return false;
    if (cardNumber.length != 16) return false;
    if (cvv.length != 3) return false;
    if (expiryDate.length != 5) return false;
    return true;
  }
}
