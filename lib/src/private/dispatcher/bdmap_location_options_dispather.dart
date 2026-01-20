import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bmflocation/src/private/bdmap_location_method_id.dart';

class BMFLocationOptionsDispatcher {
  /// 设置定位参数
  Future<bool> setLocationOptions(
      MethodChannel channel, Map androidMap, Map iosMap, Map ohosMap) async {
    ArgumentError.checkNotNull(androidMap, "androidMap");
    ArgumentError.checkNotNull(iosMap, "iosMap");

    bool result = false;
    try {
      Map map = (await channel.invokeMethod(
          BMFLocationOptionsMethodId.kLocationSetOptions,
          Platform.isAndroid
              ? androidMap
              : Platform.isIOS
                  ? iosMap
                  : ohosMap) as Map);
      result = map['result'] as bool;
    } on PlatformException catch (e) {
      print(e.toString());
    }
    return result;
  }

  Future<bool> setDisableLocInForeground(MethodChannel channel) async {
    bool result = false;
    try {
      Map map = (await channel.invokeMethod(
          BMFLocationOptionsMethodId.kDisableLocInForeground) as Map);
      result = map['result'] as bool;
    } on PlatformException catch (e) {
      print(e.toString());
    }
    return result;
  }

  Future<bool> setEnableLocInForeground(MethodChannel channel,
      {String notifationId = '',
      String notifationName = '',
      String title = '',
      String text = '',
      String bundleName = '',
      String abilityName = ''}) async {
    bool result = false;
    try {
      Map optionMap = {};
      if (Platform.isAndroid) {
        optionMap = {
          'notifationId': notifationId,
          'notifationName': notifationName,
          'title': title,
          'text': text
        };
        //平台通信无鸿蒙 先注释
        // } else if (Platform.isOhos) {
      } else if (false) {
        optionMap = {'bundleName': bundleName, 'abilityName': abilityName};
      }
      Map map = (await channel.invokeMethod(
          BMFLocationOptionsMethodId.kEnableLocInForeground, optionMap) as Map);
      result = map['result'] as bool;
    } on PlatformException catch (e) {
      print(e.toString());
    }
    return result;
  }
}
