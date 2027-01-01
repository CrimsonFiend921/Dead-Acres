package com.crimsonfiend.deadacres.photos;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.OutputStream;

/**
 * Puts a picture of the farm in the phone's gallery, and offers to share it.
 * From Android 10 on this needs no permission. Before that it does nothing.
 */
public class Photo {
    /** Copies the PNG file to the gallery. Returns its address there, or "" if that failed. */
    public static String save(Context context, String path, String name) {
        if (Build.VERSION.SDK_INT < 29) {
            return "";
        }
        ContentResolver resolver = context.getContentResolver();
        Uri place = null;
        try {
            ContentValues values = new ContentValues();
            values.put(MediaStore.MediaColumns.DISPLAY_NAME, name);
            values.put(MediaStore.MediaColumns.MIME_TYPE, "image/png");
            values.put(MediaStore.MediaColumns.RELATIVE_PATH, "Pictures/Dead Acres");
            values.put(MediaStore.MediaColumns.IS_PENDING, 1);
            place = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values);
            if (place == null) {
                return "";
            }
            try (InputStream in = new FileInputStream(path);
                    OutputStream out = resolver.openOutputStream(place)) {
                byte[] part = new byte[65536];
                int length;
                while ((length = in.read(part)) > 0) {
                    out.write(part, 0, length);
                }
            }
            values.clear();
            values.put(MediaStore.MediaColumns.IS_PENDING, 0);
            resolver.update(place, values, null, null);
            return place.toString();
        } catch (Exception problem) {
            if (place != null) {
                resolver.delete(place, null, null);
            }
            return "";
        }
    }

    /** Lets the player pick an app to send the picture with. */
    public static boolean share(Context context, String address, String title) {
        try {
            Intent send = new Intent(Intent.ACTION_SEND);
            send.setType("image/png");
            send.putExtra(Intent.EXTRA_STREAM, Uri.parse(address));
            send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            send.setClipData(android.content.ClipData.newRawUri("", Uri.parse(address)));
            Intent choose = Intent.createChooser(send, title);
            choose.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_GRANT_READ_URI_PERMISSION);
            context.startActivity(choose);
            return true;
        } catch (Exception problem) {
            return false;
        }
    }
}
