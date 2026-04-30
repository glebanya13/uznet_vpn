package com.github.blueboytm.flutter_v2ray.v2ray;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

import java.util.ArrayList;

import io.flutter.plugin.common.EventChannel;

public class V2rayReceiver extends BroadcastReceiver {
    public static EventChannel.EventSink vpnStatusSink;

    @Override
    public void onReceive(Context context, Intent intent) {
        try {
            if (vpnStatusSink == null) {
                return;
            }
            android.os.Bundle extras = intent.getExtras();
            if (extras == null) {
                return;
            }
            Object stateObj = extras.containsKey("STATE") ? extras.getSerializable("STATE") : null;
            if (stateObj == null) {
                return;
            }
            String stateStr = stateObj.toString();
            if (stateStr.length() < 7) {
                return;
            }
            ArrayList<String> list = new ArrayList<>();
            String duration = extras.getString("DURATION");
            list.add(duration != null ? duration : "00:00:00");
            list.add(String.valueOf(extras.getLong("UPLOAD_SPEED", 0)));
            list.add(String.valueOf(extras.getLong("DOWNLOAD_SPEED", 0)));
            list.add(String.valueOf(extras.getLong("UPLOAD_TRAFFIC", 0)));
            list.add(String.valueOf(extras.getLong("DOWNLOAD_TRAFFIC", 0)));
            list.add(stateStr.substring(6));
            vpnStatusSink.success(list);
        } catch (Exception e) {
            Log.e("V2rayReceiver", "onReceive failed", e);
        }
    }

}
