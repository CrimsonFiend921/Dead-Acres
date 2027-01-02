package com.crimsonfiend.playgames;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.util.Log;
import com.google.android.gms.games.PlayGamesSdk;

/**
 * Starts Google's library together with the app. Android makes every provider before the
 * first screen, so the game needs no Application class of its own. It provides nothing else.
 */
public class Starter extends ContentProvider {
    @Override
    public boolean onCreate() {
        Context context = getContext();
        try {
            int id = context.getResources().getIdentifier(
                    "play_games_project_id", "string", context.getPackageName());
            // Without a project in Play Console there is nothing to sign in to.
            if (id != 0 && Long.parseLong(context.getString(id).trim()) > 0) {
                PlayGamesSdk.initialize(context.getApplicationContext());
            }
        } catch (RuntimeException problem) {
            // The game works without it, so it must never keep the game from starting.
            Log.w(SignIn.TAG, "Play Games didn't start", problem);
        }
        return true;
    }

    @Override
    public Cursor query(Uri uri, String[] columns, String where, String[] values, String order) {
        return null;
    }

    @Override
    public String getType(Uri uri) {
        return null;
    }

    @Override
    public Uri insert(Uri uri, ContentValues values) {
        return null;
    }

    @Override
    public int delete(Uri uri, String where, String[] values) {
        return 0;
    }

    @Override
    public int update(Uri uri, ContentValues changes, String where, String[] values) {
        return 0;
    }
}
