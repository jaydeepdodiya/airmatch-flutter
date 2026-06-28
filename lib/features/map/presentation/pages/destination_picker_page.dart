import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/selected_destination.dart';
import '../cubit/destination_picker_cubit.dart';

class DestinationPickerPage extends StatefulWidget {
  const DestinationPickerPage({super.key, this.initial});

  final SelectedDestination? initial;

  static Route<SelectedDestination> route({SelectedDestination? initial}) {
    return MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => sl<DestinationPickerCubit>(),
        child: DestinationPickerPage(initial: initial),
      ),
    );
  }

  @override
  State<DestinationPickerPage> createState() => _DestinationPickerPageState();
}

class _DestinationPickerPageState extends State<DestinationPickerPage> {
  GoogleMapController? _mapController;
  final _searchController = TextEditingController();
  final _manualLabelController = TextEditingController();
  final _manualLatController = TextEditingController();
  final _manualLngController = TextEditingController();
  final _manualFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _searchController.text = initial.label;
      _manualLabelController.text = initial.label;
      _manualLatController.text = initial.lat.toString();
      _manualLngController.text = initial.lng.toString();
    }

    context.read<DestinationPickerCubit>().initialize(
          seed: initial == null
              ? null
              : SelectedDestinationSeed(
                  label: initial.label,
                  lat: initial.lat,
                  lng: initial.lng,
                ),
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _manualLabelController.dispose();
    _manualLatController.dispose();
    _manualLngController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _requestLocation() async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.locationPermissionTitle),
        content: const Text(AppStrings.locationPermissionMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.continueLabel),
          ),
        ],
      ),
    );

    if (shouldContinue == true && mounted) {
      final cubit = context.read<DestinationPickerCubit>();
      await cubit.useCurrentLocation();
      if (!mounted) return;
      final position = cubit.state.position;
      if (position != null) {
        await _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(position, 14),
        );
      }
    }
  }

  void _confirmSelection(DestinationPickerState state) {
    final position = state.position;
    if (position == null || state.label.trim().isEmpty) return;

    Navigator.of(context).pop(
      SelectedDestination(
        label: state.label.trim(),
        lat: position.latitude,
        lng: position.longitude,
      ),
    );
  }

  void _confirmManual() {
    if (!_manualFormKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      SelectedDestination(
        label: _manualLabelController.text.trim(),
        lat: double.parse(_manualLatController.text.trim()),
        lng: double.parse(_manualLngController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.pickDestination)),
      body: BlocConsumer<DestinationPickerCubit, DestinationPickerState>(
        listenWhen: (prev, curr) => prev.position != curr.position,
        listener: (context, state) {
          final position = state.position;
          if (position != null) {
            _mapController?.animateCamera(CameraUpdate.newLatLng(position));
          }
        },
        builder: (context, state) {
          if (!state.mapsConfigured) {
            return _ManualFallback(
              formKey: _manualFormKey,
              labelController: _manualLabelController,
              latController: _manualLatController,
              lngController: _manualLngController,
              onConfirm: _confirmManual,
            );
          }

          return Stack(
            children: [
              if (state.position != null)
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: state.position!,
                    zoom: 13,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: {
                    Marker(
                      markerId: const MarkerId('destination'),
                      position: state.position!,
                      draggable: true,
                      onDragEnd: (position) => context
                          .read<DestinationPickerCubit>()
                          .mapPositionChanged(position),
                    ),
                  },
                  onTap: (position) => context
                      .read<DestinationPickerCubit>()
                      .mapPositionChanged(position),
                )
              else
                const Center(child: CircularProgressIndicator()),
              Positioned(
                top: AppDimensions.paddingMd,
                left: AppDimensions.paddingMd,
                right: AppDimensions.paddingMd,
                child: _SearchPanel(
                  controller: _searchController,
                  suggestions: state.suggestions,
                  isSearching: state.isSearching,
                  onQueryChanged: context
                      .read<DestinationPickerCubit>()
                      .searchQueryChanged,
                  onSuggestionTap: context
                      .read<DestinationPickerCubit>()
                      .suggestionSelected,
                ),
              ),
              Positioned(
                right: AppDimensions.paddingMd,
                bottom: 180,
                child: FloatingActionButton.small(
                  heroTag: 'current_location',
                  onPressed:
                      state.isLoadingLocation ? null : _requestLocation,
                  child: state.isLoadingLocation
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _SelectionPanel(
                  label: state.label,
                  isResolving: state.isResolvingPlace,
                  errorMessage: state.errorMessage,
                  onConfirm:
                      state.hasSelection ? () => _confirmSelection(state) : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    required this.controller,
    required this.suggestions,
    required this.isSearching,
    required this.onQueryChanged,
    required this.onSuggestionTap,
  });

  final TextEditingController controller;
  final List<PlaceSuggestion> suggestions;
  final bool isSearching;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<PlaceSuggestion> onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: AppStrings.searchDestination,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(AppDimensions.paddingMd),
            ),
            onChanged: onQueryChanged,
          ),
          if (suggestions.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: suggestions.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final suggestion = suggestions[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined),
                    title: Text(suggestion.description),
                    onTap: () => onSuggestionTap(suggestion),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SelectionPanel extends StatelessWidget {
  const _SelectionPanel({
    required this.label,
    required this.isResolving,
    required this.errorMessage,
    required this.onConfirm,
  });

  final String label;
  final bool isResolving;
  final String? errorMessage;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppDimensions.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.selectedDestination,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppDimensions.paddingXs),
            Text(
              label.isEmpty ? AppStrings.tapMapOrSearch : label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppDimensions.paddingXs),
              Text(
                errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: AppDimensions.paddingMd),
            AppButton(
              label: AppStrings.confirmDestination,
              isLoading: isResolving,
              onPressed: onConfirm,
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualFallback extends StatelessWidget {
  const _ManualFallback({
    required this.formKey,
    required this.labelController,
    required this.latController,
    required this.lngController,
    required this.onConfirm,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController labelController;
  final TextEditingController latController;
  final TextEditingController lngController;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        children: [
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              child: Text(
                AppStrings.mapsNotConfigured,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          AppTextField(
            controller: labelController,
            label: AppStrings.destination,
            validator: Validators.required,
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          AppTextField(
            controller: latController,
            label: AppStrings.latitude,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.required,
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          AppTextField(
            controller: lngController,
            label: AppStrings.longitude,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: Validators.required,
          ),
          const SizedBox(height: AppDimensions.paddingLg),
          AppButton(
            label: AppStrings.confirmDestination,
            onPressed: onConfirm,
          ),
        ],
      ),
    );
  }
}
