import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_history_list_item.dart';
import 'package:flutter/material.dart';

class QuizSessionHistoryListView extends StatelessWidget {
  const QuizSessionHistoryListView({
    required this.sessions,
    super.key,
  });
  final List<QuizSession> sessions;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        return QuizSessionHistoryListItem(session: sessions[index]);
      },
    );
  }
}
