import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/status_chip.dart';

class MapViewScreen extends StatefulWidget {
  const MapViewScreen({super.key});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  String _filter = 'All';

  final List<Map<String, String>> _sampleNgos = [
    {'name': 'Rizq Foundation', 'dist': '1.2 km', 'address': 'Model Town, Lahore'},
    {'name': 'Edhi Foundation', 'dist': '2.5 km', 'address': 'Johar Town, Lahore'},
    {'name': 'Al-Khidmat Foundation', 'dist': '3.8 km', 'address': 'Ferozepur Road, Lahore'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby NGO Map'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StatusChip(
                    label: 'All',
                    isSelected: _filter == 'All',
                    onTap: () => setState(() => _filter = 'All'),
                  ),
                  StatusChip(
                    label: 'NGOs',
                    isSelected: _filter == 'NGOs',
                    onTap: () => setState(() => _filter = 'NGOs'),
                  ),
                  StatusChip(
                    label: 'Active Pickups',
                    isSelected: _filter == 'Active Pickups',
                    onTap: () => setState(() => _filter = 'Active Pickups'),
                  ),
                ],
              ),
            ),

            // Interactive Map Placeholder
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: AppTokens.inputBg,
                  borderRadius: BorderRadius.circular(AppTokens.cardRadius),
                  border: Border.all(color: AppTokens.inputBorder),
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map, size: 64, color: AppTokens.primary),
                          SizedBox(height: 8),
                          Text(
                            'Map View (Lahore Region)',
                            style: TextStyle(
                              color: AppTokens.text,
                              fontWeight: AppTokens.headingWeight,
                            ),
                          ),
                          Text(
                            'Pins show verified NGO centers & active delivery routes',
                            style: TextStyle(color: AppTokens.mutedText, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 40,
                      left: 60,
                      child: _buildMapPin('Rizq Foundation', true),
                    ),
                    Positioned(
                      bottom: 50,
                      right: 80,
                      child: _buildMapPin('Edhi Foundation', true),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // NGO List Cards
            Expanded(
              flex: 2,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: _sampleNgos.length,
                itemBuilder: (context, index) {
                  final ngo = _sampleNgos[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTokens.primary,
                        child: Icon(Icons.location_city, color: Colors.white, size: 20),
                      ),
                      title: Text(ngo['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${ngo['dist']} • ${ngo['address']}'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(70, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () => context.push('/donor/create-donation'),
                        child: const Text('Donate'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPin(String label, bool isNgo) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTokens.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
        const Icon(Icons.location_on, color: AppTokens.primary, size: 28),
      ],
    );
  }
}
