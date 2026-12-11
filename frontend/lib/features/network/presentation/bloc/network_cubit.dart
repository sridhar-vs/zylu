import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/connectivity_service.dart';
import 'network_state.dart';

class NetworkCubit extends Cubit<NetworkState> {
  NetworkCubit(this._service) : super(const NetworkState()) {
    _subscription = _service.changes.listen(
      (status) => emit(NetworkState(status: status)),
    );
    check();
  }

  final ConnectivityService _service;
  StreamSubscription<NetworkStatus>? _subscription;

  Future<void> check() async {
    final status = await _service.check();
    if (isClosed) return;
    emit(NetworkState(status: status));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
