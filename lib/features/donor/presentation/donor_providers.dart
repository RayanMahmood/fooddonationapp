import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/donation_repository.dart';
import '../data/donor_profile_repository.dart';

final donationRepositoryProvider = Provider<DonationRepository>((ref) {
  return DonationRepository();
});

final donorProfileRepositoryProvider = Provider<DonorProfileRepository>((ref) {
  return DonorProfileRepository();
});
