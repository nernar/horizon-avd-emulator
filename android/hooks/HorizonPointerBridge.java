package com.zhekasmirnov.horizon.util;

import android.os.Handler;
import android.os.HandlerThread;
import android.util.Log;
import android.view.View;

import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;

public class HorizonPointerBridge {
	private static final String TAG = "HorizonPointerBridge";
	private static final String HOST_IP = "10.0.2.2";
	private static final int HOST_PORT = 29999;

	private static Handler sAsyncHandler;

	static {
		HandlerThread thread = new HandlerThread("HorizonUdpGrabSender");
		thread.start();
		sAsyncHandler = new Handler(thread.getLooper());
	}

	public static void sendGrabState(final boolean grabbed) {
		sAsyncHandler.post(() -> {
			try (DatagramSocket socket = new DatagramSocket()) {
				byte[] data = new byte[]{(byte) (grabbed ? 1 : 0)};
				InetAddress address = InetAddress.getByName(HOST_IP);
				DatagramPacket packet = new DatagramPacket(data, data.length, address, HOST_PORT);
				socket.send(packet);
				Log.d(TAG, "Notified host about pointer capture change: " + grabbed);
			} catch (Exception e) {
				Log.e(TAG, "Failed to send grab state packet", e);
			}
		});
	}

	public static void attachPointerCaptureListener(View view) {
		if (view == null) {
			return;
		}

		view.setOnCapturedPointerListener((v, event) -> {
			return false;
		});

		view.getViewTreeObserver().addOnWindowFocusChangeListener(hasFocus -> {
			if (!hasFocus) {
				sendGrabState(false);
			}
		});
	}
}
