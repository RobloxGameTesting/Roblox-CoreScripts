local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local Telemetry = require(AvatarWorkshop.Constants.Telemetry)
local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)

local function sendCounter(p: string, err)
	if not FFlagAvatarWorkshopTelemetry then
		return
	end

	local currentErr = err
	if err and err.message and #err.message > Telemetry.MAX_MESSAGE_LENGTH then
		local clone = table.clone(err)
		clone.message = string.sub(err.message, 1, Telemetry.MAX_MESSAGE_LENGTH)
		currentErr = clone
	end

	AvatarExperienceAnalytics.sendAXCounterV2(p, currentErr)
end

return sendCounter