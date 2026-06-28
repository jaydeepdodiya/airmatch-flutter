import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/profile_bloc.dart';
import '../constants/profile_constants.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProfileBloc>(),
          child: const ProfilePage(),
        ),
      ),
    );
  }

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final Set<String> _selectedLanguages = {};

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state.profile!;
    _nameController = TextEditingController(text: profile.displayName);
    _selectedLanguages.addAll(profile.languages);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLanguages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.selectAtLeastOneLanguage)),
      );
      return;
    }

    context.read<ProfileBloc>().add(
          ProfileUpdateSubmitted(
            displayName: _nameController.text.trim(),
            languages: _selectedLanguages.toList()..sort(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profile)),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listenWhen: (prev, curr) =>
            prev.isSaving != curr.isSaving || prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
            return;
          }
          if (!state.isSaving && state.status == ProfileStatus.loaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.profileSaved)),
            );
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final profile = state.profile;
          if (profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            children: [
              Center(
                child: AppAvatar(
                  imageUrl: profile.photoUrl,
                  name: profile.displayName,
                  radius: 40,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingMd),
              _ProfileInfoRow(
                label: AppStrings.email,
                value: profile.email,
                trailing: profile.emailVerified
                    ? Chip(
                        avatar: const Icon(Icons.verified, size: 16),
                        label: const Text(AppStrings.verified),
                      )
                    : null,
              ),
              const SizedBox(height: AppDimensions.paddingLg),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _nameController,
                      label: AppStrings.displayName,
                      validator: Validators.required,
                    ),
                    const SizedBox(height: AppDimensions.paddingLg),
                    Text(
                      AppStrings.languages,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppDimensions.paddingSm),
                    Wrap(
                      spacing: AppDimensions.paddingXs,
                      runSpacing: AppDimensions.paddingXs,
                      children: ProfileConstants.languageOptions.map((lang) {
                        final selected = _selectedLanguages.contains(lang);
                        return FilterChip(
                          label: Text(lang),
                          selected: selected,
                          onSelected: (value) {
                            setState(() {
                              if (value) {
                                _selectedLanguages.add(lang);
                              } else {
                                _selectedLanguages.remove(lang);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimensions.paddingLg),
                    AppButton(
                      label: AppStrings.saveProfile,
                      isLoading: state.isSaving,
                      onPressed: state.isSaving ? null : _save,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
