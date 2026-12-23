package util;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.TimeZone;

/**
 * S3-compatible object storage client using AWS SigV4 (zero extra JAR dependencies).
 * Configured via S3_BUCKET, S3_ENDPOINT, S3_REGION, S3_ACCESS_KEY, S3_SECRET_KEY, and optional S3_PUBLIC_BASE_URL.
 */
public class S3StorageService implements StorageService {

    private final String bucket;
    private final String endpoint;
    private final String region;
    private final String accessKey;
    private final String secretKey;
    private final String publicBaseUrl;

    public S3StorageService() {
        this.bucket = env("S3_BUCKET");
        this.endpoint = env("S3_ENDPOINT");
        this.region = envOrDefault("S3_REGION", "us-east-1");
        this.accessKey = env("S3_ACCESS_KEY");
        this.secretKey = env("S3_SECRET_KEY");
        this.publicBaseUrl = env("S3_PUBLIC_BASE_URL");

        if (isBlank(bucket) || isBlank(endpoint) || isBlank(accessKey) || isBlank(secretKey)) {
            throw new IllegalStateException(
                "Object storage is required in production. Set S3_BUCKET, S3_ENDPOINT, S3_ACCESS_KEY, and S3_SECRET_KEY (or STORAGE_PROVIDER=local for local dev).");
        }
    }

    @Override
    public String store(String folder, String filename, byte[] data, String contentType) throws IOException {
        if (filename == null || filename.contains("..") || filename.contains("/") || filename.contains("\\")) {
            throw new IllegalArgumentException("Invalid storage filename");
        }
        String cleanFolder = folder.replaceAll("^/+|/+$", "").replaceAll("[^a-zA-Z0-9_/-]", "");
        String objectKey = cleanFolder.isEmpty() ? filename : (cleanFolder + "/" + filename);
        String baseEndpoint = endpoint.endsWith("/") ? endpoint.substring(0, endpoint.length() - 1) : endpoint;
        String targetUrl = baseEndpoint + "/" + bucket + "/" + objectKey;

        URL url = new URL(targetUrl);
        String host = url.getHost() + (url.getPort() != -1 ? ":" + url.getPort() : "");
        String canonicalUri = url.getPath();

        Date now = new Date();
        SimpleDateFormat amzFmt = new SimpleDateFormat("yyyyMMdd'T'HHmmss'Z'", Locale.US);
        amzFmt.setTimeZone(TimeZone.getTimeZone("UTC"));
        SimpleDateFormat dateFmt = new SimpleDateFormat("yyyyMMdd", Locale.US);
        dateFmt.setTimeZone(TimeZone.getTimeZone("UTC"));

        String amzDate = amzFmt.format(now);
        String dateStamp = dateFmt.format(now);
        String payloadHash = sha256Hex(data);

        String canonicalHeaders = "host:" + host + "\n" +
                "x-amz-content-sha256:" + payloadHash + "\n" +
                "x-amz-date:" + amzDate + "\n";
        String signedHeaders = "host;x-amz-content-sha256;x-amz-date";
        String canonicalRequest = "PUT\n" + canonicalUri + "\n\n" + canonicalHeaders + "\n" + signedHeaders + "\n" + payloadHash;

        String credentialScope = dateStamp + "/" + region + "/s3/aws4_request";
        String stringToSign = "AWS4-HMAC-SHA256\n" + amzDate + "\n" + credentialScope + "\n" + sha256Hex(canonicalRequest.getBytes(StandardCharsets.UTF_8));

        byte[] signingKey = getSignatureKey(secretKey, dateStamp, region, "s3");
        String signature = bytesToHex(hmacSha256(signingKey, stringToSign));
        String authorization = "AWS4-HMAC-SHA256 Credential=" + accessKey + "/" + credentialScope +
                ", SignedHeaders=" + signedHeaders + ", Signature=" + signature;

        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("PUT");
        conn.setDoOutput(true);
        conn.setConnectTimeout(10_000);
        conn.setReadTimeout(20_000);
        conn.setRequestProperty("Host", host);
        conn.setRequestProperty("Content-Type", contentType != null ? contentType : "application/octet-stream");
        conn.setRequestProperty("x-amz-content-sha256", payloadHash);
        conn.setRequestProperty("x-amz-date", amzDate);
        conn.setRequestProperty("Authorization", authorization);
        conn.setFixedLengthStreamingMode(data.length);

        try (OutputStream os = conn.getOutputStream()) {
            os.write(data);
        }

        int status = conn.getResponseCode();
        if (status < 200 || status >= 300) {
            throw new IOException("Object storage upload failed with HTTP " + status);
        }

        if (!isBlank(publicBaseUrl)) {
            String pub = publicBaseUrl.endsWith("/") ? publicBaseUrl.substring(0, publicBaseUrl.length() - 1) : publicBaseUrl;
            return pub + "/" + objectKey;
        }
        return targetUrl;
    }

    private static String env(String k) {
        String v = System.getenv(k);
        return v != null ? v.trim() : null;
    }

    private static String envOrDefault(String k, String d) {
        String v = env(k);
        return isBlank(v) ? d : v;
    }

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    private static String sha256Hex(byte[] bytes) throws IOException {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            return bytesToHex(md.digest(bytes));
        } catch (Exception e) {
            throw new IOException("SHA-256 unavailable", e);
        }
    }

    private static byte[] hmacSha256(byte[] key, String data) throws IOException {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key, "HmacSHA256"));
            return mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
        } catch (Exception e) {
            throw new IOException("HmacSHA256 unavailable", e);
        }
    }

    private static byte[] getSignatureKey(String key, String dateStamp, String regionName, String serviceName) throws IOException {
        byte[] kSecret = ("AWS4" + key).getBytes(StandardCharsets.UTF_8);
        byte[] kDate = hmacSha256(kSecret, dateStamp);
        byte[] kRegion = hmacSha256(kDate, regionName);
        byte[] kService = hmacSha256(kRegion, serviceName);
        return hmacSha256(kService, "aws4_request");
    }

    private static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder(bytes.length * 2);
        for (byte b : bytes) {
            sb.append(String.format("%02x", b & 0xff));
        }
        return sb.toString();
    }
}
