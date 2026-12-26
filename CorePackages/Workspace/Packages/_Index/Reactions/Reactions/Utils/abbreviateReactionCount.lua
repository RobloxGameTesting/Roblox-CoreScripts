local LocalizationService = game:GetService("LocalizationService")

local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Localization = require(parent.Localization)

local function abbreviateReactionCount(p: number)
	return Localization.abbreviateCount(p, LocalizationService.RobloxLocaleId)
end

return abbreviateReactionCount