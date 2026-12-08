import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:online_exam_system/features/auth/model/auth_user.dart';
import 'package:online_exam_system/features/auth/state/auth_provider.dart';
import 'package:online_exam_system/features/exam/model/exam_models.dart';
import 'package:online_exam_system/features/exam/presentation/admin_question_management_screen.dart';
import 'package:online_exam_system/features/exam/state/admin_question_state.dart';
import 'package:online_exam_system/features/exam/state/exam_state.dart';

class _TestAuthNotifier extends AuthNotifier {
  @override
  AuthState build() {
    return const AuthState(
      status: AuthStatus.authenticated,
      user: AuthUser(
        id: 'admin-1',
        username: 'admin',
        displayName: 'Admin',
        fullName: null,
        classId: null,
        className: null,
        rollNumber: null,
        role: UserRole.admin,
      ),
    );
  }
}

const _subject = ApiSubject(
  id: 'subject-1',
  name: 'Bahasa Indonesia',
  description: '',
  durationMinutes: 60,
  attemptLimit: 1,
  allowReview: false,
  publishAt: null,
  closeAt: null,
);

const _question = AdminQuestion(
  id: 'question-1',
  subjectId: 'subject-1',
  type: QuestionType.single,
  text: 'Pilih jawaban yang benar.',
  options: <Map<String, String>>[
    <String, String>{'value': 'A', 'label': 'Jawaban A'},
    <String, String>{'value': 'B', 'label': 'Jawaban B'},
  ],
  correctAnswer: 'A',
  imageData: null,
  weight: 100,
  orderIndex: 0,
);

void main() {
  Future<GoRouter> pumpQuestionManagement(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/admin/questions',
      routes: <GoRoute>[
        GoRoute(
          path: '/admin/questions',
          builder: (_, __) => const AdminQuestionManagementScreen(
            initialSubjectId: 'subject-1',
          ),
        ),
        GoRoute(
          path: '/admin/questions/:subjectId/:questionId/edit',
          builder: (_, __) => const Scaffold(
            body: Center(child: Text('Editor soal terbuka')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_TestAuthNotifier.new),
          subjectListProvider.overrideWith(
            (_) async => const <ApiSubject>[_subject],
          ),
          questionListBySubjectProvider.overrideWith(
            (_, __) async => const <AdminQuestion>[_question],
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('tombol Edit membuka editor soal pada layar ponsel',
      (tester) async {
    await pumpQuestionManagement(tester);

    final editButton = find.widgetWithText(TextButton, 'Edit');
    expect(editButton, findsOneWidget);
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.text('Editor soal terbuka'), findsOneWidget);
  });

  testWidgets('form cepat menampilkan kolom pertanyaan esai', (tester) async {
    await pumpQuestionManagement(tester);

    await tester.tap(find.text('Buat Soal Cepat'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<QuestionType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esai').last);
    await tester.pumpAndSettle();

    expect(find.text('Pertanyaan esai'), findsOneWidget);
    expect(find.text('Tulis pertanyaan atau instruksi esai'), findsOneWidget);
  });
}
