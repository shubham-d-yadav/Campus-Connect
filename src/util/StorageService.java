package util;

import java.io.IOException;

/**
 * Abstraction for storing uploaded media (avatars, event posters).
 * Uses LocalDiskStorageService in development and S3-compatible object storage in production.
 */
public interface StorageService {
    /**
     * Stores validated, re-encoded image bytes and returns the stored filename or URL.
     */
    String store(String folder, String filename, byte[] data, String contentType) throws IOException;
}
