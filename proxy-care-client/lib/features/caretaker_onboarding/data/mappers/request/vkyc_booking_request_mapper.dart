import 'package:proxy_care_client/core/formatting/date_time_rules.dart';
import 'package:proxy_care_client/features/caretaker_onboarding/data/dto/request/vkyc_booking_request.dart';

extension CallAtRequestMapper on DateTime {
  VkycBookingRequest toVkycBookingRequest() => VkycBookingRequest(vkycSlotAt: ApiDateTime.formatInstant(this));
}
