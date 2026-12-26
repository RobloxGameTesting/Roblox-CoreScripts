local UserBlockingRodux = script:FindFirstAncestor("UserBlockingRodux")
local parent = UserBlockingRodux.Parent

local JestConfigs = require(parent.Dev.JestConfigs)

return {
	displayName = "UserBlockingRodux",
	testMatch = { "**/*.test" },
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}