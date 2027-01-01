package com.crimsonfiend.deadacres.reminders;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;

/**
 * Shows a notification at a set time, also when the game is closed. Uses
 * Android's inexact alarms, which need no permission and may be a few minutes
 * late. A restart of the phone clears them, until the game is opened again.
 */
public class Reminder extends BroadcastReceiver {
    private static final String CHANNEL = "farm";

    /** Called from the game. A reminder with the same number replaces the last one. */
    public static void schedule(Context context, int number, long secondsFromNow, String title, String text) {
        Intent intent = new Intent(context, Reminder.class);
        intent.putExtra("number", number);
        intent.putExtra("title", title);
        intent.putExtra("text", text);
        AlarmManager alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,
                System.currentTimeMillis() + secondsFromNow * 1000L, pending(context, number, intent));
    }

    /** Takes back the reminders 0 to count - 1, and removes the ones on the screen. */
    public static void cancelAll(Context context, int count) {
        AlarmManager alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        for (int number = 0; number < count; number++) {
            alarms.cancel(pending(context, number, new Intent(context, Reminder.class)));
        }
        ((NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE)).cancelAll();
    }

    private static PendingIntent pending(Context context, int number, Intent intent) {
        return PendingIntent.getBroadcast(context, number, intent,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        NotificationManager manager =
                (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        Notification.Builder builder;
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(new NotificationChannel(
                    CHANNEL, "Farm reminders", NotificationManager.IMPORTANCE_DEFAULT));
            builder = new Notification.Builder(context, CHANNEL);
        } else {
            builder = new Notification.Builder(context);
        }
        int icon = context.getResources().getIdentifier(
                "dead_acres_reminder", "drawable", context.getPackageName());
        builder.setSmallIcon(icon != 0 ? icon : context.getApplicationInfo().icon)
                .setContentTitle(intent.getStringExtra("title"))
                .setContentText(intent.getStringExtra("text"))
                .setAutoCancel(true);
        Intent open = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
        if (open != null) {
            builder.setContentIntent(PendingIntent.getActivity(context, 0, open,
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        }
        manager.notify(intent.getIntExtra("number", 0), builder.build());
    }
}
