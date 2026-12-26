local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "ProgressLoading-MockDataModel",
	mockDataModel = true,
	testMatch = {
		"**/LoadingScreenMilestones/**/*.test",
		"**/RatingDisplay/RejoinHistory.test",
		"**/createJoiningUniverseId.test",
	},
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}