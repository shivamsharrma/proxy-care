package com.proxycare.infrastructure.payout.razorpayx.gateway;

import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXContactRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXFundAccountRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.request.RazorpayXValidationRequest;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXContactResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXFundAccountResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationCollectionResponse;
import com.proxycare.infrastructure.payout.razorpayx.dto.response.RazorpayXValidationResponse;
import java.util.Optional;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.service.annotation.GetExchange;
import org.springframework.web.service.annotation.HttpExchange;
import org.springframework.web.service.annotation.PostExchange;

@HttpExchange(url = "/v1", accept = MediaType.APPLICATION_JSON_VALUE)
public interface RazorpayXClient {

    @PostExchange(url = "/contacts", contentType = MediaType.APPLICATION_JSON_VALUE)
    RazorpayXContactResponse createContact(@RequestBody RazorpayXContactRequest request);

    @PostExchange(url = "/fund_accounts", contentType = MediaType.APPLICATION_JSON_VALUE)
    RazorpayXFundAccountResponse createFundAccount(@RequestBody RazorpayXFundAccountRequest request);

    @PostExchange(url = "/fund_accounts/validations", contentType = MediaType.APPLICATION_JSON_VALUE)
    RazorpayXValidationResponse createValidation(@RequestBody RazorpayXValidationRequest request);

    @GetExchange("/fund_accounts/validations/{validationId}")
    RazorpayXValidationResponse fetchValidation(@PathVariable("validationId") String validationId);

    @GetExchange("/fund_accounts/validations")
    Optional<RazorpayXValidationCollectionResponse> listValidations(
            @RequestParam("account_number") String accountNumber,
            @RequestParam("count") int count,
            @RequestParam("skip") int skip);
}
