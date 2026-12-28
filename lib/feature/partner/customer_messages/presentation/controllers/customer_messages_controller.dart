import 'package:flutter/widgets.dart';
import '../model/customer_message_model.dart';

class CustomerMessagesController extends ChangeNotifier {
  CustomerMessagesController({List<CustomerMessageModel>? messages})
      : _messages = messages ?? CustomerMessageModel.sampleMessages();

  List<CustomerMessageModel> _messages;
  final TextEditingController searchController = TextEditingController();
  String _search = '';
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<CustomerMessageModel> get messages {
    if (_search.isEmpty) return _messages;
    final query = _search.toLowerCase();
    return _messages.where((m) =>
      m.customerName.toLowerCase().contains(query) ||
      m.customerPhone.contains(query) ||
      m.lastMessage.toLowerCase().contains(query)
    ).toList();
  }

  bool get isFiltered => _search.isNotEmpty;

  void setSearch(String value) {
    _search = value.trim();
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    _search = '';
    notifyListeners();
  }

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
