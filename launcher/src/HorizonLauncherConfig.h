#pragma once

#include <string>
#include <vector>

enum class GraphicsBackend {
	DirectX_Angle,
	OpenGL_Host,
	Vulkan_Host,
	Metal_Host
};

struct AudioDevice {
	std::string id;
	std::string name;
};

struct HorizonLauncherConfig {
	int cpuCores{4};
	int memoryMb{4096};
	int screenWidth{1920};
	int screenHeight{1080};
	int screenDpi{240};
	GraphicsBackend graphicsBackend{GraphicsBackend::DirectX_Angle};
	bool enableAdb{false};
	std::string selectedMicrophone{};
	std::string selectedSpeaker{};
	int targetFps{60};
	int backgroundFps{15};
	bool throttleOnFocusLost{true};
	std::string sharedModsPath{};

	static HorizonLauncherConfig loadFromFile(const std::string& path);
	bool saveToFile(const std::string& path) const;
	std::vector<std::string> buildEmulatorArgs(const std::string& emulatorPath, const std::string& avdName) const;
};
