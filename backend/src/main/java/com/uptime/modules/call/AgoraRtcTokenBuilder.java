package com.uptime.modules.call;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.ByteArrayOutputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.TreeMap;
import java.util.zip.CRC32;

/**
 * Pure-Java Agora AccessToken (version 006) RTC token builder using HmacSHA256 + CRC32.
 * Requires zero external Maven dependencies and produces tokens compatible with Agora Web/Mobile RTC SDKs.
 */
public final class AgoraRtcTokenBuilder {

    private static final String VERSION = "006";
    private static final short PRIVILEGE_JOIN_CHANNEL = 1;
    private static final short PRIVILEGE_PUBLISH_AUDIO = 2;
    private static final short PRIVILEGE_PUBLISH_VIDEO = 3;
    private static final short PRIVILEGE_PUBLISH_DATA = 4;
    private static final SecureRandom RANDOM = new SecureRandom();

    private AgoraRtcTokenBuilder() {}

    public static String buildTokenWithUid(
            String appId,
            String appCertificate,
            String channelName,
            int uid,
            int privilegeExpiredTs) {
        if (appId == null || appId.isBlank() || appCertificate == null || appCertificate.isBlank()) {
            return "";
        }
        String account = uid == 0 ? "" : String.valueOf(uid);
        int salt = RANDOM.nextInt(Integer.MAX_VALUE - 1) + 1;
        int ts = (int) (System.currentTimeMillis() / 1000L) + 24 * 3600;

        TreeMap<Short, Integer> privileges = new TreeMap<>();
        privileges.put(PRIVILEGE_JOIN_CHANNEL, privilegeExpiredTs);
        privileges.put(PRIVILEGE_PUBLISH_AUDIO, privilegeExpiredTs);
        privileges.put(PRIVILEGE_PUBLISH_VIDEO, privilegeExpiredTs);
        privileges.put(PRIVILEGE_PUBLISH_DATA, privilegeExpiredTs);

        try {
            byte[] message = packMessage(salt, ts, privileges);
            byte[] valToSign = concat(
                    appId.getBytes(StandardCharsets.UTF_8),
                    channelName.getBytes(StandardCharsets.UTF_8),
                    account.getBytes(StandardCharsets.UTF_8),
                    message
            );
            byte[] signature = hmacSha256(appCertificate.getBytes(StandardCharsets.UTF_8), valToSign);
            int crcChannel = crc32(channelName.getBytes(StandardCharsets.UTF_8));
            int crcUid = crc32(account.getBytes(StandardCharsets.UTF_8));

            byte[] content = packContent(signature, crcChannel, crcUid, message);
            return VERSION + appId + Base64.getEncoder().encodeToString(content);
        } catch (Exception ex) {
            throw new IllegalStateException("Failed to generate Agora RTC token", ex);
        }
    }

    private static byte[] packMessage(int salt, int ts, TreeMap<Short, Integer> privileges) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        writeIntLE(out, salt);
        writeIntLE(out, ts);
        writeShortLE(out, (short) privileges.size());
        for (var entry : privileges.entrySet()) {
            writeShortLE(out, entry.getKey());
            writeIntLE(out, entry.getValue());
        }
        return out.toByteArray();
    }

    private static byte[] packContent(byte[] sig, int crcChannel, int crcUid, byte[] msg) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        writeBytesLE(out, sig);
        writeIntLE(out, crcChannel);
        writeIntLE(out, crcUid);
        writeBytesLE(out, msg);
        return out.toByteArray();
    }

    private static void writeShortLE(ByteArrayOutputStream out, short v) throws IOException {
        ByteBuffer buf = ByteBuffer.allocate(2).order(ByteOrder.LITTLE_ENDIAN).putShort(v);
        out.write(buf.array());
    }

    private static void writeIntLE(ByteArrayOutputStream out, int v) throws IOException {
        ByteBuffer buf = ByteBuffer.allocate(4).order(ByteOrder.LITTLE_ENDIAN).putInt(v);
        out.write(buf.array());
    }

    private static void writeBytesLE(ByteArrayOutputStream out, byte[] data) throws IOException {
        writeShortLE(out, (short) data.length);
        out.write(data);
    }

    private static byte[] concat(byte[]... arrays) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        try (DataOutputStream dos = new DataOutputStream(out)) {
            for (byte[] a : arrays) {
                dos.write(a);
            }
        }
        return out.toByteArray();
    }

    private static byte[] hmacSha256(byte[] key, byte[] message) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(key, "HmacSHA256"));
        return mac.doFinal(message);
    }

    private static int crc32(byte[] data) {
        CRC32 crc = new CRC32();
        crc.update(data);
        return (int) crc.getValue();
    }
}
