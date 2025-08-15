import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../widgets/loading_indicator.dart';
import 'risk_form_controller.dart';
import 'result_page.dart';
import '../home/main_scaffold.dart';

class RiskFormPage extends ConsumerStatefulWidget {
  const RiskFormPage({Key? key}) : super(key: key);
  @override
  ConsumerState<RiskFormPage> createState() => _RiskFormPageState();
}

class _RiskFormPageState extends ConsumerState<RiskFormPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _hba1cController = TextEditingController();
  final _glucoseController = TextEditingController();

  String _gender = AppConstants.genderOptions[0];
  String _smoking = AppConstants.smokingHistoryOptions[0];
  bool _hypertension = false;
  bool _heartDisease = false;
  double? _bmi;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _heightController.addListener(_calculateBMI);
    _weightController.addListener(_calculateBMI);
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(_controller);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.forward());
  }

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _hba1cController.dispose();
    _glucoseController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _calculateBMI() {
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);
    if (height != null && weight != null && height > 0) {
      setState(() {
        _bmi = weight / ((height / 100) * (height / 100));
      });
    } else {
      setState(() {
        _bmi = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final input = {
      'age': int.parse(_ageController.text),
      'gender': _gender[0].toUpperCase() + _gender.substring(1).toLowerCase(), // Capitalize first letter
      'bmi': _bmi ?? 0,
      'hypertension': _hypertension ? 1 : 0,
      'heart_disease': _heartDisease ? 1 : 0,
      'smoking_history': _smoking,
      'HbA1c_level': double.parse(_hba1cController.text),
      'blood_glucose_level': double.parse(_glucoseController.text),
    };
    // Debug: Print input before sending
    print('Submitting input to /predict:');
    print(input);
    final success = await ref.read(riskFormControllerProvider.notifier).submit(context, input);
    final state = ref.read(riskFormControllerProvider);
    if (success && state.result != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultPage(result: state.result!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final riskState = ref.watch(riskFormControllerProvider);
    final theme = Theme.of(context);
    return MainScaffold(
      selectedIndex: 1,
      child: Scaffold(
        appBar: AppBar(title: const Text('Risk Assessment')),
        body: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 4,
                color: theme.colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text('Fill in your details', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Age',
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            filled: true,
                            fillColor: theme.colorScheme.surface,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            if (n == null || n < 1 || n > 120) return '1-120';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _gender,
                          items: AppConstants.genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                          onChanged: (v) => setState(() => _gender = v!),
                          decoration: InputDecoration(
                            labelText: 'Gender',
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            filled: true,
                            fillColor: theme.colorScheme.surface,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _heightController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Height (cm)',
                                  floatingLabelBehavior: FloatingLabelBehavior.auto,
                                  filled: true,
                                  fillColor: theme.colorScheme.surface,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                ),
                                validator: (v) {
                                  final n = double.tryParse(v ?? '');
                                  if (n == null || n < 50 || n > 250) return '50-250';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _weightController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Weight (kg)',
                                  floatingLabelBehavior: FloatingLabelBehavior.auto,
                                  filled: true,
                                  fillColor: theme.colorScheme.surface,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                ),
                                validator: (v) {
                                  final n = double.tryParse(v ?? '');
                                  if (n == null || n < 10 || n > 300) return '10-300';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('BMI: ${_bmi?.toStringAsFixed(1) ?? '-'}', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          value: _hypertension,
                          onChanged: (v) => setState(() => _hypertension = v),
                          title: const Text('Hypertension'),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          tileColor: theme.colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        SwitchListTile(
                          value: _heartDisease,
                          onChanged: (v) => setState(() => _heartDisease = v),
                          title: const Text('Heart Disease'),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          tileColor: theme.colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        DropdownButtonFormField<String>(
                          value: _smoking,
                          items: AppConstants.smokingHistoryOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (v) => setState(() => _smoking = v!),
                          decoration: InputDecoration(
                            labelText: 'Smoking History',
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            filled: true,
                            fillColor: theme.colorScheme.surface,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _hba1cController,
                          decoration: InputDecoration(
                            labelText: 'HbA1c Level',
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            filled: true,
                            fillColor: theme.colorScheme.surface,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n < 0 || n > 20) return '0-20';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _glucoseController,
                          decoration: InputDecoration(
                            labelText: 'Blood Glucose Level',
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                            filled: true,
                            fillColor: theme.colorScheme.surface,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n < 0 || n > 350) return '0-350';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: riskState.isLoading
                              ? const LoadingIndicator()
                              : SizedBox(
                                  width: double.infinity,
                                  key: ValueKey(riskState.isLoading),
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.analytics),
                                    label: const Text('Submit'),
                                    onPressed: _submit,
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 18),
                                      backgroundColor: theme.colorScheme.primary,
                                      foregroundColor: theme.colorScheme.onPrimary,
                                      textStyle: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}