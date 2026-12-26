local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)

local function sendStat(statName: string, deltaMs: number, metaData)
	if not FFlagAvatarWorkshopTelemetry then
		return
	end

	AvatarExperienceAnalytics.sendAXStat({
		statName = statName,
		deltaMs = deltaMs,
		metaData = metaData,
	})
end

return sendStat