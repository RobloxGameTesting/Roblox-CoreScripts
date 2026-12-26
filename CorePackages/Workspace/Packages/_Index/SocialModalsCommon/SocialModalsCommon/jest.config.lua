local SocialModalsCommon = script:FindFirstAncestor("SocialModalsCommon")
local parent = SocialModalsCommon.Parent
local JestConfigs = require(parent.Dev.JestConfigs)

return {
	displayName = "SocialModalsCommon",
	testMatch = { "**/*.test" },
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}