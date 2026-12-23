package util;

import javax.servlet.ServletContext;

/**
 * Selects LocalDiskStorageService in development or S3StorageService in production.
 */
public final class StorageFactory {

    private StorageFactory() {}

    public static StorageService get(ServletContext servletContext) {
        String provider = System.getenv("STORAGE_PROVIDER");
        if (provider != null && provider.trim().equalsIgnoreCase("s3")) {
            return new S3StorageService();
        }
        if (provider != null && provider.trim().equalsIgnoreCase("local")) {
            return new LocalDiskStorageService(servletContext);
        }
        if (DBConnection.isStrictProduction()) {
            return new S3StorageService();
        }
        return new LocalDiskStorageService(servletContext);
    }
}
