import 'dart:async';

import 'package:employee_app/core/network/connectivity_service.dart';
import 'package:employee_app/features/network/presentation/bloc/network_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectivity implements ConnectivityService {
  _FakeConnectivity(this.current);

  NetworkStatus current;
  final _controller = StreamController<NetworkStatus>.broadcast();

  void push(NetworkStatus status) {
    current = status;
    _controller.add(status);
  }

  @override
  Future<NetworkStatus> check() async => current;

  @override
  Stream<NetworkStatus> get changes => _controller.stream;
}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  test('starts offline when the device has no connection', () async {
    final service = _FakeConnectivity(NetworkStatus.offline);
    final cubit = NetworkCubit(service);

    await _tick();

    expect(cubit.state.isOffline, isTrue);
    await cubit.close();
  });

  test('reacts to connectivity changes and recovers on retry', () async {
    final service = _FakeConnectivity(NetworkStatus.online);
    final cubit = NetworkCubit(service);
    await _tick();
    expect(cubit.state.status, NetworkStatus.online);

    service.push(NetworkStatus.offline);
    await _tick();
    expect(cubit.state.isOffline, isTrue);

    service.push(NetworkStatus.online);
    await _tick();
    expect(cubit.state.isOnline, isTrue);

    service.current = NetworkStatus.offline;
    await cubit.check();
    expect(cubit.state.isOffline, isTrue);

    await cubit.close();
  });

  test('does not emit after being closed', () async {
    final service = _FakeConnectivity(NetworkStatus.online);
    final cubit = NetworkCubit(service);
    await _tick();
    await cubit.close();

    service.push(NetworkStatus.offline);
    await _tick();

    expect(cubit.isClosed, isTrue);
  });
}
