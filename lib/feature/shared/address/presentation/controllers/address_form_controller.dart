import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../../helpers/toast.dart';
import '../../../../../networks/api_access.dart';
import '../../model/address_model.dart';
import '../../model/location_division_model.dart';

/// State of the Add / Edit address screen: the form fields, the chosen
/// address type and the division › district › upazila › union pickers,
/// plus saving. Prefilled from [address] when editing.
class AddressFormController extends ChangeNotifier {
  static const String _localLocationsAsset = 'assets/json/bd_locations.json';
  static const List<String> _localLocationPaths = [
    _localLocationsAsset,
    'json/bd_locations.json',
    'bd_locations.json',
  ];
  static const List<Map<String, dynamic>> _defaultDivisions = [
    {"id": 1, "name_en": "Barisal", "name_bn": "বরিশাল", "districts": []},
    {"id": 2, "name_en": "Chattagram", "name_bn": "চট্টগ্রাম", "districts": []},
    {"id": 3, "name_en": "Dhaka", "name_bn": "ঢাকা", "districts": []},
    {"id": 4, "name_en": "Khulna", "name_bn": "খুলনা", "districts": []},
    {"id": 5, "name_en": "Mymensingh", "name_bn": "ময়মনসিংহ", "districts": []},
    {"id": 6, "name_en": "Rajshahi", "name_bn": "রাজশাহী", "districts": []},
    {"id": 7, "name_en": "Rangpur", "name_bn": "রংপুর", "districts": []},
    {"id": 8, "name_en": "Sylhet", "name_bn": "সিলেট", "districts": []},
  ];

  /// The address being edited; null when adding one.
  final AddressItemModel? address;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController(text: '+880');
  final TextEditingController detailedAddressController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  final TextEditingController postcodeController = TextEditingController();

  final TextEditingController divisionSearchController = TextEditingController();
  final TextEditingController districtSearchController = TextEditingController();
  final TextEditingController upazilaSearchController = TextEditingController();
  final TextEditingController unionSearchController = TextEditingController();

  /// The partner's address types; the supplier form passes its own.
  static const List<String> partnerAddressTypes = ['business', 'operational', 'shipping'];

  /// The types the form offers; the first is picked for a new address.
  final List<String> addressTypes;

  String selectedType;

  /// Saving the address.
  bool isLoading = false;
  bool isLoadingLocations = true;

  List<dynamic> divisions = [];
  dynamic selectedDivision;
  List<dynamic> districts = [];
  dynamic selectedDistrict;
  List<dynamic> upazilas = [];
  dynamic selectedUpazila;
  List<dynamic> unions = [];
  dynamic selectedUnion;

  bool _disposed = false;

  AddressFormController({this.address, this.addressTypes = partnerAddressTypes})
      : selectedType = addressTypes.first {
    final addr = address;
    if (addr != null) {
      nameController.text = addr.contactName ?? addr.recipientName;
      mobileController.text = addr.contactMobile ?? addr.phone;
      detailedAddressController.text = addr.detailedAddress ?? '';
      landmarkController.text = addr.landmark ?? '';
      postcodeController.text = addr.postcode ?? '';
      if (addr.type != null && addr.type!.isNotEmpty) {
        selectedType = addr.type!.toLowerCase();
      }
    }
  }

  bool get isEdit => address != null;

  void selectType(String type) {
    selectedType = type;
    _notify();
  }

  void _setDivisions(List<dynamic> divisions) {
    if (_disposed) return;
    this.divisions = divisions;
    isLoadingLocations = false;
    _notify();
  }

  /// Divisions from the API, else the bundled JSON, else the built-in list.
  Future<void> loadLocations() async {
    // 1. Try fetching divisions from API (GET /locations/divisions)
    try {
      final res = await fetchDivisions();
      if (res.data != null && res.data!.isNotEmpty) {
        final divsFromApi = res.data!.map((item) => item.toJson()).toList();
        await _tryMergeLocalDistricts(divsFromApi);
        _setDivisions(divsFromApi);
        debugPrint('Successfully loaded ${divsFromApi.length} divisions from API');
        return;
      }
    } catch (e) {
      debugPrint('Failed to load divisions from API: $e');
    }

    // 2. Fallback to local JSON assets if API is unavailable
    for (final path in _localLocationPaths) {
      try {
        final divs = _extractDivisions(json.decode(await loadAsset(path)));
        if (divs != null && divs.isNotEmpty) {
          _setDivisions(divs);
          debugPrint('Successfully loaded ${divs.length} divisions from $path');
          return;
        }
      } catch (e) {
        debugPrint('Failed to load locations from $path: $e');
      }
    }

    // 3. Fallback default divisions
    debugPrint('Warning: Falling back to default divisions');
    _setDivisions(_defaultDivisions.map((d) => Map<String, dynamic>.of(d)).toList());
  }

  /// Divisions list from a decoded locations JSON (`{divisions: [...]}`,
  /// `{data: [...]}` or a bare list).
  static List<dynamic>? _extractDivisions(dynamic data) {
    if (data is Map) {
      if (data.containsKey('divisions') && data['divisions'] is List) return data['divisions'] as List;
      if (data.containsKey('data') && data['data'] is List) return data['data'] as List;
      return null;
    }
    return data is List ? data : null;
  }

  Future<void> _tryMergeLocalDistricts(List<dynamic> apiDivs) async {
    try {
      final jsonString = await loadAsset(_localLocationsAsset);
      final data = json.decode(jsonString);
      if (data is Map && data.containsKey('divisions') && data['divisions'] is List) {
        final localDivs = data['divisions'] as List;
        for (var apiDiv in apiDivs) {
          final match = localDivs.firstWhere(
            (local) =>
                local['id'] == apiDiv['id'] ||
                (local['name_en'] != null &&
                    apiDiv['name_en'] != null &&
                    local['name_en'].toString().toLowerCase() == apiDiv['name_en'].toString().toLowerCase()),
            orElse: () => null,
          );
          if (match != null && match['districts'] is List) {
            apiDiv['districts'] = match['districts'];
          } else {
            apiDiv['districts'] = [];
          }
        }
      }
    } catch (e) {
      debugPrint('Error merging local districts: $e');
    }
  }

  /// Children of a location node: from the API (`/locations/{apiLevel}/{id}/children`)
  /// or, if that fails or is empty, the node's own [localKey] list.
  /// Returns null when neither source has any.
  Future<List<dynamic>?> _fetchChildren(dynamic parent, String apiLevel, String localKey, String label) async {
    final sourceId = parent['source_id']?.toString() ?? parent['id']?.toString();
    if (sourceId != null && sourceId.isNotEmpty) {
      try {
        final res = await fetchChildren(apiLevel, sourceId);
        if (res.data != null && res.data!.isNotEmpty) {
          return res.data!.map((item) => item.toJson()).toList();
        }
      } catch (e) {
        debugPrint('Failed to fetch $label from API: $e');
      }
    }
    if (parent[localKey] is List && (parent[localKey] as List).isNotEmpty) {
      return parent[localKey];
    }
    return null;
  }

  Future<void> onDivisionChanged(dynamic division) async {
    selectedDivision = division;
    districts = [];
    selectedDistrict = null;
    upazilas = [];
    selectedUpazila = null;
    unions = [];
    selectedUnion = null;
    _notify();
    if (division == null) return;

    final loaded = await _fetchChildren(division, 'divisions', 'districts', 'districts');
    if (loaded != null && !_disposed) {
      districts = loaded;
      _notify();
    }
  }

  Future<void> onDistrictChanged(dynamic district) async {
    selectedDistrict = district;
    upazilas = [];
    selectedUpazila = null;
    unions = [];
    selectedUnion = null;
    _notify();
    if (district == null) return;

    final loaded = await _fetchChildren(district, 'districts', 'upazilas', 'upazilas');
    if (loaded != null && !_disposed) {
      upazilas = loaded;
      _notify();
    }
  }

  Future<void> onUpazilaChanged(dynamic upazila) async {
    selectedUpazila = upazila;
    unions = [];
    selectedUnion = null;
    _notify();
    if (upazila == null) return;

    final loaded = await _fetchChildren(upazila, 'upazilas', 'unions', 'unions');
    if (loaded != null && !_disposed) {
      unions = loaded;
      _notify();
    }
  }

  void onUnionChanged(dynamic union) {
    selectedUnion = union;
    _notify();
  }

  /// First validation error, or null when the form can be submitted.
  String? _validationError(String contactName, String contactMobile, String detailedAddress) {
    if (contactName.isEmpty) return 'Please enter contact name';
    if (contactMobile.isEmpty || contactMobile.length < 8) return 'Please enter a valid mobile number';
    if (selectedDivision == null) return 'Please select a division';
    if (selectedDistrict == null) return 'Please select a district';
    if (selectedUpazila == null) return 'Please select a upazila';
    if (detailedAddress.isEmpty) return 'Please enter detailed address';
    return null;
  }

  /// Validates and saves (update when editing, create otherwise), with a
  /// toast either way. True when saved: the screen then closes.
  Future<bool> submit() async {
    final contactName = nameController.text.trim();
    final contactMobile = mobileController.text.trim();
    final detailedAddress = detailedAddressController.text.trim();

    final error = _validationError(contactName, contactMobile, detailedAddress);
    if (error != null) {
      ToastUtil.showErrorMessage(error);
      return false;
    }

    isLoading = true;
    _notify();

    try {
      final body = {
        'type': selectedType,
        'contact_name': contactName,
        'contact_mobile': contactMobile,
        'division_id': selectedDivision['id'],
        'district_id': selectedDistrict['id'],
        'upazila_id': selectedUpazila['id'],
        if (selectedUnion != null) 'union_id': selectedUnion['id'],
        'detailed_address': detailedAddress,
        'landmark': landmarkController.text.trim(),
        'postcode': postcodeController.text.trim(),
        'is_default': address?.isDefault ?? false,
      };

      final bool isEditMode = address != null && address?.id != null;
      if (isEditMode) {
        await updateAddress(address!.id!.toString(), body);
        ToastUtil.showSuccessMessage('Address updated successfully!');
      } else {
        await createAddress(body);
        ToastUtil.showSuccessMessage('Address added successfully!');
      }

      reloadAddresses();
      return true;
    } catch (e) {
      String err = e.toString().replaceAll('Exception: ', '');
      ToastUtil.showErrorMessage(err.isNotEmpty ? err : 'Failed to add address');
      return false;
    } finally {
      if (!_disposed) {
        isLoading = false;
        _notify();
      }
    }
  }

  /// Divisions through the Rx (`GET /locations/divisions`).
  @protected
  Future<LocationDivisionModel> fetchDivisions() => locationDivisionRxObj.fetchDivisions();

  /// A location node's children through the Rx.
  @protected
  Future<LocationDivisionModel> fetchChildren(String level, String id) => locationChildRxObj.fetchChildren(level, id);

  /// A bundled locations JSON file.
  @protected
  Future<String> loadAsset(String path) => rootBundle.loadString(path);

  /// `POST /addresses` through the Rx.
  @protected
  Future<dynamic> createAddress(Map<String, dynamic> body) => addressRxObj.createAddress(body);

  /// `PUT /addresses/{id}` through the Rx.
  @protected
  Future<dynamic> updateAddress(String id, Map<String, dynamic> body) => addressRxObj.updateAddress(id, body);

  /// Refreshes the shared address list (not awaited, as before).
  @protected
  void reloadAddresses() => addressRxObj.fetchAddresses();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    nameController.dispose();
    mobileController.dispose();
    detailedAddressController.dispose();
    landmarkController.dispose();
    postcodeController.dispose();
    divisionSearchController.dispose();
    districtSearchController.dispose();
    upazilaSearchController.dispose();
    unionSearchController.dispose();
    super.dispose();
  }
}
