local parent = script.Parent
local parent2 = parent.Parent

local JestConfigs = require(parent2.Dev.JestConfigs)

return {
	displayName = "PurchasePrompt-MockDataModel",
	testMatch = {
		"**/launchRobuxPackagePurchase.test",
		"**/NativePurchaseFinishedConnector.test",
		"**/NativePurchaseFinishedConnectorFlagOff.test",
		"**/Network.getPlayerOwns.test",
		"**/Network.engineGcsChallengeHandling.test",
		"**/Network.engineGcsChallengeHandlingRentalAndDeepLinkOff.test",
		"**/ProductPurchaseContainerGameplayPaused.test",
		"**/ProductPurchaseContainerDidMount.test",
	},
	mockDataModel = true,
	setupFilesAfterEnv = {
		JestConfigs.setupFiles.UIBloxInitializer,
		JestConfigs.setupFiles.createPromiseRejectionHandler(),
		JestConfigs.setupFiles.RetryTimes,
	},
	coveragePathIgnorePatterns = { "Localization/Locales/.*%.lua$" },
}