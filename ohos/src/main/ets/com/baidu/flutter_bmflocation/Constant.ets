export type AnyValue = string | boolean | number | object | null | undefined

export const LOCATION_CHANNEL = 'flutter_bmflocation'

export class MethodConstant {
  static LOCATION_SET_AGREE_PRIVACY = LOCATION_CHANNEL + '/setAgreePrivacy';
  static LOCATION_SET_AK = LOCATION_CHANNEL + '/setAK';
  static LOCATION_SET_OPTIONS = LOCATION_CHANNEL + '/setOptions';
  static LOCATION_SINGLE_LOC = LOCATION_CHANNEL + '/singleLocation';
  static LOCATION_SERIES_LOC = LOCATION_CHANNEL + '/seriesLocation';
  static LOCATION_STOP_LOC = LOCATION_CHANNEL + '/stopLocation';
  static LOCATION_DISABLE_BACKGROUND = LOCATION_CHANNEL + '/setDisableLocInForeground';
  static LOCATION_ENABLE_BACKGROUND = LOCATION_CHANNEL + '/setEnableLocInForeground';

}