package org.eclipse.jgit.util;

import java.io.ByteArrayOutputStream;
import java.io.FilterInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

/** Java stream operations unavailable on Android API 30–32. */
public final class AndroidStreams {
    private static final int LIMIT = 128 * 1024 * 1024;
    private AndroidStreams() {}

    public static int read(InputStream input, byte[] buffer, int offset, int length) throws IOException {
        checkRange(offset, length, buffer.length);
        int consumed = 0;
        while (consumed < length) {
            int count = input.read(buffer, offset + consumed, length - consumed);
            if (count < 0) break;
            if (count == 0) {
                int next = input.read();
                if (next < 0) break;
                buffer[offset + consumed++] = (byte) next;
            } else consumed += count;
        }
        return consumed;
    }

    public static void checkRange(int offset, int length, int size) {
        if (offset < 0 || length < 0 || length > size - offset) throw new IndexOutOfBoundsException();
    }

    public static byte[] read(InputStream input, int length) throws IOException {
        if (length < 0) throw new IllegalArgumentException("Negative read length");
        byte[] buffer = new byte[Math.min(length, 8192)];
        ByteArrayOutputStream output = new ByteArrayOutputStream(buffer.length);
        int remaining = length;
        while (remaining > 0) {
            int count = read(input, buffer, 0, Math.min(buffer.length, remaining));
            if (count == 0) break;
            if ((long) output.size() + count > LIMIT) throw new IOException("Git object exceeds the Android stream limit");
            output.write(buffer, 0, count);
            remaining -= count;
        }
        return output.toByteArray();
    }

    public static long transfer(InputStream input, OutputStream output) throws IOException {
        byte[] buffer = new byte[16384];
        long total = 0;
        int count;
        while ((count = read(input, buffer, 0, buffer.length)) > 0) {
            output.write(buffer, 0, count);
            total += count;
        }
        return total;
    }

    public static InputStream bounded(InputStream input) {
        return new FilterInputStream(input) {
            private long remaining = LIMIT;
            private void requireRoom() throws IOException {
                if (remaining == 0) throw new IOException("Git pack exceeds 128 MiB");
            }
            @Override public int read() throws IOException {
                requireRoom();
                int value = in.read();
                if (value >= 0) remaining--;
                return value;
            }
            @Override public int read(byte[] buffer, int offset, int length) throws IOException {
                if (length == 0) return 0;
                requireRoom();
                int count = in.read(buffer, offset, (int)Math.min(length, remaining));
                if (count > 0) remaining -= count;
                return count;
            }
            @Override public long skip(long count) throws IOException {
                if (count <= 0) return 0;
                requireRoom();
                long used = in.skip(Math.min(count, remaining));
                remaining -= used;
                return used;
            }
            @Override public boolean markSupported() { return false; }
        };
    }

    public static String strip(String value) {
        int start = 0, end = value.length();
        while (start < end && Character.isWhitespace(value.codePointAt(start))) {
            start += Character.charCount(value.codePointAt(start));
        }
        while (end > start && Character.isWhitespace(value.codePointBefore(end))) {
            end -= Character.charCount(value.codePointBefore(end));
        }
        return value.substring(start, end);
    }
}
