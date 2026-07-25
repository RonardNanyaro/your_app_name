import 'package:flutter/material.dart';
import '../../domain/entities/beacon_entity.dart';

class BeaconCard extends StatelessWidget {
  final BeaconEntity beacon;
  final VoidCallback? onTap;
  final bool isClosest;

  const BeaconCard({
    super.key,
    required this.beacon,
    this.onTap,
    this.isClosest = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isClosest ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isClosest 
            ? BorderSide(color: Colors.green.shade400, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Signal indicator
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: beacon.signalColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi,
                  color: beacon.signalColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              // Beacon info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      beacon.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${beacon.id.substring(0, beacon.id.length > 8 ? 8 : beacon.id.length)}...',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildTag(beacon.signalQuality, beacon.signalColor),
                        const SizedBox(width: 8),
                        if (beacon.distance != null)
                          _buildTag(
                            '${beacon.distance!.toStringAsFixed(1)}m',
                            Colors.blue,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // RSSI value
              Column(
                children: [
                  Text(
                    '${beacon.rssi}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: beacon.signalColor,
                    ),
                  ),
                  Text(
                    'dBm',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}