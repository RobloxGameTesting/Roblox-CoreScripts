local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)
local setupJest = script.Parent.setupJest

return {
	displayName = "ExpChat",
	testMatch = { "**/*.test" },
	testPathIgnorePatterns = { "GetChatModerationStore", "GetUserChatSettingsStore", "useDictationAudioPipeline.test" },
	mockDataModel = false,
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.ErrorLogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
		setupJest,
	},
}