local WhatsNew = script:FindFirstAncestor("WhatsNew")

local Constants = require(WhatsNew.Constants)
local EntryStorage = require(script.Parent.EntryStorage)
local Types = require(WhatsNew.Types)

local Players = game:GetService("Players")

local function getAccountAgeDays() -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	if localPlayer == nil then
		return math.huge
	end
	return localPlayer.AccountAge
end

local function createResolveDeps(options)
	local options2 = options or {}
	local accountAgeDays = options2.accountAgeDays or getAccountAgeDays() -- inferred equivalent call

	return {
		storage = EntryStorage.getEntries(),
		onboardingEligible = accountAgeDays < Constants.OnboardingAccountAge,
		currentTime = options2.currentTime or DateTime.now().UnixTimestamp,
	}
end

return { createResolveDeps = createResolveDeps }