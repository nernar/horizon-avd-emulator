#include <jni.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <android/log.h>

#define LOG_TAG "HorizonMouseGrab"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

static const char* HOST_UDP_IP = "10.0.2.2";
static const uint16_t HOST_UDP_PORT = 29999;

static void sendGrabSignal(uint8_t grabState) {
	int sock = socket(AF_INET, SOCK_DGRAM, 0);
	if (sock < 0) {
		LOGE("Failed to create UDP socket");
		return;
	}

	struct sockaddr_in targetAddr;
	targetAddr.sin_family = AF_INET;
	targetAddr.sin_port = htons(HOST_UDP_PORT);
	inet_pton(AF_INET, HOST_UDP_IP, &targetAddr.sin_addr);

	uint8_t payload = grabState;
	sendto(sock, &payload, sizeof(payload), 0, (struct sockaddr*)&targetAddr, sizeof(targetAddr));
	close(sock);
	LOGI("Sent mouse grab state: %d to %s:%d", grabState, HOST_UDP_IP, HOST_UDP_PORT);
}

// Function signatures matching ClientInstance methods in libminecraftpe.so
typedef void (*ClientInstance_grabMouse_t)(void* self);
typedef void (*ClientInstance_releaseMouse_t)(void* self);

static ClientInstance_grabMouse_t orig_grabMouse = nullptr;
static ClientInstance_releaseMouse_t orig_releaseMouse = nullptr;

void hooked_grabMouse(void* self) {
	sendGrabSignal(1);
	if (orig_grabMouse) {
		orig_grabMouse(self);
	}
}

void hooked_releaseMouse(void* self) {
	sendGrabSignal(0);
	if (orig_releaseMouse) {
		orig_releaseMouse(self);
	}
}

// Optional export for JNI invocation
extern "C" JNIEXPORT void JNICALL
Java_com_zhekasmirnov_horizon_util_MouseGrabBridge_nativeSetGrab(JNIEnv* env, jclass clazz, jboolean grab) {
	sendGrabSignal(grab ? 1 : 0);
}
