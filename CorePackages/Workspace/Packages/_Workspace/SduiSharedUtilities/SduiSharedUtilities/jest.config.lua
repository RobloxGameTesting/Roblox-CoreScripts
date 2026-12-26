local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "SduiSharedUtilities",
	testMatch = { "**/*.test" },

	testPathIgnorePatterns = {
		"SduiImagePreload.test",
		"SduiPageAnalytics.test",
		"createSduiApiStore.test",
		"captureScreenshotToShareableFileAsync.test",
	},
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}