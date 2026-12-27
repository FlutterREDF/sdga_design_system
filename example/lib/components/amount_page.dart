import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _AmountSize { small, medium, large }

class AmountPage extends BaseComponentsPage {
  const AmountPage({super.key});

  @override
  State<AmountPage> createState() => _AmountPageState();
}

class _AmountPageState extends BaseComponentsPageState<AmountPage> {
  num _amount = 3000;
  int? _decimalDigits;
  _AmountSize _size = _AmountSize.large;

  // The amount field's helper text wraps, which the centered stage measures
  // too short at large text sizes.
  @override
  bool get wrapWithFill => false;

  TextStyle get _style => switch (_size) {
    _AmountSize.small => SDGATextStyles.textMediumMedium,
    _AmountSize.medium => SDGATextStyles.textExtraLargeSemiBold,
    _AmountSize.large => SDGATextStyles.displaySmallBold,
  };

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final TextStyle label = SDGATextStyles.textSmallRegular.copyWith(
      color: colors.texts.secondaryParagraph,
    );
    final TextStyle value = SDGATextStyles.textMediumSemiBold.copyWith(
      color: colors.texts.display,
    );
    Widget row(String title, num amount, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXS),
      child: Row(
        children: [
          Expanded(child: Text(title, style: label)),
          SDGAAmount(
            amount,
            style: color == null ? value : value.copyWith(color: color),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SDGAAmount(
              _amount,
              decimalDigits: _decimalDigits,
              style: _style.copyWith(color: colors.texts.display),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          // Inside other widgets: a list of values.
          row(l10n.amountMonthlyInstallment, 2450.5),
          row(l10n.amountRemaining, 184300),
          row(l10n.amountRefund, -250, color: colors.texts.success),
          const SizedBox(height: SDGANumbers.spacing2XL),
          // Inside a sentence: a span, then a plain string.
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: l10n.amountSentenceBefore),
                SDGAAmount.span(
                  context,
                  3000,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: colors.texts.primaryParagraph,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          Text(
            l10n.amountFeeMessage(SDGAAmount.formatWithSymbol(150)),
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: colors.texts.primaryParagraph,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          // A translated sentence that places the amount itself.
          SDGAAmount.rich(
            l10n.amountPayByMessage(
              '{amount}',
              SDGADateFormat.compact(DateTime(2026, 12, 31)),
            ),
            amounts: {'amount': _amount},
            decimalDigits: _decimalDigits,
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: colors.texts.primaryParagraph,
            ),
            amountStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: SDGANumbers.spacing2XL),
          // An amount field: the sign on the left, grouped thousands.
          SDGANumberInput.amount(
            value: _amount < 0 ? null : _amount,
            onChanged: (num? value) {
              if (value != null) setState(() => _amount = value);
            },
            decoration: SDGAInputDecoration(
              label: SDGALabel(l10n.amountFieldLabel),
              helperText: l10n.amountFieldHelper,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing2XL),
          Row(
            children: [
              for (final direction in TextDirection.values) ...[
                if (direction != TextDirection.values.first)
                  const SizedBox(width: SDGANumbers.spacingXL),
                Expanded(
                  child: buildDirectionalDemo(
                    direction: direction,
                    child: SDGAAmount(
                      _amount,
                      decimalDigits: _decimalDigits,
                      style: SDGATextStyles.textLargeSemiBold.copyWith(
                        color: colors.texts.display,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          buildHintText(l10n.amountSignNote),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty<num>(
        title: l10n.propValue,
        value: SDGAAmount.format(_amount),
        values: const [3000, 1234.5, 1234567, -250, 0],
        getText: SDGAAmount.format,
        onSelected: (item) => setState(() => _amount = item),
      ),
      buildSelectionProperty<int?>(
        title: l10n.propDecimals,
        value: _decimalsLabel(_decimalDigits),
        values: const [null, 0, 2],
        getText: _decimalsLabel,
        onSelected: (item) => setState(() => _decimalDigits = item),
      ),
      buildSelectionProperty<_AmountSize>(
        title: l10n.propSize,
        value: _sizeLabel(_size),
        values: _AmountSize.values,
        getText: _sizeLabel,
        onSelected: (item) => setState(() => _size = item),
      ),
    ];
  }

  String _decimalsLabel(int? digits) =>
      digits?.toString() ?? l10n.amountDecimalsAuto;

  String _sizeLabel(_AmountSize size) => switch (size) {
    _AmountSize.small => l10n.optSmall,
    _AmountSize.medium => l10n.optMedium,
    _AmountSize.large => l10n.optLarge,
  };
}
