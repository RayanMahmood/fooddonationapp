import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/ngo_repository.dart';

final ngoRepositoryProvider = Provider<NgoRepository>((ref) {
  return NgoRepository();
});
