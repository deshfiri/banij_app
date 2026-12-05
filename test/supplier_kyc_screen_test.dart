import 'package:bbnij/common_widget/gradient_button.dart';
import 'package:bbnij/feature/business/model/kyc_detail_model.dart';
import 'package:bbnij/feature/business/presentation/controllers/supplier_kyc_controller.dart';
import 'package:bbnij/feature/business/presentation/supplier_kyc_screen.dart';
import 'package:bbnij/feature/business/presentation/widgets/supplier_kyc/supplier_kyc_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// A round on the grouped (batch) form, approved and locked, as the web
/// portal shows it.
final approvedBatchJson = <String, dynamic>{
  'data': {
    'submission': {
      'id': 'r1',
      'status': 'approved',
      'status_label': 'Approved',
      'status_tone': 'success',
      'is_editable': false,
      'deadline_at': null,
    },
    'batch': {
      'groups': [
        {
          'label': 'Identity',
          'options': [
            {
              'label': 'National ID',
              'slots': [
                {
                  'label': 'National ID (front)',
                  'file': {'document': 'd1', 'original_name': 'E-Life Zone Horizontal Logo.png', 'size_bytes': 117760},
                },
                {
                  'label': 'National ID (back)',
                  'file': {'document': 'd2', 'original_name': 'E-Life Zone Horizontal Logo.png', 'size_bytes': 117760},
                },
              ],
            },
          ],
        },
        {
          'label': 'Other',
          'slots': [
            {'document': 'd3', 'original_name': 'E-Life Zone Horizontal Logo.png', 'size_bytes': 117760},
          ],
        },
      ],
    },
    'requirements': [],
    'feedback': 'dfgdsgdf',
  },
};

class _FakeKycController extends SupplierKycController {
  final Map<String, dynamic>? json;

  _FakeKycController(this.json);

  @override
  Future<KycDetailModel> fetchDetail() async {
    final json = this.json;
    if (json == null) throw Exception('Server unavailable');
    return KycDetailModel.fromJson(json);
  }
}

Future<void> pumpScreen(WidgetTester tester, SupplierKycController controller, {bool dark = false}) async {
  tester.view.physicalSize = const Size(320, 900) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => GetMaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        home: SupplierKycScreen(controller: controller),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('KycDetailModel.fromJson', () {
    test('reads status, feedback and every file in the grouped form', () {
      final detail = KycDetailModel.fromJson(approvedBatchJson);
      expect(detail.statusLabel, 'Approved');
      expect(detail.statusTone, 'success');
      expect(detail.isEditable, isFalse);
      expect(detail.feedback, 'dfgdsgdf');
      expect(detail.documents.map((d) => d.label), ['National ID (front)', 'National ID (back)', 'Other']);
      expect(detail.documents.first.details, 'E-Life Zone Horizontal Logo.png · 115 KB');
      expect(detail.documents.first.documentId, 'd1');
    });

    test('reads the flat requirements list', () {
      final detail = KycDetailModel.fromJson({
        'data': {
          'submission': {'status': 'draft', 'status_label': 'Draft', 'is_editable': 'true'},
          'requirements': [
            {'key': 'trade_licence', 'name': 'Trade licence', 'uploaded': {'file_name': 'licence.pdf', 'size': 2621440}},
            {'key': 'national_id', 'name': 'National ID', 'uploaded': null},
            {'key': 'proof_of_address', 'name': 'Proof of address', 'uploaded': {'name': 'bill.jpg', 'size': '820 KB'}},
          ],
          'feedback': null,
        },
      });
      expect(detail.isEditable, isTrue);
      expect(detail.feedback, isEmpty);
      expect(detail.documents.map((d) => d.label), ['Trade licence', 'Proof of address']);
      expect(detail.documents[0].details, 'licence.pdf · 2.5 MB');
      expect(detail.documents[1].details, 'bill.jpg · 820 KB');
    });

    test('feedback as an object or a list; editability from the status when not given', () {
      expect(
        KycDetailModel.fromJson({
          'data': {'submission': {'status': 'under_review'}, 'feedback': {'message': 'Blurry photo'}},
        }).feedback,
        'Blurry photo',
      );
      final listed = KycDetailModel.fromJson({
        'data': {
          'submission': {'status': 'under_review'},
          'feedback': [
            {'feedback': 'First'},
            'Second',
          ],
        },
      });
      expect(listed.feedback, 'First\n\nSecond');
      expect(listed.isEditable, isFalse); // with a reviewer
      expect(KycDetailModel.fromJson({'data': {'submission': {'status': 'draft'}}}).isEditable, isTrue);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('approved round: feedback, documents and the read-only note (${dark ? 'dark' : 'light'})', (tester) async {
      final controller = _FakeKycController(approvedBatchJson);
      addTearDown(controller.dispose);
      await controller.refresh();
      await pumpScreen(tester, controller, dark: dark);

      expect(tester.takeException(), isNull);
      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('kyc_reviewer_feedback'.tr), findsOneWidget);
      expect(find.text('dfgdsgdf'), findsOneWidget);
      expect(find.text('National ID (front)'), findsOneWidget);
      expect(find.text('National ID (back)'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
      expect(find.text('E-Life Zone Horizontal Logo.png · 115 KB'), findsNWidgets(3));
      expect(find.byType(SupplierKycReadOnlyNote), findsOneWidget);
      expect(find.byType(GradientButton), findsNothing);
    });
  }

  testWidgets('editable round without feedback offers to open the application', (tester) async {
    final controller = _FakeKycController({
      'data': {
        'submission': {'status': 'correction_required', 'status_label': 'Correction required', 'is_editable': true},
        'requirements': [],
        'feedback': '',
      },
    });
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    expect(tester.takeException(), isNull);
    expect(find.text('kyc_reviewer_feedback'.tr), findsNothing);
    expect(find.text('kyc_no_documents'.tr), findsOneWidget);
    expect(find.byType(GradientButton), findsOneWidget);
    expect(find.byType(SupplierKycReadOnlyNote), findsNothing);
  });

  testWidgets('a failed load shows the error and retries', (tester) async {
    final controller = _FakeKycController(null);
    addTearDown(controller.dispose);
    await controller.refresh();
    await pumpScreen(tester, controller);

    expect(tester.takeException(), isNull);
    expect(find.text('kyc_details_load_error'.tr), findsOneWidget);
    expect(find.text('Server unavailable'), findsOneWidget);
    await tester.tap(find.text('retry'.tr));
    await tester.pump();
    expect(controller.error, 'Server unavailable');
  });
}
