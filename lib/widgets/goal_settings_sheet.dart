import 'package:flutter/material.dart';

import '../models/money_goal.dart';
import '../theme/app_theme.dart';

Future<void> showGoalSettingsSheet(
  BuildContext context, {
  required MoneyGoal initialGoal,
  required Future<void> Function(MoneyGoal goal) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return GoalSettingsSheet(
        initialGoal: initialGoal,
        onSubmit: onSubmit,
      );
    },
  );
}

class GoalSettingsSheet extends StatefulWidget {
  const GoalSettingsSheet({
    super.key,
    required this.initialGoal,
    required this.onSubmit,
  });

  final MoneyGoal initialGoal;
  final Future<void> Function(MoneyGoal goal) onSubmit;

  @override
  State<GoalSettingsSheet> createState() => _GoalSettingsSheetState();
}

class _GoalSettingsSheetState extends State<GoalSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _monthlyTargetController;
  late double _streakTarget;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _monthlyTargetController = TextEditingController(
      text: widget.initialGoal.monthlySavingsTarget.toStringAsFixed(0),
    );
    _streakTarget = widget.initialGoal.noSpendStreakTarget.toDouble();
  }

  @override
  void dispose() {
    _monthlyTargetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final monthlyTarget =
        double.tryParse(_monthlyTargetController.text.trim()) ?? 0;
    if (monthlyTarget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a goal greater than zero.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.onSubmit(
        MoneyGoal(
          monthlySavingsTarget: monthlyTarget,
          noSpendStreakTarget: _streakTarget.round(),
        ),
      );

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal settings could not be saved.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppThemeColors.sand,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppThemeColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Update challenge',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Adjust the monthly savings target and the no-spend streak you want to build next.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _monthlyTargetController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monthly savings target',
                  prefixText: '\$ ',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a savings target.';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Enter a valid number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'No-spend streak target: ${_streakTarget.round()} days',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Slider(
                value: _streakTarget,
                min: 2,
                max: 14,
                divisions: 12,
                label: _streakTarget.round().toString(),
                onChanged: (value) {
                  setState(() {
                    _streakTarget = value;
                  });
                },
              ),
              Text(
                'This challenge counts consecutive days with no expense transactions.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(_isSubmitting ? 'Saving...' : 'Save goal'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

