local ProfilePlatformCommon = script:FindFirstAncestor("ProfilePlatformCommon")
local parent = ProfilePlatformCommon.Parent

local JestConfigs = require(parent.Dev.JestConfigs)

return {
	displayName = "ProfilePlatformCommon",
	testMatch = { "**/*.test" },
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}