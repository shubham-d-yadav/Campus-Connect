package util;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.util.Iterator;

/**
 * ImageUtil provides intelligent image processing routines for event posters and flyers.
 * Automatically trims blank/white document borders (such as those from Word/Google Docs exports)
 * so that all posters fill cards and hero carousels edge-to-edge without letterboxing or white bars.
 */
public class ImageUtil {

    private static final int WHITE_THRESHOLD = 240;

    /**
     * Inspects the given image file for uniform solid white borders and crops them away
     * if detected, saving the result back to the file.
     *
     * @param file The image file to analyze and trim.
     * @return true if the image was trimmed and updated; false otherwise.
     */
    public static boolean autoTrimWhiteBorders(File file) {
        if (file == null || !file.exists() || !file.isFile() || file.length() == 0) {
            return false;
        }

        try {
            BufferedImage img = ImageIO.read(file);
            if (img == null) return false;

            int width = img.getWidth();
            int height = img.getHeight();
            if (width < 80 || height < 80) return false;

            // Check if outer edges are predominantly white
            int sampleMargin = Math.min(10, Math.min(width, height) / 10);
            int whiteCount = 0;
            int totalBorderSamples = 0;

            // Top margin sample
            for (int x = 0; x < width; x += 4) {
                for (int y = 0; y < sampleMargin; y++) {
                    int rgb = img.getRGB(x, y);
                    int r = (rgb >> 16) & 0xFF;
                    int g = (rgb >> 8) & 0xFF;
                    int b = rgb & 0xFF;
                    if (r >= WHITE_THRESHOLD && g >= WHITE_THRESHOLD && b >= WHITE_THRESHOLD) {
                        whiteCount++;
                    }
                    totalBorderSamples++;
                }
            }

            // Left margin sample
            for (int y = 0; y < height; y += 4) {
                for (int x = 0; x < sampleMargin; x++) {
                    int rgb = img.getRGB(x, y);
                    int r = (rgb >> 16) & 0xFF;
                    int g = (rgb >> 8) & 0xFF;
                    int b = rgb & 0xFF;
                    if (r >= WHITE_THRESHOLD && g >= WHITE_THRESHOLD && b >= WHITE_THRESHOLD) {
                        whiteCount++;
                    }
                    totalBorderSamples++;
                }
            }

            // Only trim if outer borders are >= 70% white
            if (totalBorderSamples == 0 || ((double) whiteCount / totalBorderSamples) < 0.70) {
                return false;
            }

            // Find non-white content bounds (ignore rows/cols with <= 10 non-white pixels to filter noise)
            int top = 0;
            for (int y = 0; y < height / 2; y++) {
                int nonWhiteInRow = 0;
                for (int x = 0; x < width; x += 2) {
                    int rgb = img.getRGB(x, y);
                    int r = (rgb >> 16) & 0xFF;
                    int g = (rgb >> 8) & 0xFF;
                    int b = rgb & 0xFF;
                    if (r < WHITE_THRESHOLD || g < WHITE_THRESHOLD || b < WHITE_THRESHOLD) {
                        nonWhiteInRow++;
                    }
                }
                if (nonWhiteInRow > 10) {
                    top = Math.max(0, y - 2);
                    break;
                }
            }

            int bottom = height;
            for (int y = height - 1; y > height / 2; y--) {
                int nonWhiteInRow = 0;
                for (int x = 0; x < width; x += 2) {
                    int rgb = img.getRGB(x, y);
                    int r = (rgb >> 16) & 0xFF;
                    int g = (rgb >> 8) & 0xFF;
                    int b = rgb & 0xFF;
                    if (r < WHITE_THRESHOLD || g < WHITE_THRESHOLD || b < WHITE_THRESHOLD) {
                        nonWhiteInRow++;
                    }
                }
                if (nonWhiteInRow > 10) {
                    bottom = Math.min(height, y + 2);
                    break;
                }
            }

            int left = 0;
            for (int x = 0; x < width / 2; x++) {
                int nonWhiteInCol = 0;
                for (int y = 0; y < height; y += 2) {
                    int rgb = img.getRGB(x, y);
                    int r = (rgb >> 16) & 0xFF;
                    int g = (rgb >> 8) & 0xFF;
                    int b = rgb & 0xFF;
                    if (r < WHITE_THRESHOLD || g < WHITE_THRESHOLD || b < WHITE_THRESHOLD) {
                        nonWhiteInCol++;
                    }
                }
                if (nonWhiteInCol > 10) {
                    left = Math.max(0, x - 2);
                    break;
                }
            }

            int right = width;
            for (int x = width - 1; x > width / 2; x--) {
                int nonWhiteInCol = 0;
                for (int y = 0; y < height; y += 2) {
                    int rgb = img.getRGB(x, y);
                    int r = (rgb >> 16) & 0xFF;
                    int g = (rgb >> 8) & 0xFF;
                    int b = rgb & 0xFF;
                    if (r < WHITE_THRESHOLD || g < WHITE_THRESHOLD || b < WHITE_THRESHOLD) {
                        nonWhiteInCol++;
                    }
                }
                if (nonWhiteInCol > 10) {
                    right = Math.min(width, x + 2);
                    break;
                }
            }

            // Trim if there is meaningful padding (>15px) on any border
            if (left > 15 || top > 15 || (width - right) > 15 || (height - bottom) > 15) {
                int newW = right - left;
                int newH = bottom - top;
                if (newW >= 80 && newH >= 80) {
                    BufferedImage trimmed = img.getSubimage(left, top, newW, newH);
                    BufferedImage rgbImg = new BufferedImage(newW, newH, BufferedImage.TYPE_INT_RGB);
                    Graphics2D g2 = rgbImg.createGraphics();
                    g2.drawImage(trimmed, 0, 0, null);
                    g2.dispose();

                    String name = file.getName().toLowerCase();
                    String ext = name.contains(".") ? name.substring(name.lastIndexOf(".") + 1) : "jpg";
                    if ("png".equals(ext)) {
                        ImageIO.write(trimmed, "png", file);
                    } else {
                        ImageIO.write(rgbImg, "jpg", file);
                    }
                    return true;
                }
            }
        } catch (Exception ignored) {
            // Gracefully ignore and keep original if any unexpected format error occurs
        }
        return false;
    }

    public static final class ValidatedImage {
        public final byte[] bytes;
        public final String extension;
        public final String contentType;

        public ValidatedImage(byte[] bytes, String extension, String contentType) {
            this.bytes = bytes;
            this.extension = extension;
            this.contentType = contentType;
        }
    }

    /**
     * Validates image magic bytes with ImageIO before saving, rejects SVG/non-raster/corrupt files,
     * bounds dimensions, and re-encodes into a fresh BufferedImage to strip metadata and embedded payloads.
     */
    public static ValidatedImage validateAndReencodeImage(InputStream in, long maxBytes, int maxWidth, int maxHeight) throws IOException {
        if (in == null) {
            throw new IllegalArgumentException("Missing image stream");
        }
        ByteArrayOutputStream rawBuf = new ByteArrayOutputStream();
        byte[] chunk = new byte[8192];
        long total = 0;
        int n;
        while ((n = in.read(chunk)) != -1) {
            total += n;
            if (total > maxBytes) {
                throw new IllegalArgumentException("Image exceeds maximum allowed size of " + (maxBytes / (1024 * 1024)) + " MB.");
            }
            rawBuf.write(chunk, 0, n);
        }
        byte[] raw = rawBuf.toByteArray();
        if (raw.length == 0) {
            throw new IllegalArgumentException("Empty image upload.");
        }

        String detectedFormat;
        BufferedImage decoded;
        try (ImageInputStream iis = ImageIO.createImageInputStream(new ByteArrayInputStream(raw))) {
            if (iis == null) {
                throw new IllegalArgumentException("Unsupported or invalid image file.");
            }
            Iterator<ImageReader> readers = ImageIO.getImageReaders(iis);
            if (!readers.hasNext()) {
                throw new IllegalArgumentException("File magic bytes do not match a supported raster image (JPEG, PNG, GIF, BMP).");
            }
            ImageReader reader = readers.next();
            try {
                detectedFormat = reader.getFormatName().toLowerCase(java.util.Locale.ROOT);
                if (!("jpeg".equals(detectedFormat) || "jpg".equals(detectedFormat)
                        || "png".equals(detectedFormat) || "gif".equals(detectedFormat)
                        || "bmp".equals(detectedFormat))) {
                    throw new IllegalArgumentException("Unsupported image format: " + detectedFormat);
                }
                reader.setInput(iis, true, true);
                int w = reader.getWidth(0);
                int h = reader.getHeight(0);
                if (w <= 0 || h <= 0 || w > 6000 || h > 6000 || (long) w * h > 25_000_000L) {
                    throw new IllegalArgumentException("Image dimensions out of allowed bounds.");
                }
                decoded = reader.read(0);
            } finally {
                reader.dispose();
            }
        }

        if (decoded == null) {
            throw new IllegalArgumentException("Unable to decode image content.");
        }

        int targetW = decoded.getWidth();
        int targetH = decoded.getHeight();
        if (targetW > maxWidth || targetH > maxHeight) {
            double scale = Math.min((double) maxWidth / targetW, (double) maxHeight / targetH);
            targetW = Math.max(1, (int) Math.round(targetW * scale));
            targetH = Math.max(1, (int) Math.round(targetH * scale));
        }

        boolean keepPng = "png".equals(detectedFormat) && decoded.getColorModel().hasAlpha();
        String outFormat = keepPng ? "png" : "jpg";
        int imgType = keepPng ? BufferedImage.TYPE_INT_ARGB : BufferedImage.TYPE_INT_RGB;

        BufferedImage clean = new BufferedImage(targetW, targetH, imgType);
        Graphics2D g = clean.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
        if (!keepPng) {
            g.setColor(java.awt.Color.WHITE);
            g.fillRect(0, 0, targetW, targetH);
        }
        g.drawImage(decoded, 0, 0, targetW, targetH, null);
        g.dispose();

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        if (!ImageIO.write(clean, outFormat, out)) {
            throw new IOException("Failed to re-encode image.");
        }

        String ext = "." + outFormat;
        String contentType = "png".equals(outFormat) ? "image/png" : "image/jpeg";
        return new ValidatedImage(out.toByteArray(), ext, contentType);
    }
}
