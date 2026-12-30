part of 'cart_bloc.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class AddBookToCart extends CartEvent {
  final BookModel book;

  const AddBookToCart(this.book);

  @override
  List<Object?> get props => [book];
}

class RemoveBookFromCart extends CartEvent {
  final int bookId;

  const RemoveBookFromCart(this.bookId);

  @override
  List<Object?> get props => [bookId];
}

class ClearCart extends CartEvent {
  const ClearCart();
}
