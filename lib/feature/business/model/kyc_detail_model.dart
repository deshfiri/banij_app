import 'kyc_model.dart';

/// `GET /kyc` read for display (Application & KYC details): the round's
/// status, the reviewer's feedback and every document supplied.
///
/// The API leaves the shape of supplied files open — the flat
/// `requirements[].uploaded`, or the grouped `batch` form whose evidence
/// files carry a `document` id — so both are read leniently.
class KycDetailModel {
  final String status;
  final String statusLabel;
  final String statusTone;

  /// False while the round is with a reviewer (or once approved): the
  /// details are read only.
  final bool isEditable;

  /// The reviewer's message to the applicant; empty when there is none.
  final String feedback;
  final List<KycDocumentFile> documents;

  const KycDetailModel({
    this.status = '',
    this.statusLabel = '',
    this.statusTone = '',
    this.isEditable = true,
    this.feedback = '',
    this.documents = const [],
  });

  factory KycDetailModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : json;
    final submission = KycSubmissionModel.fromJson(
      data['submission'] is Map ? Map<String, dynamic>.from(data['submission'] as Map) : const {},
    );

    final documents = <KycDocumentFile>[];
    final seen = <String>{};
    void add(KycDocumentFile? document) {
      if (document == null) return;
      final key = document.documentId.isNotEmpty ? document.documentId : '${document.label}|${document.fileName}';
      if (seen.add(key)) documents.add(document);
    }

    final requirements = data['requirements'];
    if (requirements is List) {
      for (final requirement in requirements.whereType<Map>()) {
        final name = _text(requirement['name']);
        final label = name.isNotEmpty ? name : _text(requirement['key']);
        final uploaded = requirement['uploaded'];
        if (uploaded is List) {
          for (final file in uploaded) {
            add(KycDocumentFile.tryParse(file, label));
          }
        } else {
          add(KycDocumentFile.tryParse(uploaded, label));
        }
      }
    }
    _collectBatch(data['batch'], '', add);

    return KycDetailModel(
      status: submission.status ?? '',
      statusLabel: submission.statusLabel ?? '',
      statusTone: submission.statusTone ?? '',
      isEditable: submission.isEditable ?? !submission.isHandedIn,
      feedback: _feedback(data['feedback']),
      documents: documents,
    );
  }

  /// Walks the grouped form; each file found takes the label of the
  /// nearest group / option / slot above it.
  static void _collectBatch(Object? node, String label, void Function(KycDocumentFile?) add) {
    if (node is List) {
      for (final child in node) {
        _collectBatch(child, label, add);
      }
      return;
    }
    if (node is! Map) return;
    if (KycDocumentFile.looksLikeFile(node)) {
      add(KycDocumentFile.tryParse(node, label));
      return;
    }
    final own = _firstText(node, const ['label', 'name', 'title']);
    final next = own.isNotEmpty ? own : label;
    for (final value in node.values) {
      if (value is Map || value is List) _collectBatch(value, next, add);
    }
  }

  /// Text, a `{message}` object or a list of either.
  static String _feedback(Object? raw) {
    if (raw == null) return '';
    if (raw is String) return raw.trim();
    if (raw is Map) return _firstText(raw, const ['feedback', 'message', 'text', 'body']);
    if (raw is List) return raw.map(_feedback).where((text) => text.isNotEmpty).join('\n\n');
    return raw.toString().trim();
  }
}

/// One supplied document: what it is ([label], e.g. "National ID (front)")
/// and the file behind it.
class KycDocumentFile {
  final String label;
  final String fileName;

  /// Size in bytes when the API gives a number.
  final int? sizeBytes;

  /// Size as the API worded it ("115 KB"), when it gives text.
  final String sizeText;

  /// Public id that opens the file through `GET /kyc/documents/{document}`.
  final String documentId;

  const KycDocumentFile({
    required this.label,
    this.fileName = '',
    this.sizeBytes,
    this.sizeText = '',
    this.documentId = '',
  });

  static const _fileNameKeys = ['original_name', 'file_name', 'filename', 'original_filename', 'client_name'];

  /// A file entry: it has a `document` id, or a file name with a size or
  /// type.
  static bool looksLikeFile(Map map) {
    final document = map['document'];
    if (document is String || document is num) return true;
    return _fileName(map).isNotEmpty &&
        const ['size_bytes', 'size', 'size_kb', 'mime_type', 'mime'].any(map.containsKey);
  }

  /// From a file object, a bare file name or `true` (supplied, no details);
  /// null when nothing was supplied.
  static KycDocumentFile? tryParse(Object? raw, String label) {
    if (raw == null || raw == false) return null;
    if (raw == true) return KycDocumentFile(label: label);
    if (raw is String) return raw.trim().isEmpty ? null : KycDocumentFile(label: label, fileName: raw.trim());
    if (raw is! Map) return null;

    final fileName = _fileName(raw);
    final ownLabel = _firstText(raw, const ['label', 'title', 'slot_label', 'requirement']);
    // `name` is the file name only when nothing else is (and it looks like one).
    final name = _text(raw['name']);
    final resolvedLabel = ownLabel.isNotEmpty
        ? ownLabel
        : (label.isNotEmpty ? label : (fileName.isEmpty && !name.contains('.') ? name : ''));

    int? bytes = _int(raw['size_bytes']);
    var sizeText = _firstText(raw, const ['human_size', 'size_human', 'formatted_size', 'size_label']);
    final size = raw['size'];
    if (bytes == null && size != null) {
      final parsed = _int(size);
      if (parsed != null) {
        bytes = parsed;
      } else if (sizeText.isEmpty) {
        sizeText = _text(size);
      }
    }
    final kb = _int(raw['size_kb']);
    if (bytes == null && kb != null) bytes = kb * 1024;

    final document = raw['document'];
    return KycDocumentFile(
      label: resolvedLabel,
      fileName: fileName.isNotEmpty ? fileName : (name.contains('.') ? name : ''),
      sizeBytes: bytes,
      sizeText: sizeText,
      documentId: document is String || document is num ? document.toString() : _text(raw['id']),
    );
  }

  /// "115 KB", "1.2 MB", "820 B"; empty when unknown.
  String get sizeLabel {
    if (sizeText.isNotEmpty) return sizeText;
    final bytes = sizeBytes;
    if (bytes == null) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// "E-Life Logo.png · 115 KB" (either part when the other is unknown).
  String get details => [fileName, sizeLabel].where((part) => part.isNotEmpty).join(' · ');

  static String _fileName(Map map) => _firstText(map, _fileNameKeys);
}

String _text(Object? value) => value == null ? '' : value.toString().trim();

String _firstText(Map map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value is String || value is num) {
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
  }
  return '';
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}
