import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/trip_bloc.dart';

class CreateTripPage extends StatefulWidget {
  const CreateTripPage({super.key});

  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final _formKey = GlobalKey<FormState>();
  final _airportController = TextEditingController(text: 'SFO');
  final _terminalController = TextEditingController(text: '2');
  final _destinationController = TextEditingController(
    text: 'Downtown San Francisco',
  );
  final _latController = TextEditingController(text: '37.7749');
  final _lngController = TextEditingController(text: '-122.4194');

  int _partySize = 1;
  String _luggage = 'carry_on';
  String _vehiclePref = 'economy';
  DateTime _arrivalAt = DateTime.now().add(const Duration(hours: 2));

  @override
  void dispose() {
    _airportController.dispose();
    _terminalController.dispose();
    _destinationController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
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

    context.read<TripBloc>().add(
      TripCreateSubmitted(
        airportIata: _airportController.text.trim().toUpperCase(),
        terminal: _terminalController.text.trim(),
        arrivalAt: _arrivalAt.toUtc(),
        destinationLabel: _destinationController.text.trim(),
        destinationLat: double.parse(_latController.text.trim()),
        destinationLng: double.parse(_lngController.text.trim()),
        partySize: _partySize,
        luggage: _luggage,
        vehiclePref: _vehiclePref,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Trip')),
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
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _airportController,
                decoration: const InputDecoration(labelText: 'Airport (IATA)'),
                validator: (v) =>
                    v == null || v.trim().length != 3 ? 'Use 3-letter code' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _terminalController,
                decoration: const InputDecoration(labelText: 'Terminal'),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Arrival time'),
                subtitle: Text(_arrivalAt.toLocal().toString()),
                trailing: IconButton(
                  onPressed: _pickArrival,
                  icon: const Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(labelText: 'Destination'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      decoration: const InputDecoration(labelText: 'Latitude'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      decoration: const InputDecoration(labelText: 'Longitude'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _partySize,
                decoration: const InputDecoration(labelText: 'Party size'),
                items: List.generate(
                  6,
                  (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                ),
                onChanged: (v) => setState(() => _partySize = v ?? 1),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _luggage,
                decoration: const InputDecoration(labelText: 'Luggage'),
                items: const [
                  DropdownMenuItem(value: 'carry_on', child: Text('Carry-on')),
                  DropdownMenuItem(value: 'checked', child: Text('Checked')),
                ],
                onChanged: (v) => setState(() => _luggage = v ?? 'carry_on'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _vehiclePref,
                decoration: const InputDecoration(labelText: 'Vehicle'),
                items: const [
                  DropdownMenuItem(value: 'economy', child: Text('Economy')),
                  DropdownMenuItem(value: 'xl', child: Text('XL')),
                  DropdownMenuItem(value: 'premium', child: Text('Premium')),
                ],
                onChanged: (v) => setState(() => _vehiclePref = v ?? 'economy'),
              ),
              const SizedBox(height: 24),
              BlocBuilder<TripBloc, TripState>(
                builder: (context, state) {
                  return FilledButton(
                    onPressed: state.isSubmitting ? null : _submit,
                    child: state.isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Publish Trip'),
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
