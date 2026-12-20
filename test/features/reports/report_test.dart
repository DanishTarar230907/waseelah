import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waseelah/core/errors/failures.dart';
import 'package:waseelah/core/result/result.dart';
import 'package:waseelah/features/reports/domain/entities/report.dart';
import 'package:waseelah/features/reports/domain/repositories/report_repository.dart';
import 'package:waseelah/features/reports/domain/usecases/submit_report.dart';

class MockReportRepository extends Mock implements ReportRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const NewReport(target: ReportTarget.request, targetId: 'x', reason: 'reason here')));

  test('validation rules', () {
    expect(const NewReport(target: ReportTarget.request, targetId: 't', reason: 'Fake request').validate(), isNull);
    expect(const NewReport(target: ReportTarget.request, targetId: 't', reason: 'bad').validate(), isA<ValidationFailure>());
    expect(NewReport(target: ReportTarget.request, targetId: 't', reason: 'x' * 501).validate(), isA<ValidationFailure>());
    expect(const NewReport(target: ReportTarget.request, targetId: '', reason: 'Fake request').validate(), isA<ValidationFailure>());
  });

  test('invalid reports never reach the repository; valid ones do', () async {
    final repo = MockReportRepository();
    when(() => repo.submit(any())).thenAnswer((_) async => const Success(null));
    expect((await SubmitReport(repo)(const NewReport(target: ReportTarget.listing, targetId: 't', reason: ''))).failureOrNull, isA<ValidationFailure>());
    verifyNever(() => repo.submit(any()));
    expect((await SubmitReport(repo)(const NewReport(target: ReportTarget.listing, targetId: 't', reason: 'Food looked spoiled'))).isSuccess, isTrue);
    verify(() => repo.submit(any())).called(1);
  });
}
