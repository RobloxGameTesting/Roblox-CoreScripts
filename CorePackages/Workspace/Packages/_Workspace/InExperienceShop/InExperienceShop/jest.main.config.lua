local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "InExperienceShop",
	testMatch = { "**/*.test" },

	testPathIgnorePatterns = {
		"/Mocks/",
		"/Api/",
		"/Stores/",
		"whenJoinSettles",
		"initShopGlobalIcon",
		"useCloseOnCoreMenu",

		"submitFreeTrialMenuBadge",
		"submitFreeTrialTooltips",
		"submitFreeTrialTopBarChip",
	},
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.ErrorLogHandler,
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}