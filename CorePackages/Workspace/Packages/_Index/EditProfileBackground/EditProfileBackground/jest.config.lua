local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "EditProfileBackground",
	testMatch = { "**/*.test" },

	testPathIgnorePatterns = {
		"AvatarModelPrefetch.test",
		"DisplayBackground.test",
		"DisplayBackgroundSeamlessOnly.test",
		"EditProfileBackgroundPage.test",
		"StandInAvatar.test",
	},
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.LogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		script.Parent.TestHelpers.collisionMatcherSetup,
		JestConfigs.setupFiles.RetryTimes,
	},
}