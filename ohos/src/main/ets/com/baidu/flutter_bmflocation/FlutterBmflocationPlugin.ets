import { LocationClient } from '@bdmap/locsdk';
import {
  AbilityAware,
  AbilityPluginBinding,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import { LOCATION_CHANNEL, MethodConstant } from './Constant';
import { isBoolean, isString } from './util/NativeDataConvert';
import { common } from '@kit.AbilityKit';
import { LocationHandler } from './LocationHandler';

/** FlutterBmflocationPlugin **/
export default class FlutterBmflocationPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private sChannel: MethodChannel | null = null;
  private sContext: common.Context | null = null
  private sPluginBinding: AbilityPluginBinding | null = null;
  private sLocationHandler: LocationHandler | null = null

  constructor() {
  }

  onDetachedFromAbility(): void {
    this.sPluginBinding = null
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.sPluginBinding = binding;
  }

  getUniqueClassName(): string {
    return "FlutterBmflocationPlugin"
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.sContext = binding.getApplicationContext()
    this.sChannel = new MethodChannel(binding.getBinaryMessenger(), LOCATION_CHANNEL);
    this.sChannel.setMethodCallHandler(this)
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    if (this.sLocationHandler) {
      this.sLocationHandler.clean()
      this.sLocationHandler = null
    }
    if (this.sChannel != null) {
      this.sChannel.setMethodCallHandler(null)
    }
    this.sChannel = null
    this.sContext = null
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    if (call.method == MethodConstant.LOCATION_SET_AGREE_PRIVACY) {
      if (isBoolean(call.args)) {
        LocationClient.setAgreePrivacy(Boolean(call.args))
        if (Boolean(call.args)) {
          if (this.sLocationHandler == null && this.sPluginBinding) {
            this.sLocationHandler = new LocationHandler(this.sChannel, this.sPluginBinding.getAbility().context)
          }
        }
        this.result(result, true)
      } else {
        this.result(result, false)
      }
    } else if (call.method == MethodConstant.LOCATION_SET_AK) {
      if (isString(call.args) && this.sContext != null) {
        LocationClient.checkAuthKey(String(call.args), this.sContext, (result: string) => {
          this.sChannel?.invokeMethod(MethodConstant.LOCATION_SET_AK, new Map().set('result', result))
          // LogUtil.debug(`鉴权结果:${result}`)
        })
        this.result(result, true)
      } else {
        this.result(result, false)
      }
    } else {
      this.sLocationHandler?.handleMethod(call, result)
    }
  }

  result(result: MethodResult, data: boolean | string) {
    if (result) {
      result.success(new Map().set('result', data))
    }
  }

  /**
   * 获取appIdentifier
   */
  // getBundleAppIdentifier(): void {
  //   let bundleFlags: number = bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_SIGNATURE_INFO;
  //   try {
  //     bundleManager.getBundleInfoForSelf(bundleFlags).then((data) => {
  //       //获取appIdentifier
  //       let appIdentifier = data.signatureInfo.appIdentifier;
  //       LogUtil.debug('getBundleAppIdentifier successfully. Data: ' + appIdentifier);
  //     })
  //   } catch (error) {
  //     LogUtil.debug('getBundleAppIdentifier failed:' + error.message);
  //   }
  // }
}