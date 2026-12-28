import 'package:flutter/widgets.dart';

import 'package:bbnij/feature/partner/dashboard/data/website_rx.dart';
import 'package:bbnij/feature/partner/website/data/partner_website_api.dart';
import 'package:bbnij/feature/partner/customer_messages/model/customer_message_model.dart';

class CustomerMessagesController extends ChangeNotifier {
  CustomerMessagesController({List<CustomerMessageModel>? messages})
      : _messages = messages ?? [] {
    refresh();
  }

  List<CustomerMessageModel> _messages;
  final TextEditingController searchController = TextEditingController();
  String _search = '';
  bool _isLoading = true;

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
    try {
      final websiteId = WebsiteRx.savedWebsiteId;
      if (websiteId.isNotEmpty) {
        final res = await PartnerWebsiteApi.instance.getMessages(websiteId);
        _messages = res.data.map((item) => item.toMessageModel()).toList();
      }
    } catch (_) {
      // Fallback or keep empty
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
