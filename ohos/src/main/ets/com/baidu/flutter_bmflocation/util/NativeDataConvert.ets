import { BDLocation } from '@bdmap/locsdk';
import { AnyValue } from '../Constant';
import { List } from '@kit.ArkTS';

export function isNumber(key: object | undefined): boolean {
  return typeof (key) == 'number'
}

export function isString(key: object | undefined): boolean {
  return typeof (key) == 'string'
}

export function isBoolean(key: object | undefined): boolean {
  return typeof (key) == 'boolean'
}


export class NativeDataConvert {
  static locationToMap(bdLocation: BDLocation): Map<string, AnyValue> | null {
    if (bdLocation) {
      let resultMap: Map<string, AnyValue> = new Map
      let locType = bdLocation.getLocType()
      resultMap.set('errorCode', locType)
      resultMap.set('errorInfo', bdLocation.getLocTypeDescription())
      resultMap.set('callbackTime', NativeDataConvert.getFormatDateStr())
      resultMap.set('locationID', bdLocation.getLocationId())
      if (bdLocation.isLocSuccess()) {
        //定位成功
        resultMap.set('locType', locType)
        resultMap.set('locTime', bdLocation.getTime())
        resultMap.set('course', bdLocation.getDirection())
        resultMap.set('latitude', bdLocation.getLatitude())
        resultMap.set('longitude', bdLocation.getLongitude())
        resultMap.set('speed', bdLocation.getSpeed())
        resultMap.set('altitude', bdLocation.getAltitude())
        resultMap.set('radius', bdLocation.getRadius())
        resultMap.set('country', bdLocation.getCountry())
        resultMap.set('countryCode', bdLocation.getCountryCode())
        resultMap.set('province', bdLocation.getProvince())
        resultMap.set('city', bdLocation.getCity())
        resultMap.set('cityCode', bdLocation.getCityCode())
        resultMap.set('district', bdLocation.getDistrict())
        resultMap.set('adCode', bdLocation.getAdCode())
        resultMap.set('town', bdLocation.getTown())
        resultMap.set('street', bdLocation.getStreet())
        resultMap.set('getStreetNumber', bdLocation.getStreetNumber())
        resultMap.set('address', bdLocation.getAddrStr())
        resultMap.set('locationDetail', bdLocation.getLocationDescribe())

        if (bdLocation.getPoiRegion() != null) {
          let regionMap: Map<string, AnyValue> = new Map
          regionMap.set('tags', bdLocation.getPoiRegion()?.getTags());
          regionMap.set('name', bdLocation.getPoiRegion()?.getName());
          regionMap.set('directionDesc', bdLocation.getPoiRegion()?.getDirectionDesc());
          resultMap.set('poiRegion', regionMap)
        }

        if (bdLocation.getPoiList() != null && bdLocation.getPoiList().length > 0) {
          let poiList = new List<AnyValue>()
          bdLocation.getPoiList().forEach(item => {
            if (item) {
              let itemMap: Map<string, AnyValue> = new Map
              itemMap.set('tags', item.getTags())
              itemMap.set('name', item.getName())
              itemMap.set('addr', item.getAddr())
              itemMap.set('uid', item.getId())
              poiList.add(itemMap)
            }
          })
          resultMap.set('pois', poiList)
        }
      }
      return resultMap
    }
    return null
  }

  static getFormatDateStr() {
    let date = new Date
    let year = date.getFullYear();
    let month = String(date.getMonth() + 1).padStart(2, '0'); // 月份是从0开始的
    let day = String(date.getDate()).padStart(2, '0');
    let hours = String(date.getHours()).padStart(2, '0');
    let minutes = String(date.getMinutes()).padStart(2, '0');
    let seconds = String(date.getSeconds()).padStart(2, '0');

    return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
  }
}