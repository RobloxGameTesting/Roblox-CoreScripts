local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "InExperienceShop-MockDataModel",
	testMatch = {
		"**/Mocks/**/*.test",
		"**/Mocks/*.test",
		"**/Api/**/*.test",
		"**/Api/*.test",
		"**/Stores/**/*.test",
		"**/Stores/*.test",
		"**/Internal/whenJoinSettles.test",
		"**/Hooks/useCloseOnCoreMenu.test",
		"**/initShopGlobalIcon.test",

		"**/submitFreeTrialMenuBadge.test",
		"**/submitFreeTrialTooltips.test",
		"**/submitFreeTrialTopBarChip.test",
	},
	mockDataModel = true,
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}