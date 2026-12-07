import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/app/widgets/my_field.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/utils/core_utils.dart';
import 'package:reminiss/src/map/data/models/location_model.dart';

class SelectLocationSection extends StatelessWidget {
  const SelectLocationSection({
    required this.locationController,
    this.onFetchLocation,
    this.onGetLocationFromMap,
    super.key,
  });

  final TextEditingController locationController;
  final VoidCallback? onFetchLocation;
  final void Function(LocationModel)? onGetLocationFromMap;

  @override
  Widget build(BuildContext context) {
    return MyField(
      controller: locationController,
      hintText: 'Add location',
      prefixIconData: Icons.location_on_rounded,
      required: false,
      readOnly: true,
      onTap: () {
        CoreUtils.showBoxOptions(
          context,
          mainTitle: 'Add Location',
          titleBoxA: 'Location',
          subtitleBoxA: 'Get your location',
          titleBoxB: 'Map',
          subtitleBoxB: 'Choose from map',
          iconA: Icons.location_on_rounded,
          iconB: Icons.map,
          onTapBoxA: () async {
            Navigator.pop(context);
            HapticFeedback.lightImpact();
            if(onFetchLocation != null) onFetchLocation!();
          },
          onTapBoxB: () async {
            Navigator.pop(context);
            HapticFeedback.lightImpact();
            final location = (await context.pushNamed(RouteName.map))! as LocationModel;
            print('Location => $location');
            if(onGetLocationFromMap != null) onGetLocationFromMap!(location);
          },
        );
      },
    );
  }
}
