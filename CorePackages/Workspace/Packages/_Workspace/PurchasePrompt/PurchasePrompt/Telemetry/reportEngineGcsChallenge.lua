local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local v = {
	eventName = "PurchasePromptEngineGcsChallenge",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 12, 8 },
	description = "Counts GCS challenges that the engine returns from PerformPurchase and PerformPurchaseV2, by outcome. Shown: the purchase prompt renders the challenge. Solved: the user completed it and the purchase is retried with the solution. ChallengedAgain: the retry returned another challenge, which fails the purchase. Cancelled: the user closed the challenge. Failed: the challenge failed to load or reported an error.",
	links = "https://roblox.atlassian.net/browse/CLI-227166",
}

local function reportEngineGcsChallenge(outcome: string, challengeType: string?)
	LoggingProtocol.default:logRobloxTelemetryCounter(v, 1, {
		outcome = outcome,
		challengeType = challengeType or "",
	})
end

return reportEngineGcsChallenge