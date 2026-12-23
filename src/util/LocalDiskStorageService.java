package util;

import javax.servlet.ServletContext;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;

/**
 * Development-only local disk storage implementation.
 */
public class LocalDiskStorageService implements StorageService {

    private final ServletContext servletContext;

    public LocalDiskStorageService(ServletContext servletContext) {
        this.servletContext = servletContext;
    }

    @Override
    public String store(String folder, String filename, byte[] data, String contentType) throws IOException {
        if (filename == null || filename.contains("..") || filename.contains("/") || filename.contains("\\")) {
            throw new IllegalArgumentException("Invalid storage filename");
        }
        String cleanFolder = folder.replaceAll("[^a-zA-Z0-9_/-]", "");

        if (servletContext != null) {
            String liveDir = servletContext.getRealPath("/" + cleanFolder);
            if (liveDir != null) {
                File dir = new File(liveDir);
                if (!dir.exists() && !dir.mkdirs()) {
                    throw new IOException("Unable to create upload directory: " + liveDir);
                }
                Files.write(new File(dir, filename).toPath(), data);
            }
        }

        String devPath = System.getProperty("user.dir") + File.separator + "WebContent" + File.separator
                + cleanFolder.replace("/", File.separator);
        File devDir = new File(devPath);
        if (devDir.exists() && devDir.isDirectory()) {
            Files.write(new File(devDir, filename).toPath(), data);
        }

        return filename;
    }
}
