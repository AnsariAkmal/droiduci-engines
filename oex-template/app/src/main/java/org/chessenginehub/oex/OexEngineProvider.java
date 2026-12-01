package org.chessenginehub.oex;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.content.res.AssetFileDescriptor;
import android.database.Cursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;

import java.io.File;
import java.io.FileNotFoundException;

public class OexEngineProvider extends ContentProvider {

    @Override
    public boolean onCreate() {
        return true;
    }

    @Override
    public ParcelFileDescriptor openFile(Uri uri, String mode) throws FileNotFoundException {
        File engineFile = resolveEngineFile(uri);
        return ParcelFileDescriptor.open(engineFile, ParcelFileDescriptor.MODE_READ_ONLY);
    }

    @Override
    public AssetFileDescriptor openAssetFile(Uri uri, String mode) throws FileNotFoundException {
        return new AssetFileDescriptor(openFile(uri, mode), 0, AssetFileDescriptor.UNKNOWN_LENGTH);
    }

    private File resolveEngineFile(Uri uri) throws FileNotFoundException {
        if (getContext() == null || uri == null) {
            throw new FileNotFoundException("Invalid context or URI");
        }
        String fileName = uri.getLastPathSegment();
        if (fileName == null || fileName.contains("/") || fileName.contains("..")) {
            throw new FileNotFoundException("Invalid engine filename");
        }
        File nativeDir = new File(getContext().getApplicationInfo().nativeLibraryDir);
        File file = new File(nativeDir, fileName);
        if (!file.exists()) {
            throw new FileNotFoundException("Binary not found: " + file.getAbsolutePath());
        }
        return file;
    }

    @Override public Cursor query(Uri u, String[] p, String s, String[] sa, String so) { return null; }
    @Override public String getType(Uri u) { return "application/octet-stream"; }
    @Override public Uri insert(Uri u, ContentValues v) { return null; }
    @Override public int delete(Uri u, String s, String[] sa) { return 0; }
    @Override public int update(Uri u, ContentValues v, String s, String[] sa) { return 0; }
}
