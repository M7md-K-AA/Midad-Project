import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/errors/api_exception.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/services/borrow_order_service.dart';

part 'borrowings_event.dart';
part 'borrowings_state.dart';

class BorrowingsBloc extends Bloc<BorrowingsEvent, BorrowingsState> {
  final BorrowOrderService _service;

  BorrowingsBloc(this._service) : super(const BorrowingsInitial()) {
    on<LoadBorrowingsEvent>(_onLoad);
    on<CreateBorrowOrderEvent>(_onCreate);
  }

  Future<void> _onLoad(
    LoadBorrowingsEvent event,
    Emitter<BorrowingsState> emit,
  ) async {
    emit(const BorrowingsLoading());
    try {
      emit(BorrowingsLoaded(await _service.getOrders()));
    } catch (error) {
      emit(BorrowingsError(_failure(error)));
    }
  }

  Future<void> _onCreate(
    CreateBorrowOrderEvent event,
    Emitter<BorrowingsState> emit,
  ) async {
    emit(const BorrowingsCreating());
    try {
      emit(BorrowingsCreateSuccess(await _service.createOrder(event.request)));
    } catch (error) {
      emit(BorrowingsError(_failure(error)));
    }
  }

  String _failure(Object error) => error is ApiException
      ? error.message
      : AppStrings.somethingWentWrong.tr();
}
