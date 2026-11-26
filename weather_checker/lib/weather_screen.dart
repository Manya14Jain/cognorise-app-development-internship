import 'package:flutter/material.dart';

import 'weather_controller.dart';
import 'widgets/weather_card.dart';

/// Keeps the layout phone-shaped and centred on tablets and browsers.
const _maxContentWidth = 560.0;

/// Search field on top; below it, whatever the controller's state calls for.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.controller});

  final WeatherController controller;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cityField = TextEditingController();

  @override
  void dispose() {
    _cityField.dispose();
    super.dispose();
  }

  void _submitSearch() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.controller.search(_cityField.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather Checker')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildSearchForm(),
                  const SizedBox(height: 24),
                  _buildStateView(widget.controller.state),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForm() {
    final isLoading = widget.controller.isLoading;
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _cityField,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'City name',
                hintText: 'e.g. Mumbai',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a city name.'
                  : null,
              onFieldSubmitted: (_) => _submitSearch(),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: isLoading ? null : _submitSearch,
              child: const Text('Search'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStateView(WeatherState state) {
    return switch (state) {
      WeatherIdle() => const _StatusMessage(
        icon: Icons.travel_explore_rounded,
        title: 'Search for a city',
        body: 'Type a city name above to see the current weather.',
      ),
      WeatherLoading(:final cityName) => Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Checking the weather in $cityName…'),
          ],
        ),
      ),
      WeatherLoaded(:final report, :final isFromCache) => Column(
        children: [
          if (isFromCache)
            const _NoticeBanner(
              text: 'Showing your last search. Search again for live weather.',
            ),
          WeatherCard(report: report),
        ],
      ),
      WeatherFailed(:final cityName, :final message, :final lastSavedReport) =>
        Column(
          children: [
            _StatusMessage(
              icon: Icons.cloud_off_rounded,
              title: "Couldn't load the weather",
              body: message,
              action: FilledButton.tonalIcon(
                onPressed: () => widget.controller.search(cityName),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ),
            if (lastSavedReport != null) ...[
              const SizedBox(height: 24),
              const _NoticeBanner(
                text: 'Last saved result (may be out of date)',
              ),
              WeatherCard(report: lastSavedReport),
            ],
          ],
        ),
    };
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(icon, size: 56, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(body, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.history_rounded,
            size: 18,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: colors.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
