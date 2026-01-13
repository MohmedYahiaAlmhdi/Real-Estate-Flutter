import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/premium_button.dart';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng currentCenter = const LatLng(33.5138, 36.2765);
  final MapController mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("pick_location_title".tr)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: currentCenter,
              initialZoom: 15.0,
              onPositionChanged: (camera, hasGesture) {
                currentCenter = camera.center;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.elite.realestate',
              ),
            ],
          ),

          const Center(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: 40,
              ),
              child: Icon(Icons.location_on, color: Colors.red, size: 50),
            ),
          ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: PremiumButton(
              text: "confirm_location_btn".tr,
              onPressed: () {
                Get.back(result: currentCenter);
              },
            ),
          ),

          Positioned(
            bottom: 100,
            right: Get.locale?.languageCode == 'ar' ? null : 20,
            left: Get.locale?.languageCode == 'ar' ? 20 : null,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              child: const Icon(Icons.my_location, color: AppColors.primary),
              onPressed: () {
                mapController.move(currentCenter, 15);
              },
            ),
          ),
        ],
      ),
    );
  }
}
