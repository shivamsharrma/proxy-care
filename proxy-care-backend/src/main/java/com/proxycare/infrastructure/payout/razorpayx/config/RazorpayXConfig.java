package com.proxycare.infrastructure.payout.razorpayx.config;

import com.proxycare.common.exception.ErrorCode;
import com.proxycare.infrastructure.payout.NameMatchPolicy;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXException;
import com.proxycare.infrastructure.payout.razorpayx.exception.RazorpayXRequestRejectedException;
import com.proxycare.infrastructure.payout.razorpayx.gateway.RazorpayXClient;
import java.net.http.HttpClient;
import org.aopalliance.intercept.MethodInterceptor;
import org.aopalliance.intercept.MethodInvocation;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.support.RestClientAdapter;
import org.springframework.web.service.invoker.HttpServiceProxyFactory;

@Configuration(proxyBeanMethods = false)
public class RazorpayXConfig {

    @Bean
    NameMatchPolicy nameMatchPolicy(RazorpayXProperties razorpayXProperties) {
        return new NameMatchPolicy(razorpayXProperties.nameMatchThreshold());
    }

    @Bean
    RazorpayXClient razorpayXClient(RazorpayXProperties properties) {
        HttpClient httpClient = HttpClient.newBuilder().connectTimeout(properties.connectTimeout()).build();
        JdkClientHttpRequestFactory requestFactory = new JdkClientHttpRequestFactory(httpClient);
        requestFactory.setReadTimeout(properties.readTimeout());
        RestClient restClient = RestClient.builder()
                .baseUrl(properties.baseUrl())
                .requestFactory(requestFactory)
                .defaultHeaders(headers -> headers.setBasicAuth(properties.keyId(), properties.keySecret()))
                .build();
        return HttpServiceProxyFactory.builderFor(RestClientAdapter.create(restClient))
                .proxyFactoryCustomizer((proxy, type) ->
                        proxy.addAdvice(0, (MethodInterceptor) RazorpayXConfig::handleResponse))
                .build()
                .createClient(RazorpayXClient.class);
    }

    private static Object handleResponse(MethodInvocation invocation) throws Throwable {
        try {
            Object response = invocation.proceed();
            if (response == null) {
                throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR);
            }
            return response;
        } catch (ResourceAccessException exception) {
            throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_UNAVAILABLE, exception);
        } catch (HttpClientErrorException httpClientErrorException) {
            if (isRetryableClientError(httpClientErrorException.getStatusCode())) {
                throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR, httpClientErrorException);
            }
            throw new RazorpayXRequestRejectedException(httpClientErrorException);
        } catch (RestClientException exception) {
            throw new RazorpayXException(ErrorCode.EXTERNAL_SERVICE_ERROR, exception);
        }
    }

    // Rate limiting and request timeouts are 4xx too, but a later try can succeed.
    private static boolean isRetryableClientError(HttpStatusCode httpStatusCode) {
        return httpStatusCode.isSameCodeAs(HttpStatus.TOO_MANY_REQUESTS)
                || httpStatusCode.isSameCodeAs(HttpStatus.REQUEST_TIMEOUT);
    }
}
