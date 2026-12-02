import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/app_config.dart';

/// Retains the existing image geometry while loading bundled demo assets.
class DemoImages {
  static ImageProvider provider(String url) {
    if (AppConfig.demoMode) {
      return AssetImage(
          url.startsWith('assets/') ? url : 'assets/images/headset.png');
    }
    return NetworkImage(url);
  }

  static Widget network(String url,
      {Key? key,
      double? width,
      double? height,
      BoxFit? fit,
      ImageErrorWidgetBuilder? errorBuilder,
      ImageLoadingBuilder? loadingBuilder,
      AlignmentGeometry alignment = Alignment.center}) {
    if (AppConfig.demoMode) {
      return Image.asset(
          url.startsWith('assets/') ? url : 'assets/images/headset.png',
          key: key,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          errorBuilder: errorBuilder);
    }
    return Image.network(url,
        key: key,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: errorBuilder,
        loadingBuilder: loadingBuilder);
  }

  static Widget cached(
      {required String imageUrl,
      double? width,
      double? height,
      BoxFit? fit,
      Widget Function(BuildContext, String)? placeholder,
      Widget Function(BuildContext, String, Object)? errorWidget}) {
    if (AppConfig.demoMode) {
      return Image.asset(
          imageUrl.startsWith('assets/')
              ? imageUrl
              : 'assets/images/headset.png',
          width: width,
          height: height,
          fit: fit);
    }
    return CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: placeholder,
        errorWidget: errorWidget);
  }
}
