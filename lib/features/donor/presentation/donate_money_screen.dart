import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/donor_profile_repository.dart';
import 'donor_providers.dart';

class DonateMoneyScreen extends ConsumerStatefulWidget {
  final String ngoId;

  const DonateMoneyScreen({
    super.key,
    required this.ngoId,
  });

  @override
  ConsumerState<DonateMoneyScreen> createState() => _DonateMoneyScreenState();
}

class _DonateMoneyScreenState extends ConsumerState<DonateMoneyScreen> {
  int _selectedAmount = 1000;
  final _otherAmountController = TextEditingController();
  String _selectedChannel = 'JazzCash';
  NgoPublicProfile? _ngoProfile;
  bool _isLoading = true;

  final List<int> _amounts = [500, 1000, 5000, 10000];
  final List<String> _channels = ['JazzCash', 'Easypaisa', 'Bank'];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _otherAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final repo = ref.read(donorProfileRepositoryProvider);
    final profile = await repo.getNgoProfile(widget.ngoId, 'donor1');
    setState(() {
      _ngoProfile = profile;
      _isLoading = false;
    });
  }

  void _copyAccountInfo() {
    String info = '';
    if (_selectedChannel == 'JazzCash') {
      info = _ngoProfile?.jazzcash ?? '03007654321';
    } else if (_selectedChannel == 'Easypaisa') {
      info = _ngoProfile?.easypaisa ?? '03007654321';
    } else {
      info = _ngoProfile?.bank ?? 'Meezan Bank: PK36MEZN00012345678901';
    }

    Clipboard.setData(ClipboardData(text: info));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$_selectedChannel details copied: $info')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Donate Funds')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final ngoName = _ngoProfile?.name ?? 'Rizq Foundation';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donate Funds'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AppTokens.chipBg,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.verified, color: AppTokens.primary, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ngoName,
                              style: const TextStyle(
                                fontWeight: AppTokens.headingWeight,
                                fontSize: 17,
                                color: AppTokens.chipText,
                              ),
                            ),
                            const Text(
                              'Direct Financial Support for Food & Relief Drives',
                              style: TextStyle(color: AppTokens.chipText, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Select Amount (Rs)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _amounts.map((amt) {
                  final isSelected = _selectedAmount == amt;
                  return StatusChip(
                    label: 'Rs $amt',
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedAmount = amt;
                        _otherAmountController.clear();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _otherAmountController,
                label: 'Custom Amount (Rs)',
                hint: 'Enter custom amount',
                keyboardType: TextInputType.number,
                onChanged: (val) {
                  if (val.isNotEmpty) {
                    setState(() {
                      _selectedAmount = 0;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              Text(
                'Select Payment Channel',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _channels.map((ch) {
                  final isSelected = _selectedChannel == ch;
                  return StatusChip(
                    label: ch,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedChannel = ch),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_selectedChannel Account Info',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _selectedChannel == 'JazzCash'
                                  ? (_ngoProfile?.jazzcash ?? '03007654321')
                                  : _selectedChannel == 'Easypaisa'
                                      ? (_ngoProfile?.easypaisa ?? '03007654321')
                                      : (_ngoProfile?.bank ?? 'Meezan Bank: PK36MEZN0001234567'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: AppTokens.numberWeight,
                                color: AppTokens.primary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, color: AppTokens.primary),
                            onPressed: _copyAccountInfo,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Note: Payment is handled directly by the NGO. Please copy account details above and send funds via your mobile banking app.',
                style: TextStyle(color: AppTokens.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Copy Account Details',
                icon: Icons.content_copy,
                onPressed: _copyAccountInfo,
              ),
              const SizedBox(height: 12),

              CustomButton(
                label: 'View NGO Full Profile',
                isOutlined: true,
                onPressed: () => context.push('/donor/ngo-profile/${widget.ngoId}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
