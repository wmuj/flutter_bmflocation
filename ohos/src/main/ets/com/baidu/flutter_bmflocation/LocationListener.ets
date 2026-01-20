import { BDLocation, BDLocationListener } from '@bdmap/locsdk';
import { MethodChannel } from '@ohos/flutter_ohos';
import LogUtil from './util/LogUtil';
import { NativeDataConvert } from './util/NativeDataConvert';

export class LocationListener extends BDLocationListener {
  private channel: MethodChannel | null = null;
  private method: string = ''

  constructor(method: string, channel: MethodChannel | null) {
    super()
    this.channel = channel
    this.method = method
  }

  callbackMethod(data: object | null) {
    if (this.method) {
      if (this.channel) {
        this.channel.invokeMethod(this.method, new Map().set('result', data))
      } else {
        LogUtil.error('callback exception,channel is null')
      }
    } else {
      LogUtil.error('callback exception,method is null')
    }

  }

  onReceiveLocation(bdLocation: BDLocation) {
    if (bdLocation) {
      this.callbackMethod(NativeDataConvert.locationToMap(bdLocation))
    } else {
      this.callbackMethod(null)
    }
  }
}