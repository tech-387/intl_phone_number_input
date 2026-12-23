import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:intl_phone_number_input/src/models/country_model.dart';
import 'package:intl_phone_number_input/src/utils/test/test_helper.dart';
import 'package:intl_phone_number_input/src/utils/util.dart';

/// Creates a list of Countries with a search textfield.
class CountrySearchListWidget extends StatefulWidget {
  final List<Country> countries;
  final InputDecoration? searchBoxDecoration;
  final String? locale;
  final ScrollController? scrollController;
  final bool autoFocus;
  final bool? showFlags;
  final bool? useEmoji;
  final SelectorConfig selectorConfig;

  const CountrySearchListWidget(
    this.countries,
    this.locale, {
    required this.selectorConfig,
    this.searchBoxDecoration,
    this.scrollController,
    this.showFlags,
    this.useEmoji,
    this.autoFocus = false,
  });

  @override
  _CountrySearchListWidgetState createState() =>
      _CountrySearchListWidgetState();
}

class _CountrySearchListWidgetState extends State<CountrySearchListWidget> {
  late final TextEditingController _searchController = TextEditingController();
  late List<Country> filteredCountries;

  bool isSearchInputEmpty = true;

  @override
  void initState() {
    final String value = _searchController.text.trim();
    _searchController.addListener(_searchInputListener);
    filteredCountries = Utils.filterCountries(
      countries: widget.countries,
      locale: widget.locale,
      value: value,
    );
    super.initState();
  }

  void _searchInputListener() {
    setState(() {
      isSearchInputEmpty = _searchController.text.isEmpty;
      print("isSearchInputEmpty: $isSearchInputEmpty");
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_searchInputListener);
    _searchController.dispose();
    super.dispose();
  }

  /// Returns [InputDecoration] of the search box
  InputDecoration getSearchBoxDecoration() {
    return widget.searchBoxDecoration ??
        InputDecoration(labelText: 'Search by country name or dial code');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.selectorConfig.showBottomSheetDragHandle) ...[
          SizedBox(height: 8),
          Container(
            height: 5,
            width: 36,
            decoration: BoxDecoration(
              color: widget.selectorConfig.bottomSheetDragHandleColor,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          SizedBox(
            height: 5,
          ),
        ],
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: widget.searchBoxDecoration?.fillColor ??
                Theme.of(context).inputDecorationTheme.fillColor,
            border: null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: widget.searchBoxDecoration?.contentPadding ??
                      EdgeInsets.symmetric(vertical: 11, horizontal: 16),
                  child: TextFormField(
                    key: Key(TestHelper.CountrySearchInputKeyValue),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      hintText: widget.searchBoxDecoration?.hintText,
                      hintStyle: widget.searchBoxDecoration?.hintStyle,
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    controller: _searchController,
                    autofocus: widget.autoFocus,
                    onChanged: (value) {
                      final String value = _searchController.text.trim();
                      return setState(
                        () => filteredCountries = Utils.filterCountries(
                          countries: widget.countries,
                          locale: widget.locale,
                          value: value,
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (widget.selectorConfig.searchBoxSuffixBuilder != null &&
                  !isSearchInputEmpty) ...[
                const SizedBox(width: 8),
                widget.selectorConfig.searchBoxSuffixBuilder!(
                  () {
                    _searchController.clear();
                    final String value = _searchController.text.trim();
                    return setState(
                      () => filteredCountries = Utils.filterCountries(
                        countries: widget.countries,
                        locale: widget.locale,
                        value: value,
                      ),
                    );
                  },
                ),
              ]
            ],
          ),
        ),
        Flexible(
          child: ListView.builder(
            controller: widget.scrollController,
            shrinkWrap: true,
            itemCount: filteredCountries.length,
            itemBuilder: (BuildContext context, int index) {
              Country country = filteredCountries[index];

              return DirectionalCountryListTile(
                country: country,
                locale: widget.locale,
                showFlags: widget.showFlags!,
                useEmoji: widget.useEmoji!,
                selectorConfig: widget.selectorConfig,
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }
}

class DirectionalCountryListTile extends StatelessWidget {
  final Country country;
  final String? locale;
  final bool showFlags;
  final bool useEmoji;
  final SelectorConfig selectorConfig;

  const DirectionalCountryListTile({
    Key? key,
    required this.country,
    required this.locale,
    required this.showFlags,
    required this.useEmoji,
    required this.selectorConfig,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key(TestHelper.countryItemKeyValue(country.alpha2Code)),
      onTap: () => Navigator.of(context).pop(country),
      child: Padding(
        padding: selectorConfig.countryListItemTilePadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          spacing: 8,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 16,
              children: [
                if (showFlags) _Flag(country: country, useEmoji: useEmoji),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${Utils.getCountryName(country, locale)}',
                          textDirection: Directionality.of(context),
                          textAlign: TextAlign.start,
                          style: selectorConfig.countryTitleTextStyle,
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${country.dialCode ?? ''}',
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                          style: selectorConfig.countrySubtitleTextStyle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  final Country? country;
  final bool? useEmoji;

  const _Flag({Key? key, this.country, this.useEmoji}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return country != null
        ? Container(
            child: useEmoji!
                ? Text(
                    Utils.generateFlagEmojiUnicode(country?.alpha2Code ?? ''),
                    style: Theme.of(context).textTheme.headlineSmall,
                  )
                : country?.flagUri != null
                    ? CircleAvatar(
                        backgroundImage: AssetImage(
                          country!.flagUri,
                          package: 'intl_phone_number_input',
                        ),
                      )
                    : SizedBox.shrink(),
          )
        : SizedBox.shrink();
  }
}
