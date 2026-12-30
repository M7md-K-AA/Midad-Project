import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/models/models.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddBookToCart>((event, emit) {
      if (state.containsBook(event.book.id)) return;
      emit(CartState(items: [...state.items, event.book]));
    });
    on<RemoveBookFromCart>((event, emit) {
      emit(
        CartState(
          items: state.items.where((book) => book.id != event.bookId).toList(),
        ),
      );
    });
    on<ClearCart>((event, emit) => emit(const CartState()));
  }
}
