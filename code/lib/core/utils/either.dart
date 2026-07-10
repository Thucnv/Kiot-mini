abstract class Either<L, R> {
  const Either();

  factory Either.left(L value) => Left(value);
  factory Either.right(R value) => Right(value);

  B fold<B>(
    B Function(L left) onLeft,
    B Function(R right) onRight,
  );
}

class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);

  @override
  B fold<B>(B Function(L left) onLeft, B Function(R right) onRight) {
    return onLeft(value);
  }
}

class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);

  @override
  B fold<B>(B Function(L left) onLeft, B Function(R right) onRight) {
    return onRight(value);
  }
}

 class Unit {
   const Unit();
 }

 const unit = Unit();
