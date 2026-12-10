import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/offline_banner.dart';
import 'countries_model.dart';
import 'widgets/country_list.dart';
import 'widgets/region_chips.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  static const _debounce = Duration(milliseconds: 400);

  final _search = TextEditingController();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Waits until the user stops typing, then asks the API (R22).
  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(
      _debounce,
      () => context.read<CountriesModel>().search(query: value),
    );
  }

  void _submit(String value) {
    _timer?.cancel();
    context.read<CountriesModel>().search(query: value);
  }

  void _clear() {
    _search.clear();
    _submit('');
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CountriesModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              controller: _search,
              hintText: 'Search countries',
              leading: const Icon(Icons.search_rounded),
              elevation: const WidgetStatePropertyAll(0),
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: _submit,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          RegionChips(
            selected: model.region,
            onSelected: (region) => context.read<CountriesModel>().search(
              region: region,
              allRegions: region == null,
            ),
          ),
          const SizedBox(height: 8),
          if (model.fromCache && model.error == null)
            OfflineBanner(savedAt: model.savedAt),
          Expanded(
            child: RefreshIndicator(
              onRefresh: model.refresh,
              child: _body(model),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(CountriesModel model) {
    final error = model.error;
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (error != null) {
      return ErrorView(error: error, onRetry: model.refresh);
    }
    if (model.items.isEmpty) {
      return EmptyView(
        icon: Icons.travel_explore_rounded,
        message: 'No countries match your search.',
        actionLabel: 'Clear search',
        onAction: _clear,
      );
    }
    return CountryList(items: model.items);
  }
}
