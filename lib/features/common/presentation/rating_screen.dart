import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import 'common_providers.dart';

class RatingScreen extends ConsumerStatefulWidget {
  final String donationId;
  final String ratedUserId;

  const RatingScreen({
    super.key,
    required this.donationId,
    required this.ratedUserId,
  });

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  int _rating = 5;
  final Set<String> _selectedTags = {'On time', 'Polite'};
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  final List<String> _availableTags = ['On time', 'Polite', 'Clean', 'Helpful', 'Communicative'];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final repo = ref.read(ratingReportRepositoryProvider);
    await repo.submitRating(
      donationId: widget.donationId,
      raterId: user.id,
      ratedUserId: widget.ratedUserId,
      rating: _rating,
      tags: _selectedTags.toList(),
      comment: _commentController.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you for your feedback!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Experience'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'How was your experience?',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Your feedback helps us maintain high food quality and volunteer service standards.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // 5 Star Rating Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starIndex = index + 1;
                  return IconButton(
                    iconSize: 40,
                    icon: Icon(
                      starIndex <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() {
                        _rating = starIndex;
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 24),

              Text(
                'Tags',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return StatusChip(
                    label: tag,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedTags.remove(tag);
                        } else {
                          _selectedTags.add(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                controller: _commentController,
                label: 'Additional Comment',
                hint: 'Write any details about the delivery or food quality...',
                maxLines: 4,
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Submit Feedback',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
