package com.example.jaknow;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.widget.RemoteViews;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.Locale;
import java.util.TimeZone;

/**
 * The JaKnow home screen widget. The app saves the words (in English or
 * Hindi) with the home_widget package; this only shows them.
 * It works out the India date itself, so after midnight it shows
 * "Today's quiz is waiting!" even before the app is opened.
 */
public class JaKnowWidgetProvider extends AppWidgetProvider {

    /** Where the home_widget package keeps the saved words. */
    private static final String PREFERENCES = "HomeWidgetPreferences";

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] widgetIds) {
        SharedPreferences data = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE);
        String today = indiaDay(0);
        String yesterday = indiaDay(-1);
        String lastDone = data.getString("last_done_day", "");

        boolean doneToday = today.equals(lastDone);
        boolean streakAlive = doneToday || yesterday.equals(lastDone);

        for (int id : widgetIds) {
            RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.jaknow_widget);
            views.setTextViewText(R.id.widget_streak, streakAlive
                    ? data.getString("streak_text", "🔥 JaKnow")
                    : data.getString("no_streak_text", "🔥 Start your streak today!"));
            views.setTextViewText(R.id.widget_quiz, doneToday
                    ? data.getString("done_text", "✅ Today’s quiz done")
                    : data.getString("todo_text", "Today’s quiz is waiting!"));
            views.setTextViewText(R.id.widget_fact_title,
                    data.getString("fact_title", "💡 DID YOU KNOW?"));
            String fact = data.getString("fact", "");
            views.setTextViewText(R.id.widget_fact,
                    fact.isEmpty() ? "Open JaKnow to see today’s fact." : fact);

            // A tap opens JaKnow.
            Intent open = new Intent(context, MainActivity.class);
            open.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            PendingIntent tap = PendingIntent.getActivity(context, 0, open,
                    PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
            views.setOnClickPendingIntent(R.id.widget_root, tap);

            manager.updateAppWidget(id, views);
        }
    }

    /** The India date, as "2026-12-27", [shift] days from today. */
    private static String indiaDay(int shift) {
        TimeZone india = TimeZone.getTimeZone("Asia/Kolkata");
        Calendar calendar = Calendar.getInstance(india);
        calendar.add(Calendar.DAY_OF_MONTH, shift);
        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd", Locale.US);
        format.setTimeZone(india);
        Date date = calendar.getTime();
        return format.format(date);
    }
}
