import 'package:flutter_bmflocation/src/models/flutter_baidu_location_android_option.dart';
import 'package:flutter_bmflocation/src/models/flutter_baidu_location_base_option.dart';

/// 设置ohos端定位参数类
class BaiduLocationOhosOption extends BMFLocationBaseOption {
  /// 可选，设置发起定位请求的间隔，int类型，单位s,默认1s
  int? scanspan;

  /// 设定定位的最小更新距离
  double? distanceFilter;

  /// 是否需要返回地址信息
  bool? isNeedAddress;

  /// 是否需要返回位置描述信息
  bool? isNeedLocationDescribe;

  /// 是否需要返回周边poi信息
  bool? isNeedLocationPoiList;

  /// 设置定位模式，可选的模式有高精度、仅设备、仅网络。默认为高精度模式
  BMFLocationMode? locationMode;

  /// 可选，仅针对单次定位生效，设置单次定位的超时时间,单位ms
  int? singleLocationTimeout;

  /// 可选，设置返回经纬度坐标类型，默认gcj02，支持gcj02和bd09ll两种
  void setCoordType(BMFLocationCoordType coordType) {
    this.coordType = coordType;
  }

  void setDistanceFilter(double distanceFilter) {
    this.distanceFilter = distanceFilter;
  }

  void setScanspan(int scanspan) {
    this.scanspan = scanspan;
  }

  /// 是否需要返回地址信息
  void setIsNeedAddress(bool isNeedAddress) {
    this.isNeedAddress = isNeedAddress;
  }

  /// 是否需要返回周边poi信息
  void setIsNeedLocationPoiList(bool isNeedLocationPoiList) {
    this.isNeedLocationPoiList = isNeedLocationPoiList;
  }

  /// 是否需要返回位置描述信息
  void setIsNeedLocationDescribe(bool isNeedLocationDescribe) {
    this.isNeedLocationDescribe = isNeedLocationDescribe;
  }

  /// 设置定位模式，可选的模式有高精度、仅设备、仅网络，默认为高精度模式
  void setLocationMode(BMFLocationMode locationMode) {
    this.locationMode = locationMode;
  }

  void setSingleLocationTimeout(int singleLocationTimeout) {
    this.singleLocationTimeout = singleLocationTimeout;
  }

  /// 构造方法
  BaiduLocationOhosOption({
    required BMFLocationCoordType coordType,
    this.isNeedAddress,
    this.isNeedLocationPoiList,
    this.isNeedLocationDescribe,
    this.scanspan,
    this.distanceFilter,
    this.singleLocationTimeout,
    this.locationMode = BMFLocationMode.hightAccuracy,
  }) : super(coordType: coordType);

  /// 获取对本类所有变量赋值后的map键值对
  Map<String, Object?> getMap() {
    return {
      "coordType": coordType!.index,
      "scanspan": scanspan,
      "distanceFilter": distanceFilter,
      "singleLocationTimeout": singleLocationTimeout,
      "isNeedAddress": isNeedAddress,
      "isNeedLocationPoiList": isNeedLocationPoiList,
      "isNeedLocationDescribe": isNeedLocationDescribe,
      "locationMode": locationMode?.index,
    };
  }
}
