import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bmflocation/src/private/bdmap_location_callback_handler.dart';
import 'package:flutter_bmflocation/src/private/bdmap_location_dispatcher_factory.dart';
import 'package:flutter_bmflocation/src/private/bdmap_location_method_id.dart';

class LocationFlutterPlugin {
  static late MethodChannel _channel;

  late BMFLocationCallbackHandler _callbacklHandler;

  LocationFlutterPlugin() {
    _channel = const MethodChannel(BMFLocationConstants.kLocationChannelName);
    _callbacklHandler = BMFLocationCallbackHandler();
    _channel.setMethodCallHandler(_handlerMethod);
  }

  Future<dynamic> _handlerMethod(MethodCall call) async {
    return await _callbacklHandler.handlerMethod(call);
  }

  //设置AK(仅支持iOS)
  @Deprecated('已废弃since2.0.1，推荐使用 `authAK()`')
  static Future<bool> setApiKey(String key) async {
    return BMFLocationDispatcherFactory.instance.authDispatcher
        .keyAuthRequest(_channel, key);
  }

  // 设置AK(支持iOS、Ohos)
  // Android 目前不支持接口设置Apikey,
  // 请在主工程的Manifest文件里设置，详细配置方法请参考官网(https://lbsyun.baidu.com/)
  Future<bool> authAK(String key) async {
    return BMFLocationDispatcherFactory.instance.authDispatcher
        .keyAuthRequest(_channel, key);
  }

  //授权回调(仅支持iOS)
  void getApiKeyCallback({required BMFSetApiKeyResultCallback callback}) {
    _callbacklHandler.setLocationAuthCallback(callback);
  }

  // 设置是否同意隐私政策
  // 隐私政策官网链接：https://lbsyun.baidu.com/index.php?title=openprivacy
  // 未同意隐私政策之前无法使用定位及地理围栏等功能。
  Future<bool> setAgreePrivacy(bool isAgree) async {
    return BMFLocationDispatcherFactory.instance.authDispatcher
        .setAgreePrivacy(_channel, isAgree);
  }

  //设置定位参数
  Future<bool> prepareLoc(Map androidMap, Map iosMap, Map ohosMap) async {
    return BMFLocationDispatcherFactory.instance.optionsDispatcher
        .setLocationOptions(_channel, androidMap, iosMap, ohosMap);
  }

  // 关闭前台定位服务 （仅支持Android）
  Future<bool> disableLocInForeground() async {
    if (Platform.isIOS) {
      print('iOS暂不支持disableLocInForeground');
      return false;
    } else {
      return BMFLocationDispatcherFactory.instance.optionsDispatcher
          .setDisableLocInForeground(_channel);
    }
  }

  // 开发者应用如果有后台定位需求（支持Android、Ohos）
  // 在退到后台的时候，为了保证定位可以在后台一直运行， 可以调用该函数；
  // 会将定位SDK的SERVICE设置成为前台服务，适配ANDROID 8后台无法定位问题，其他版本下也会提高定位进程存活率
  // notifationId: 为通知栏notifation设置唯一id，必须大于0
  // title: 开发者自定义通知的标题
  // text: 开发者自定义通知的文本
  // bundleName和abilityName是鸿蒙平台需要的字段
  Future<bool> enableLocInForeground(
      {String notifationId = '',
      String notifationName = '',
      String title = '',
      String text = '',
      String bundleName = '',
      String abilityName = ''}) async {
    if (Platform.isIOS) {
      print('iOS暂不支持enableLocInForeground');
      return false;
    } else {
      return BMFLocationDispatcherFactory.instance.optionsDispatcher
          .setEnableLocInForeground(_channel,
              notifationId: notifationId,
              notifationName: notifationName,
              title: title,
              text: text,
              bundleName: bundleName,
              abilityName: abilityName);
    }
  }

  //开始连续定位
  Future<bool> startLocation() async {
    return BMFLocationDispatcherFactory.instance.resultDispatcher
        .startSeriesLocation(_channel);
  }

  //定位回调结果
  @Deprecated('已废弃since2.0.1，推荐使用 `seriesLocationCallback()`')
  void onResultCallback({required BMFLocationResultCallback callback}) {
    _callbacklHandler.seriesLocationCallback(callback);
  }

  //连续定位回调
  void seriesLocationCallback({required BMFLocationResultCallback callback}) {
    _callbacklHandler.seriesLocationCallback(callback);
  }

  //停止连续定位
  Future<bool> stopLocation() async {
    return BMFLocationDispatcherFactory.instance.resultDispatcher
        .stopSeriesLocation(_channel);
  }

  //单次定位
  Future<bool> singleLocation(Map arguments) async {
    //平台通信无鸿蒙 先注释
    // if (Platform.isIOS || Platform.isOhos) {
    if (Platform.isIOS) {
      return BMFLocationDispatcherFactory.instance.resultDispatcher
          .startSingleLocation(_channel, arguments);
    } else {
      return BMFLocationDispatcherFactory.instance.resultDispatcher
          .startSeriesLocation(_channel);
    }
  }

  //单次定位回调
  void singleLocationCallback({required BMFLocationResultCallback callback}) {
    _callbacklHandler.singleLocationCallback(callback);
  }

  //返回设备是否支持设备朝向（仅iOS支持）
  Future<bool> headingAvailable() async {
    return BMFLocationDispatcherFactory.instance.headingDispatcher
        .isSupportHeading(_channel);
  }

  //获取设备朝向
  Future<bool> startUpdatingHeading() async {
    return BMFLocationDispatcherFactory.instance.headingDispatcher
        .startHeading(_channel);
  }

  //停止获取设备朝向
  Future<bool> stopUpdatingHeading() async {
    return BMFLocationDispatcherFactory.instance.headingDispatcher
        .stopHeading(_channel);
  }

  //设备朝向回调
  void updateHeadingCallback({required BMFHeadingResultCallback callback}) {
    _callbacklHandler.headingCallback(callback);
  }
}

class GeofenceFlutterPlugin {
  static late MethodChannel _channel;

  late BMFLocationCallbackHandler _callbacklHandler;

  GeofenceFlutterPlugin() {
    _channel = const MethodChannel(BMFGeofenceConstants.kGeofenceChannelName);
    _callbacklHandler = BMFLocationCallbackHandler();
    _channel.setMethodCallHandler(_handlerMethod);
  }

  Future<dynamic> _handlerMethod(MethodCall call) async {
    return await _callbacklHandler.handlerMethod(call);
  }

  //iOS端使用地理围栏功能需要在工程中配置App registers for location updates权限。
  //添加圆形围栏
  void addCircleRegion(Map regionMap) async {
    BMFLocationDispatcherFactory.instance.geofenceDispatcher
        .addCircleGeofence(_channel, regionMap);
  }

  //添加多边形围栏
  void addPolygonRegion(Map regionMap) async {
    BMFLocationDispatcherFactory.instance.geofenceDispatcher
        .addPolygonGeofence(_channel, regionMap);
  }

  //围栏创建完成回调
  /*
       Android和iOS不同的是，Android不可重复创建相同的围栏，iOS可以
     */
  void geofenceFinishCallback(
      {required BMFCircleGeofenceCallback callback}) async {
    _callbacklHandler.geofenceCallback(callback);
  }

  //监听围栏状态改变回调
  /*
    结果
      1< 进入地理围栏   2< 在围栏内停留超过10分钟  3< 在地理围栏之外
  */
  void didGeoFencesStatusChangedCallback(
      {required BMFMonitorGeofenceCallback callback}) async {
    _callbacklHandler.monitorGeofenceCallback(callback);
  }

  //获取全部围栏
  Future<List?> getGeofenceIdList() async {
    return BMFLocationDispatcherFactory.instance.geofenceDispatcher
        .getGeofenceIdList(_channel);
  }

  //移除指定id围栏(仅支持iOS)
  void removeGeofenceWithId(String customId) async {
    if (Platform.isIOS) {
      return BMFLocationDispatcherFactory.instance.geofenceDispatcher
          .removeGeofenceCustomId(_channel, customId);
    } else {
      print('removeGeofenceWithId：暂不支持Android');
    }
  }

  //移除全部围栏
  void removeAllGeofence() async {
    return BMFLocationDispatcherFactory.instance.geofenceDispatcher
        .removeAllGeofence(_channel);
  }
}

class AuxiliaryFuctionFlutterPlugin {
  static late MethodChannel _channel;

  late BMFLocationCallbackHandler _callbacklHandler;

  AuxiliaryFuctionFlutterPlugin() {
    _channel = const MethodChannel(BMFLocationConstants.kLocationChannelName);
    _callbacklHandler = BMFLocationCallbackHandler();
    _channel.setMethodCallHandler(_handlerMethod);
  }

  Future<dynamic> _handlerMethod(MethodCall call) async {
    return await _callbacklHandler.handlerMethod(call);
  }

  //移动热点识别
  void getNetworkState() async {
    return BMFLocationDispatcherFactory.instance.auxiliaryDispatcher
        .getNetworkState(_channel);
  }

  //移动热点识别回调(需要开启定位)
  void networkStateCallback({required BMFNetworkStateCallback callback}) async {
    _callbacklHandler.networkStateCallback(callback);
  }
}
