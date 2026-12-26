local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "IAPExperience",
	testMatch = {
		"**/*.test",
		"!**/EconomicRestriction/**",
		"!**/Generic/DiscountRow.test",
		"!**/Generic/DiscountSummary.test",
		"!**/Generic/PriceLineItem.test",
		"!**/Generic/PriceSummary.test",
		"!**/Generic/PriceSummaryV2.test",
		"!**/Generic/UnifiedProductDetails.test",
	},
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
}