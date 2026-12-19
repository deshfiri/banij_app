import 'package:flutter/widgets.dart';

import '../../../../../networks/api_access.dart';

/// State of the New listing batch screen: the title field and the request
/// that creates the batch.
class NewSupplierListingBatchController extends ChangeNotifier {
  /// The batch title field; disposed with the controller.
  final TextEditingController titleController = TextEditingController();

  /// Creates a batch with the trimmed title (none when it is blank). Throws
  /// when it is refused.
  Future<void> create() => sendCreate(titleController.text.trim());

  /// `POST /supplier/listing-lots` through the Rx.
  @protected
  Future<void> sendCreate(String title) =>
      supplierListingBatchRxObj.createBatch(title);

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }
}
