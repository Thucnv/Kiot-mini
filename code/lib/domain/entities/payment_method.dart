/// Payment method codes used throughout the app.
/// Always store these codes in the database, never the display labels.
/// Use [PaymentMethodX.label] to get the display label for the UI.
enum PaymentMethod {
  cash,
  transfer,
  card,
}

extension PaymentMethodX on PaymentMethod {
  /// The raw string code stored in the database.
  String get code {
    switch (this) {
      case PaymentMethod.cash:
        return 'cash';
      case PaymentMethod.transfer:
        return 'transfer';
      case PaymentMethod.card:
        return 'card';
    }
  }

  /// Vietnamese display label for the UI layer.
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Tiền mặt';
      case PaymentMethod.transfer:
        return 'Chuyển khoản';
      case PaymentMethod.card:
        return 'Quẹt thẻ';
    }
  }

  /// Parses a raw code string from the database into a [PaymentMethod].
  /// Falls back to [PaymentMethod.cash] for unknown or legacy values.
  static PaymentMethod fromCode(String code) {
    switch (code) {
      case 'cash':
        return PaymentMethod.cash;
      case 'transfer':
        return PaymentMethod.transfer;
      case 'card':
        return PaymentMethod.card;
      default:
        // Legacy: 'Tiền mặt' was the old default stored directly in DB
        return PaymentMethod.cash;
    }
  }
}
