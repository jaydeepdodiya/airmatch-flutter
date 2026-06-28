import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/user_profile.dart';
import '../bloc/profile_bloc.dart';
import '../constants/profile_constants.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final Set<String> _selectedLanguages = {};

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _selectedLanguages.addAll(widget.profile.languages);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLanguages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.selectAtLeastOneLanguage)),
      );
      return;
    }

    context.read<ProfileBloc>().add(
          ProfileOnboardingSubmitted(
            displayName: _nameController.text.trim(),
            languages: _selectedLanguages.toList()..sort(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listenWhen: (prev, curr) => prev.errorMessage != curr.errorMessage,
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(AppDimensions.paddingLg),
              children: [
                const SizedBox(height: AppDimensions.paddingLg),
                Center(
                  child: AppAvatar(
                    imageUrl: widget.profile.photoUrl,
                    name: widget.profile.displayName,
                    radius: 40,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                Text(
                  AppStrings.onboardingTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppDimensions.paddingXs),
                Text(
                  AppStrings.onboardingSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: AppDimensions.paddingXl),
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
                      const SizedBox(height: AppDimensions.paddingXs),
                      Text(
                        AppStrings.languagesHint,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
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
                      const SizedBox(height: AppDimensions.paddingXl),
                      AppButton(
                        label: AppStrings.completeProfile,
                        isLoading: state.isSaving,
                        onPressed: state.isSaving ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
