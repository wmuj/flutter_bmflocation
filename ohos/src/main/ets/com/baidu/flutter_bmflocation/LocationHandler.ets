import { LocationClient, LocationClientOption, LocationMode } from '@bdmap/locsdk';
import { MethodCall, MethodChannel, MethodResult } from '@ohos/flutter_ohos';
import { MethodConstant } from './Constant';
import LogUtil from './util/LogUtil';
import { common, WantAgent, wantAgent } from '@kit.AbilityKit';
import { LocationListener } from './LocationListener';
import { isBoolean, isNumber, isString } from './util/NativeDataConvert';

export class LocationHandler {
  private sContext: common.Context | null
  private sChannel: MethodChannel | null = null;
  private sCall: MethodCall | null = null;
  private sResult: MethodResult | null = null;
  private sLocationClient: LocationClient | null = null
  private sListener: LocationListener | null = null
  private sLocationMethod: string = ''

  constructor(channel: MethodChannel | null, context: common.Context | null) {
    this.sChannel = channel
    this.sContext = context
    this.init(context)
  }

  init(context: common.Context | null) {
    try {
      if (this.sLocationClient == null && context) {
        this.sLocationClient = new LocationClient(context)
      }
    } catch (e) {
      LogUtil.error(`init failed:${e}`)
    }
  }

  handleMethod(call: MethodCall, result: MethodResult) {
    this.sCall = call
    this.sResult = result
    if (call) {
      switch (call.method) {
        case MethodConstant.LOCATION_SET_OPTIONS:
          this.setOption()
          break
        case MethodConstant.LOCATION_SINGLE_LOC:
          this.sLocationMethod = call.method
          this.singleLocation()
          break
        case MethodConstant.LOCATION_SERIES_LOC:
          this.sLocationMethod = call.method
          this.seriesLoc()
          break
        case MethodConstant.LOCATION_STOP_LOC:
          if (this.sLocationClient) {
            if (this.sListener) {
              this.sLocationClient.unRegisterLocationListener(this.sListener)
              this.sListener == null
            }
            this.sLocationClient.stop()
            this.callback(true)
          } else {
            this.callback(false)
          }
          break
        case MethodConstant.LOCATION_ENABLE_BACKGROUND:
          this.enableLocInBackground()
          break
        case MethodConstant.LOCATION_DISABLE_BACKGROUND:
          if (this.sLocationClient) {
            this.sLocationClient.disableLocInBackground()
            this.callback(true)
          } else {
            this.callback(false)
          }
          break
        default:
          this.callback(false)
          break
      }
    }
  }

  enableLocInBackground() {
    if (this.sCall) {
      let bundleName: object = this.sCall.argument('bundleName')
      let abilityName: object = this.sCall.argument('abilityName')
      if (isString(bundleName) && isString(abilityName)) {
        let wantAgentInfo: wantAgent.WantAgentInfo = {
          wants: [
            {
              bundleName: String(bundleName),
              abilityName: String(abilityName)
            }
          ],
          operationType: wantAgent.OperationType.START_ABILITY,
          requestCode: 0,
          wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
        };
        wantAgent.getWantAgent(wantAgentInfo).then((wantAgentObj: WantAgent) => {
          if (this.sLocationClient != null) {
            this.sLocationClient.enableLocInBackground(wantAgentObj);
            this.callback(true)
          } else {
            this.callback(false)
          }
        });
      } else {
        this.callback(false)
      }
    } else {
      this.callback(false)
    }
  }

  seriesLoc() {
    this.init(this.sContext)
    if (this.sLocationClient) {
      this.setLocationListener()
      this.sLocationClient.start()
      this.callback(true)
    } else {
      this.callback(false)
    }
  }

  setLocationListener() {
    if (this.sListener == null) {
      this.sListener = new LocationListener(this.sLocationMethod, this.sChannel)
    }
    this.sLocationClient?.registerLocationListener(this.sListener)
  }

  setOption() {
    if (this.sCall && this.sLocationClient) {
      let option = new LocationClientOption()
      let coordType: object = this.sCall.argument('coordType')
      if (isNumber(coordType)) {
        if (Number(coordType) == 0) {
          option.setCoorType('gcj02')
        } else {
          option.setCoorType('bd09ll')
        }
      }
      let scanSpan: object = this.sCall.argument('scanspan')
      if (isNumber(scanSpan)) {
        option.setTimeInterval(Number(scanSpan))
      }
      let distanceFilter: object = this.sCall.argument('distanceFilter')
      if (isNumber(distanceFilter)) {
        option.setDistanceInterval(Number(distanceFilter))
      }
      let singleLocationTimeout: object = this.sCall.argument('singleLocationTimeout')
      if (isNumber(singleLocationTimeout)) {
        option.setSingleLocatingTimeout(Number(singleLocationTimeout))
      }
      let locationMode: object = this.sCall.argument('locationMode')
      if (isNumber(locationMode)) {
        if (Number(locationMode) == 0) {
          option.setLocationMode(LocationMode.High_Accuracy)
        } else if (Number(locationMode) == 1) {
          option.setLocationMode(LocationMode.Battery_Saving)
        } else {
          option.setLocationMode(LocationMode.Device_Sensors)
        }
      }
      let isNeedAddress: object = this.sCall.argument('isNeedAddress')
      if (isBoolean(isNeedAddress)) {
        option.setIsNeedAddress(Boolean(isNeedAddress))
      }
      let isNeedLocationPoiList: object = this.sCall.argument('isNeedLocationPoiList')
      if (isBoolean(isNeedLocationPoiList)) {
        option.setIsNeedLocationPoiList(Boolean(isNeedLocationPoiList))
      }
      let isNeedLocationDescribe: object = this.sCall.argument('isNeedLocationDescribe')
      if (isBoolean(isNeedLocationDescribe)) {
        option.setIsNeedLocationDescribe(Boolean(isNeedLocationDescribe))
      }
      this.sLocationClient.setLocOption(option)
      this.callback(true)
      return
    }
    this.callback(false)
  }

  singleLocation() {
    this.init(this.sContext)
    if (this.sLocationClient) {
      this.setLocationListener()
      this.sLocationClient.requestSingleLocation()
      this.callback(true)
    } else {
      this.callback(false)
    }
  }

  callback(data: boolean | string) {
    if (this.sResult) {
      this.sResult.success(new Map().set('result', data))
    }
  }

  clean() {
    if (this.sLocationClient) {
      if (this.sListener) {
        this.sLocationClient.unRegisterLocationListener(this.sListener)
      }
      this.sLocationClient.stop()
      this.sLocationClient = null
    }
  }
}