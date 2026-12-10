import 'package:json_annotation/json_annotation.dart';

part '../../../../../generated/features/caretaker_onboarding/data/dto/request/vkyc_booking_request.g.dart';

/// `PUT /caretakers/me/vkyc-booking`.
@JsonSerializable(createFactory: false)
final class VkycBookingRequest {
  const VkycBookingRequest({required this.vkycSlotAt});

  /// ISO-8601 with offset.
  final String vkycSlotAt;

  Map<String, dynamic> toJson() => _$VkycBookingRequestToJson(this);
}
