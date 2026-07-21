// lib/cubits/payment/payment_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_ya/cubits/payment/payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit() : super(PaymentState());

  void setCountry(String v) => emit(state.copyWith(country: v));
  void setEmail(String v) => emit(state.copyWith(email: v));
  void setFirstName(String v) => emit(state.copyWith(firstName: v));
  void setLastName(String v) => emit(state.copyWith(lastName: v));
  void setCvv(String v) => emit(state.copyWith(cvv: v));
  void setExpiryDate(String v) => emit(state.copyWith(expiryDate: v));

  /// Actualiza el número de tarjeta y detecta el tipo en una sola emisión.
  void setCardNumber(String v) {
    emit(state.copyWith(cardNumber: v, cardType: _detectCardType(v)));
  }

  String _detectCardType(String value) {
    if (value.startsWith('4')) return 'VISA';
    if (value.startsWith('5') || value.startsWith('2')) return 'MASTERCARD';
    if (value.startsWith('34') || value.startsWith('37')) return 'AMEX';
    return '';
  }
}
