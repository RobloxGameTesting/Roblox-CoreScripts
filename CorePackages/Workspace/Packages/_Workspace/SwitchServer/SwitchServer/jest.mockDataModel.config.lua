local parent = script.Parent
local parent2 = parent.Parent
local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "SwitchServer-MockDataModel",
	testMatch = { "**/createSwitchServerStore.test" },
	mockDataModel = true,
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}