import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/echo_level_toggle.dart';

enum ResultTab { howItWorks, parts, uses, safety }

class ResultViewState {
  const ResultViewState({
    this.level = ExplanationLevel.beginner,
    this.tab = ResultTab.howItWorks,
  });

  final ExplanationLevel level;
  final ResultTab tab;

  ResultViewState copyWith({
    ExplanationLevel? level,
    ResultTab? tab,
  }) {
    return ResultViewState(
      level: level ?? this.level,
      tab: tab ?? this.tab,
    );
  }
}

class ResultController extends Notifier<ResultViewState> {
  @override
  ResultViewState build() => const ResultViewState();

  void setLevel(ExplanationLevel level) {
    state = state.copyWith(level: level);
  }

  void setTab(ResultTab tab) {
    state = state.copyWith(tab: tab);
  }

  void reset() {
    state = const ResultViewState();
  }
}

final resultControllerProvider =
    NotifierProvider<ResultController, ResultViewState>(
  ResultController.new,
);
