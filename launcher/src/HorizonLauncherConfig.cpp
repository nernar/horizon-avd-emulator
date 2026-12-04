#include "HorizonLauncherConfig.h"
#include <fstream>
#include <sstream>
#include <iostream>

#if defined(_WIN32)
	#define OS_WINDOWS 1
#elif defined(__APPLE__)
	#define OS_MACOS 1
#else
	#define OS_LINUX 1
#endif

std::vector<std::string> HorizonLauncherConfig::buildEmulatorArgs(const std::string& emulatorPath, const std::string& avdName) const {
	std::vector<std::string> args;

	args.push_back("-avd");
	args.push_back(avdName);

	args.push_back("-cores");
	args.push_back(std::to_string(cpuCores));

	args.push_back("-memory");
	args.push_back(std::to_string(memoryMb));

	// Hardware Acceleration and Virtualization
	args.push_back("-accel");
	args.push_back("on");

	// Graphics Backend
	switch (graphicsBackend) {
		case GraphicsBackend::DirectX_Angle:
			args.push_back("-feature");
			args.push_back("-Vulkan");
			args.push_back("-gpu");
			args.push_back("angle_indirect");
			break;
		case GraphicsBackend::Vulkan_Host:
			args.push_back("-feature");
			args.push_back("Vulkan");
			args.push_back("-gpu");
			args.push_back("host");
			break;
		case GraphicsBackend::OpenGL_Host:
			args.push_back("-gpu");
			args.push_back("host");
			break;
		case GraphicsBackend::Metal_Host:
			args.push_back("-gpu");
			args.push_back("host");
			break;
	}

	// Snapshot Fastboot
	args.push_back("-snapshot");
	args.push_back("clean_ready");
	args.push_back("-no-snapshot-save");

	// Screen resolution and density props
	args.push_back("-prop");
	args.push_back("ro.sf.lcd_density=" + std::to_string(screenDpi));

	// Audio Device mapping via QEMU backend
	std::string audioDevArg;
#if defined(OS_WINDOWS)
	audioDevArg = "dsound,id=snd";
	if (!selectedSpeaker.empty()) {
		audioDevArg += ",out.dev=" + selectedSpeaker;
	}
	if (!selectedMicrophone.empty()) {
		audioDevArg += ",in.dev=" + selectedMicrophone;
	}
#elif defined(OS_MACOS)
	audioDevArg = "coreaudio,id=snd";
#else
	audioDevArg = "pa,id=snd";
	if (!selectedSpeaker.empty()) {
		audioDevArg += ",out.name=" + selectedSpeaker;
	}
	if (!selectedMicrophone.empty()) {
		audioDevArg += ",in.name=" + selectedMicrophone;
	}
#endif

	// QEMU Passthrough (Virtio-9p shared mods folder and audio)
	args.push_back("-qemu");
	args.push_back("-audiodev");
	args.push_back(audioDevArg);

	if (!sharedModsPath.empty()) {
		args.push_back("-fsdev");
		args.push_back("local,id=hdev,path=" + sharedModsPath + ",security_model=none");
		args.push_back("-device");
		args.push_back("virtio-9p-pci,fsdev=hdev,mount_tag=horizon_share");
	}

	return args;
}
