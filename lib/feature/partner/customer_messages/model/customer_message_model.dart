class CustomerMessageModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String lastMessage;
  final DateTime timestamp;
  final int unreadCount;
  final String storeName;

  const CustomerMessageModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.lastMessage,
    required this.timestamp,
    this.unreadCount = 0,
    required this.storeName,
  });

  static List<CustomerMessageModel> sampleMessages() {
    final now = DateTime.now();
    return [
      CustomerMessageModel(
        id: 'msg_1',
        customerName: 'Rahim Ahmed',
        customerPhone: '+8801712345678',
        lastMessage: 'Is this water heater tap still available in stock?',
        timestamp: now.subtract(const Duration(minutes: 15)),
        unreadCount: 2,
        storeName: 'Banij Store',
      ),
      CustomerMessageModel(
        id: 'msg_2',
        customerName: 'Nusrat Jahan',
        customerPhone: '+8801811223344',
        lastMessage: 'When will my mini sewing machine order be delivered?',
        timestamp: now.subtract(const Duration(hours: 2)),
        unreadCount: 0,
        storeName: 'Banij Store',
      ),
      CustomerMessageModel(
        id: 'msg_3',
        customerName: 'Tanvir Hossain',
        customerPhone: '+8801922334455',
        lastMessage: 'Thank you! Received the package in good condition.',
        timestamp: now.subtract(const Duration(days: 1)),
        unreadCount: 0,
        storeName: 'Banij Store',
      ),
    ];
  }
}
