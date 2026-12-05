import 'package:flutter_riverpod/flutter_riverpod.dart';

final markAllCorrectEnabledProvider =
    NotifierProvider<MarkAllCorrectEnabledNotifier, bool>(
      MarkAllCorrectEnabledNotifier.new,
    );

class MarkAllCorrectEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool enabled) => state = enabled;
}
