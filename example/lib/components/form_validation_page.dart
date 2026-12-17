import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _Delivery { home, pickup }

enum _Service { water, electricity, gas }

/// The SDGA form fields in one [Form]: they validate, save and reset
/// together, and each shows its error in its own DGA style.
class FormValidationPage extends BaseComponentsPage {
  const FormValidationPage({super.key});

  @override
  State<FormValidationPage> createState() => _FormValidationPageState();
}

class _FormValidationPageState
    extends BaseComponentsPageState<FormValidationPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _saved = false;
  int _picked = 0;

  @override
  bool get wrapWithFill => false;

  @override
  bool get noProperties => true;

  /// Stands in for the app's file picker.
  SDGAFile<String> _pickFile() {
    final String name = 'document-${++_picked}.pdf';
    return SDGAFile<String>(file: name, filename: name);
  }

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SDGADropdownFormField<String>(
                label: SDGALabel(l10n.formCityLabel, required: true),
                hintText: l10n.formCityHint,
                items: [
                  SDGADropdownItem(value: 'RUH', label: l10n.cityRiyadh),
                  SDGADropdownItem(value: 'JED', label: l10n.cityJeddah),
                  SDGADropdownItem(value: 'DMM', label: l10n.cityDammam),
                ],
                validator: (value) =>
                    value == null ? l10n.formCityRequired : null,
              ),
              const SizedBox(height: SDGANumbers.spacing2XL),
              SDGAMultiselectDropdownFormField<String>(
                label: SDGALabel(l10n.formLanguagesLabel, required: true),
                hintText: l10n.formLanguagesHint,
                items: [
                  SDGADropdownItem(value: 'ar', label: l10n.formLanguageArabic),
                  SDGADropdownItem(
                    value: 'en',
                    label: l10n.formLanguageEnglish,
                  ),
                  SDGADropdownItem(value: 'fr', label: l10n.formLanguageFrench),
                ],
                validator: (values) => values == null || values.isEmpty
                    ? l10n.formLanguagesRequired
                    : null,
              ),
              const SizedBox(height: SDGANumbers.spacing2XL),
              SDGARadioGroupFormField<_Delivery>.options(
                label: SDGALabel(l10n.formDeliveryLabel, required: true),
                validator: (value) =>
                    value == null ? l10n.formDeliveryRequired : null,
                options: [
                  SDGARadioGroupOption(
                    value: _Delivery.home,
                    labelText: l10n.formDeliveryHome,
                  ),
                  SDGARadioGroupOption(
                    value: _Delivery.pickup,
                    labelText: l10n.formDeliveryPickup,
                  ),
                ],
              ),
              const SizedBox(height: SDGANumbers.spacing2XL),
              SDGACheckboxGroupFormField<_Service>(
                label: SDGALabel(l10n.formServicesLabel, required: true),
                options: [
                  SDGACheckboxGroupOption(
                    value: _Service.water,
                    labelText: l10n.formServicesWater,
                  ),
                  SDGACheckboxGroupOption(
                    value: _Service.electricity,
                    labelText: l10n.formServicesElectricity,
                    helperText: l10n.formServicesElectricityHelper,
                  ),
                  SDGACheckboxGroupOption(
                    value: _Service.gas,
                    labelText: l10n.formServicesGas,
                  ),
                ],
                validator: (values) => values == null || values.isEmpty
                    ? l10n.formServicesRequired
                    : null,
              ),
              const SizedBox(height: SDGANumbers.spacing2XL),
              SDGAFileInputFormField<String>.multiple(
                label: SDGALabel(l10n.formAttachmentsLabel, required: true),
                helperText: Text(l10n.formAttachmentsHelper),
                pickFiles: () => [_pickFile()],
                validator: (files) {
                  if (files == null || files.isEmpty) {
                    return l10n.formAttachmentsRequired;
                  }
                  if (files.length > 3) return l10n.formAttachmentsTooMany;
                  return null;
                },
              ),
              const SizedBox(height: SDGANumbers.spacing2XL),
              SDGACheckboxFormField(
                labelText: l10n.formTerms,
                validator: (value) =>
                    value == true ? null : l10n.formTermsRequired,
              ),
              const SizedBox(height: SDGANumbers.spacing2XL),
              // Wraps instead of overflowing with large text.
              Wrap(
                alignment: WrapAlignment.end,
                spacing: SDGANumbers.spacingMD,
                runSpacing: SDGANumbers.spacingMD,
                children: [
                  SDGAButton(
                    style: SDGAButtonStyle.secondary,
                    onPressed: () => setState(() {
                      _formKey.currentState!.reset();
                      _saved = false;
                    }),
                    child: Text(l10n.reset),
                  ),
                  SDGAButton(
                    onPressed: () {
                      final FormState form = _formKey.currentState!;
                      final bool valid = form.validate();
                      if (valid) form.save();
                      setState(() => _saved = valid);
                    },
                    child: Text(l10n.formSubmit),
                  ),
                ],
              ),
              if (_saved) ...[
                const SizedBox(height: SDGANumbers.spacingMD),
                buildHintText(l10n.formSaved),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
