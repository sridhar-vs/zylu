import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/network_cubit.dart';
import '../view/no_network_view.dart';

/// Covers the app with an offline page whenever the device reports no
/// connectivity, preserving the underlying navigation stack.
class NetworkGate extends StatelessWidget {
  const NetworkGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<NetworkCubit>().state.isOffline;

    return Stack(
      children: [
        child,
        if (offline)
          Positioned.fill(
            child: NoNetworkView(
              onRetry: () => context.read<NetworkCubit>().check(),
            ),
          ),
      ],
    );
  }
}
