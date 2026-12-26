local Package = script.Parent.Parent
local parent = Package.Parent

local MomentsEligibility = require(Package.installReducer.MomentsEligibility)

local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)

local getMomentsCapabilities = require(parent.MomentsCommon).Stores.GetMomentsCapabilities

local captureServiceEnableXExperiencePostingApis = game:GetEngineFeature("CaptureServiceEnableXExperiencePostingApis")

local function isEligibleForMoments(p, p2: number?): boolean
	if not captureServiceEnableXExperiencePostingApis then
		return false
	end

	if not getMomentsCapabilities(false).getCanCreateMoments(false) then
		return false
	end

	local key = if FFlagCapturesCarouselMomentsButton and p2 then p2 else game.GameId
	return p.byUniverseId[key] == true
end

return isEligibleForMoments