package org.chessenginehub.oex;

import android.app.Activity;
import android.os.Bundle;
import android.widget.ScrollView;
import android.widget.TextView;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        ScrollView scroll = new ScrollView(this);
        TextView tv = new TextView(this);
        int pad = (int) (24 * getResources().getDisplayMetrics().density);
        tv.setPadding(pad, pad, pad, pad);
        tv.setTextSize(15f);
        tv.setText(
            getString(R.string.engine_display_name) + "\n\n" +
            "Version: " + getString(R.string.engine_version) + " (" + getString(R.string.engine_commit) + ")\n" +
            "CPU Tier: " + getString(R.string.engine_tier) + "\n" +
            "License: " + getString(R.string.engine_license) + "\n" +
            "Source Code: " + getString(R.string.engine_source_url) + "\n\n" +
            "Open an OEX-compatible chess GUI (DroidFish, Chess for Android, Analyze This) and select this engine under Manage Chess Engines."
        );
        scroll.addView(tv);
        setContentView(scroll);
    }
}
