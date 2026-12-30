part of 'borrowings_bloc.dart';

abstract class BorrowingsState extends Equatable {
  const BorrowingsState();

  @override
  List<Object?> get props => [];
}

class BorrowingsInitial extends BorrowingsState {
  const BorrowingsInitial();
}

class BorrowingsLoading extends BorrowingsState {
  const BorrowingsLoading();
}

class BorrowingsLoaded extends BorrowingsState {
  final List<BorrowOrderModel> orders;

  const BorrowingsLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

class BorrowingsCreating extends BorrowingsState {
  const BorrowingsCreating();
}

class BorrowingsCreateSuccess extends BorrowingsState {
  final BorrowOrderModel order;

  const BorrowingsCreateSuccess(this.order);

  @override
  List<Object?> get props => [order];
}

class BorrowingsError extends BorrowingsState {
  final String message;

  const BorrowingsError(this.message);

  @override
  List<Object?> get props => [message];
}
