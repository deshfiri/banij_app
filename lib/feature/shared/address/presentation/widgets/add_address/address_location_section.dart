import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/address_form_controller.dart';
import 'address_form_section.dart';
import 'address_labeled_field.dart';
import 'location_dropdown.dart';

/// "Location": division › district › upazila › union, each enabled once
/// the level above is chosen.
class AddressLocationSection extends StatelessWidget {
  const AddressLocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AddressFormController>();

    return AddressFormSection(
      title: 'Location',
      subtitle: 'Choose each level in order.',
      icon: Icons.map_outlined,
      children: [
        AddressLabeledField(
          label: 'Division *',
          field: LocationDropdown(
            hint: 'Search & select Division',
            icon: Icons.public_rounded,
            items: controller.divisions,
            selectedValue: controller.selectedDivision,
            onChanged: controller.onDivisionChanged,
            searchController: controller.divisionSearchController,
          ),
        ),
        AddressLabeledField(
          label: 'District *',
          field: LocationDropdown(
            hint: controller.selectedDivision == null ? 'Select Division first' : 'Search & select District',
            icon: Icons.location_city_rounded,
            items: controller.districts,
            selectedValue: controller.selectedDistrict,
            onChanged: controller.selectedDivision == null ? null : controller.onDistrictChanged,
            searchController: controller.districtSearchController,
          ),
        ),
        AddressLabeledField(
          label: 'Upazila / Thana *',
          field: LocationDropdown(
            hint: controller.selectedDistrict == null ? 'Select District first' : 'Search & select Upazila',
            icon: Icons.apartment_rounded,
            items: controller.upazilas,
            selectedValue: controller.selectedUpazila,
            onChanged: controller.selectedDistrict == null ? null : controller.onUpazilaChanged,
            searchController: controller.upazilaSearchController,
          ),
        ),
        AddressLabeledField(
          label: 'Union (Optional)',
          isLast: true,
          field: LocationDropdown(
            hint: controller.selectedUpazila == null ? 'Select Upazila first' : 'Search & select Union (Optional)',
            icon: Icons.holiday_village_outlined,
            items: controller.unions,
            selectedValue: controller.selectedUnion,
            onChanged: controller.selectedUpazila == null ? null : controller.onUnionChanged,
            searchController: controller.unionSearchController,
          ),
        ),
      ],
    );
  }
}
