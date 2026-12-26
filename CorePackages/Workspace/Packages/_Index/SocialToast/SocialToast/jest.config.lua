local SocialToast = script:FindFirstAncestor("SocialToast")
local parent = SocialToast.Parent
local JestConfigs = require(parent.Dev.JestConfigs)

return {
	displayName = "SocialToast",
	testMatch = { "**/*.test" },
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}