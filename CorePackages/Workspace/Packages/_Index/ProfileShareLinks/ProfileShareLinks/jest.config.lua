local parent = script.Parent
local parent2 = parent.Parent
local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "ProfileShareLinks",
	testMatch = { "**/*.test" },
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		script.Parent.TestHelpers.NetworkImplHandler,
		JestConfigs.setupFiles.RetryTimes,
	},
}