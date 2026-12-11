import 'package:equatable/equatable.dart';

import '../../../../core/network/connectivity_service.dart';

class NetworkState extends Equatable {
  const NetworkState({this.status = NetworkStatus.unknown});

  final NetworkStatus status;

  bool get isOffline => status == NetworkStatus.offline;
  bool get isOnline => status == NetworkStatus.online;

  NetworkState copyWith({NetworkStatus? status}) =>
      NetworkState(status: status ?? this.status);

  @override
  List<Object?> get props => [status];
}
