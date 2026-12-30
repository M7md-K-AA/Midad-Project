part of 'borrowings_bloc.dart';

abstract class BorrowingsEvent extends Equatable {
  const BorrowingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadBorrowingsEvent extends BorrowingsEvent {
  const LoadBorrowingsEvent();
}

class CreateBorrowOrderEvent extends BorrowingsEvent {
  final CreateBorrowOrderRequestModel request;

  const CreateBorrowOrderEvent(this.request);

  @override
  List<Object?> get props => [request];
}
