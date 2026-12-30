part of 'cart_bloc.dart';

class CartState extends Equatable {
  final List<BookModel> items;

  const CartState({this.items = const []});

  int get count => items.length;
  bool containsBook(int bookId) => items.any((book) => book.id == bookId);

  @override
  List<Object?> get props => [items];
}
