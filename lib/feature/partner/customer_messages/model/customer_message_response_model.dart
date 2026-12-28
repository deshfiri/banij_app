import 'customer_message_model.dart';

class CustomerMessagesResponseModel {
  final List<CustomerMessageItem> data;
  final CustomerMessageMeta? meta;

  const CustomerMessagesResponseModel({required this.data, this.meta});

  factory CustomerMessagesResponseModel.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return const CustomerMessagesResponseModel(data: []);
    final rawList = json['data'] as List? ?? [];
    return CustomerMessagesResponseModel(
      data: rawList.map((e) => CustomerMessageItem.fromJson(e)).toList(),
      meta: json['meta'] != null ? CustomerMessageMeta.fromJson(json['meta']) : null,
    );
  }
}

class CustomerMessageItem {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String subject;
  final String message;
  final bool read;
  final bool emailed;
  final String receivedAt;

  const CustomerMessageItem({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.subject,
    required this.message,
    required this.read,
    required this.emailed,
    required this.receivedAt,
  });

  factory CustomerMessageItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const CustomerMessageItem(
        id: '',
        name: '',
        email: '',
        phone: '',
        subject: '',
        message: '',
        read: false,
        emailed: false,
        receivedAt: '',
      );
    }
    return CustomerMessageItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      read: json['read'] is bool ? json['read'] : (json['read'] == 1 || json['read'] == 'true'),
      emailed: json['emailed'] is bool ? json['emailed'] : (json['emailed'] == 1 || json['emailed'] == 'true'),
      receivedAt: json['received_at']?.toString() ?? '',
    );
  }

  CustomerMessageModel toMessageModel() {
    final parsedTime = DateTime.tryParse(receivedAt) ?? DateTime.now();
    final messageSummary = subject.isNotEmpty ? '$subject: $message' : message;
    return CustomerMessageModel(
      id: id,
      customerName: name.isNotEmpty ? name : 'Customer',
      customerPhone: phone.isNotEmpty ? phone : email,
      lastMessage: messageSummary,
      timestamp: parsedTime,
      unreadCount: read ? 0 : 1,
      storeName: 'Banij Store',
    );
  }
}

class CustomerMessageMeta {
  final int currentPage;
  final int lastPage;
  final int total;
  final int unread;

  const CustomerMessageMeta({
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.unread,
  });

  factory CustomerMessageMeta.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return const CustomerMessageMeta(currentPage: 1, lastPage: 1, total: 0, unread: 0);
    }
    return CustomerMessageMeta(
      currentPage: num.tryParse(json['current_page']?.toString() ?? '1')?.toInt() ?? 1,
      lastPage: num.tryParse(json['last_page']?.toString() ?? '1')?.toInt() ?? 1,
      total: num.tryParse(json['total']?.toString() ?? '0')?.toInt() ?? 0,
      unread: num.tryParse(json['unread']?.toString() ?? '0')?.toInt() ?? 0,
    );
  }
}
