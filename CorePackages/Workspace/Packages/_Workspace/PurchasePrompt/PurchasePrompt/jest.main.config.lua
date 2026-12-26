local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "PurchasePrompt",
	testMatch = { "**/*.test" },
	testPathIgnorePatterns = {
		"launchRobuxPackagePurchase",
		"NativePurchaseFinishedConnector",
		"Network.getPlayerOwns.test",
		"Network.engineGcsChallengeHandling",
		"ProductPurchaseContainerGameplayPaused",
		"ProductPurchaseContainerDidMount",
	},
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},

	coveragePathIgnorePatterns = { "Localization/Locales/.*%.lua$" },
}