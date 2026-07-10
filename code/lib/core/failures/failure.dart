class Failure {
  final String message;
  final dynamic error;

  const Failure(this.message, [this.error]);

  @override
  String toString() => message;
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, [super.error]);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class InventoryFailure extends Failure {
  const InventoryFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}
