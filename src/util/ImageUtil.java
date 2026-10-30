package util;

import javax.imageio.ImageIO;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;
import java.io.File;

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
}
