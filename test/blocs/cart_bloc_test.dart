import 'package:flutter_test/flutter_test.dart';
import 'package:midad_project/blocs/cart_bloc/cart_bloc.dart';
import 'package:midad_project/models/models.dart';

void main() {
  test('cart keeps only one book for each id', () async {
    final bloc = CartBloc();
    const book = BookModel(
      id: 7,
      categoryId: 2,
      name: 'First title',
      author: 'Author',
      price: 10,
      quantity: 1,
    );
    const anotherBook = BookModel(
      id: 8,
      categoryId: 2,
      name: 'Another title',
      author: 'Author',
      price: 12,
      quantity: 1,
    );

    final firstBookAdded = bloc.stream.first;
    bloc.add(const AddBookToCart(book));
    await firstBookAdded;

    final nextBookAdded = bloc.stream.first;
    bloc.add(AddBookToCart(book.copyWith(name: 'Duplicate title')));
    bloc.add(const AddBookToCart(anotherBook));
    await nextBookAdded;

    expect(bloc.state.items, [book, anotherBook]);
    await bloc.close();
  });
}
