import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../map/domain/entities/selected_destination.dart';
import '../../../map/presentation/pages/destination_picker_page.dart';
import '../bloc/trip_bloc.dart';

class CreateTripPage extends StatefulWidget {
  const CreateTripPage({super.key});

  static Future<bool?> open(BuildContext context) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<TripBloc>(),
          child: const CreateTripPage(),
        ),
      ),
    );
  }

  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final _formKey = GlobalKey<FormState>();
  final _airportController = TextEditingController(text: 'SFO');
  final _terminalController = TextEditingController(text: '2');
  SelectedDestination? _destination = const SelectedDestination(
    label: 'Downtown San Francisco',
    lat: 37.7749,
    lng: -122.4194,
  );

  int _partySize = 1;
  String _luggage = 'carry_on';
  String _vehiclePref = 'economy';
  DateTime _arrivalAt = DateTime.now().add(const Duration(hours: 2));

  @override
  void dispose() {
    _airportController.dispose();
    _terminalController.dispose();
    super.dispose();
  }

  Future<void> _pickDestination() async {
    final result = await Navigator.of(context).push<SelectedDestination>(
      DestinationPickerPage.route(initial: _destination),
    );

    if (result != null) {
      setState(() => _destination = result);
    }
  }

  Future<void> _pickArrival() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDate: _arrivalAt,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_arrivalAt),
    );
    if (time == null || !mounted) return;

    setState(() {
      _arrivalAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final destination = _destination;
    if (destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.tapToPickDestination)),
      );
      return;
    }

    context.read<TripBloc>().add(
          TripCreateSubmitted(
            airportIata: _airportController.text.trim().toUpperCase(),
            terminal: _terminalController.text.trim(),
            arrivalAt: _arrivalAt.toUtc(),
            destinationLabel: destination.label,
            destinationLat: destination.lat,
            destinationLng: destination.lng,
            partySize: _partySize,
            luggage: _luggage,
            vehiclePref: _vehiclePref,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.createTrip)),
      body: BlocListener<TripBloc, TripState>(
        listenWhen: (prev, curr) => prev.isSubmitting != curr.isSubmitting,
        listener: (context, state) {
          if (state.isSubmitting) return;
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
            return;
          }
          Navigator.of(context).pop(true);
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            children: [
              AppTextField(
                controller: _airportController,
                label: AppStrings.airportIata,
                validator: Validators.airportIata,
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              AppTextField(
                controller: _terminalController,
                label: AppStrings.terminal,
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.arrivalTime),
                subtitle: Text(DateFormatter.full(_arrivalAt)),
                trailing: IconButton(
                  onPressed: _pickArrival,
                  icon: const Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: const Text(AppStrings.destination),
                  subtitle: Text(
                    _destination?.label ?? AppStrings.tapToPickDestination,
                  ),
                  trailing: TextButton(
                    onPressed: _pickDestination,
                    child: Text(
                      _destination == null
                          ? AppStrings.pickDestination
                          : AppStrings.changeDestination,
                    ),
                  ),
                  onTap: _pickDestination,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              DropdownButtonFormField<int>(
                initialValue: _partySize,
                decoration: const InputDecoration(labelText: AppStrings.partySize),
                items: List.generate(
                  6,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${i + 1}'),
                  ),
                ),
                onChanged: (v) => setState(() => _partySize = v ?? 1),
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              DropdownButtonFormField<String>(
                initialValue: _luggage,
                decoration: const InputDecoration(labelText: AppStrings.luggage),
                items: const [
                  DropdownMenuItem(
                    value: 'carry_on',
                    child: Text(AppStrings.carryOn),
                  ),
                  DropdownMenuItem(
                    value: 'checked',
                    child: Text(AppStrings.checked),
                  ),
                ],
                onChanged: (v) => setState(() => _luggage = v ?? 'carry_on'),
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              DropdownButtonFormField<String>(
                initialValue: _vehiclePref,
                decoration: const InputDecoration(labelText: AppStrings.vehicle),
                items: const [
                  DropdownMenuItem(
                    value: 'economy',
                    child: Text(AppStrings.economy),
                  ),
                  DropdownMenuItem(
                    value: 'xl',
                    child: Text(AppStrings.xl),
                  ),
                  DropdownMenuItem(
                    value: 'premium',
                    child: Text(AppStrings.premium),
                  ),
                ],
                onChanged: (v) => setState(() => _vehiclePref = v ?? 'economy'),
              ),
              const SizedBox(height: AppDimensions.paddingLg),
              BlocBuilder<TripBloc, TripState>(
                builder: (context, state) {
                  return AppButton(
                    label: AppStrings.publishTrip,
                    isLoading: state.isSubmitting,
                    onPressed: state.isSubmitting ? null : _submit,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
