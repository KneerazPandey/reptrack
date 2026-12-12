import 'package:flutter_riverpod/legacy.dart';

enum HistoryViewType { list, calendar }

final historyViewProvider = StateProvider<HistoryViewType>((ref) {
  return HistoryViewType.list;
});
