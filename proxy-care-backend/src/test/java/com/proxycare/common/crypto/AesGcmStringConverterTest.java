package com.proxycare.common.crypto;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Base64;
import org.junit.jupiter.api.Test;

/** The AES-256-GCM column converter for the bank account number: plain JUnit, keys built in the test. */
class AesGcmStringConverterTest {

    private static final String ACCOUNT_NUMBER = "50100123456789";
    // Clearly fake keys: base64 of 32 ASCII bytes each.
    private static final String KEY = base64Of("test-only-bank-account-key-32b!!");
    private static final String OTHER_KEY = base64Of("another-test-only-key-32-bytes!!");
    private static final String SHORT_KEY = base64Of("only-16-bytes-ok");
    private static final String NOT_BASE64_KEY = "not*base64*key";

    private final AesGcmStringConverter aesGcmStringConverter = converterWith(KEY);

    @Test
    void aValueRoundTrips() {
        String storedValue = aesGcmStringConverter.convertToDatabaseColumn(ACCOUNT_NUMBER);

        assertThat(storedValue).doesNotContain(ACCOUNT_NUMBER);
        assertThat(aesGcmStringConverter.convertToEntityAttribute(storedValue)).isEqualTo(ACCOUNT_NUMBER);
    }

    @Test
    void theSameValueIsEncryptedWithAFreshIvEachTime() {
        String firstStoredValue = aesGcmStringConverter.convertToDatabaseColumn(ACCOUNT_NUMBER);
        String secondStoredValue = aesGcmStringConverter.convertToDatabaseColumn(ACCOUNT_NUMBER);

        assertThat(firstStoredValue).isNotEqualTo(secondStoredValue);
        assertThat(ivOf(firstStoredValue)).isNotEqualTo(ivOf(secondStoredValue));
        assertThat(aesGcmStringConverter.convertToEntityAttribute(secondStoredValue)).isEqualTo(ACCOUNT_NUMBER);
    }

    @Test
    void aTamperedValueFailsToDecryptWithoutEchoingIt() {
        byte[] storedBytes = Base64.getDecoder().decode(aesGcmStringConverter.convertToDatabaseColumn(ACCOUNT_NUMBER));
        storedBytes[storedBytes.length - 1] ^= 0x01;
        String tamperedValue = Base64.getEncoder().encodeToString(storedBytes);

        assertThatThrownBy(() -> aesGcmStringConverter.convertToEntityAttribute(tamperedValue))
                .isInstanceOf(IllegalStateException.class)
                .hasMessage("Could not decrypt a column value")
                .hasMessageNotContaining(tamperedValue);
    }

    @Test
    void aValueEncryptedWithAnotherKeyFailsToDecrypt() {
        String storedValue = converterWith(OTHER_KEY).convertToDatabaseColumn(ACCOUNT_NUMBER);

        assertThatThrownBy(() -> aesGcmStringConverter.convertToEntityAttribute(storedValue))
                .isInstanceOf(IllegalStateException.class)
                .hasMessage("Could not decrypt a column value");
    }

    @Test
    void aStoredValueThatIsNotBase64FailsToDecrypt() {
        assertThatThrownBy(() -> aesGcmStringConverter.convertToEntityAttribute("not*base64"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessage("Could not decrypt a column value");
    }

    @Test
    void aKeyOfTheWrongLengthFailsWithoutEchoingIt() {
        assertThatThrownBy(() -> converterWith(SHORT_KEY))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("32-byte key")
                .hasMessageNotContaining(SHORT_KEY)
                .hasNoCause();
    }

    @Test
    void aKeyThatIsNotBase64FailsWithoutEchoingIt() {
        assertThatThrownBy(() -> converterWith(NOT_BASE64_KEY))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("32-byte key")
                .hasMessageNotContaining(NOT_BASE64_KEY)
                .hasNoCause();
    }

    @Test
    void nullStaysNullBothWays() {
        assertThat(aesGcmStringConverter.convertToDatabaseColumn(null)).isNull();
        assertThat(aesGcmStringConverter.convertToEntityAttribute(null)).isNull();
    }

    private static AesGcmStringConverter converterWith(String base64Key) {
        return new AesGcmStringConverter(new CryptoProperties(base64Key));
    }

    // The stored value is base64(iv || ciphertext || tag) with a 12-byte IV.
    private static byte[] ivOf(String storedValue) {
        return Arrays.copyOf(Base64.getDecoder().decode(storedValue), 12);
    }

    private static String base64Of(String keyText) {
        return Base64.getEncoder().encodeToString(keyText.getBytes(StandardCharsets.US_ASCII));
    }
}
