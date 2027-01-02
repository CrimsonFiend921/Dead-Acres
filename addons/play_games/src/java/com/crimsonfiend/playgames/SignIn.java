package com.crimsonfiend.playgames;

import android.app.Activity;
import android.util.Log;
import com.google.android.gms.games.AuthenticationResult;
import com.google.android.gms.games.PlayGames;
import com.google.android.gms.tasks.Task;

/**
 * Signs the player in with Google Play Games. The game calls check() or signIn(), and then
 * asks isBusy() until the answer is there.
 */
public class SignIn {
    static final String TAG = "PlayGamesSignIn";

    private static volatile boolean busy = false;
    private static volatile boolean signedIn = false;
    private static volatile String name = "";

    /** Finds out whether Google signed the player in when the game started. Shows nothing. */
    public static void check(Activity activity) {
        begin(activity, false);
    }

    /** Lets the player sign in, with Google's own windows. */
    public static void signIn(Activity activity) {
        begin(activity, true);
    }

    public static boolean isBusy() {
        return busy;
    }

    public static boolean isSignedIn() {
        return signedIn;
    }

    /** The player's name in Play Games, or "" if it isn't known. */
    public static String playerName() {
        return name;
    }

    private static void begin(final Activity activity, final boolean asks) {
        if (busy) {
            return;
        }
        busy = true;
        activity.runOnUiThread(() -> {
            try {
                Task<AuthenticationResult> task = asks
                        ? PlayGames.getGamesSignInClient(activity).signIn()
                        : PlayGames.getGamesSignInClient(activity).isAuthenticated();
                task.addOnCompleteListener(done -> {
                    if (done.isSuccessful() && done.getResult().isAuthenticated()) {
                        readName(activity);
                    } else {
                        if (done.getException() != null) {
                            Log.w(TAG, "Not signed in", done.getException());
                        }
                        finish(false, "");
                    }
                });
            } catch (RuntimeException problem) {
                Log.w(TAG, "Play Games isn't available", problem);
                finish(false, "");
            }
        });
    }

    private static void readName(Activity activity) {
        try {
            PlayGames.getPlayersClient(activity).getCurrentPlayer().addOnCompleteListener(done ->
                    finish(true, done.isSuccessful() && done.getResult() != null
                            ? done.getResult().getDisplayName() : ""));
        } catch (RuntimeException problem) {
            finish(true, "");
        }
    }

    private static void finish(boolean isIn, String playerName) {
        signedIn = isIn;
        name = playerName == null ? "" : playerName;
        busy = false;
    }
}
