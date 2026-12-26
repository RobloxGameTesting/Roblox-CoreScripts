local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local UpsellEntrySurfaceType = require(SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType)
local FAEUpsellOverlay = require(SocialUpsell.Components.FAEUpsellOverlay)

local FFlagEnableAEGIS2CommsFAEUpsell = require(parent.SharedFlags).FFlagEnableAEGIS2CommsFAEUpsell

local v = {
	isInExperience = false,
	upsellEntrySurface = UpsellEntrySurfaceType.Unknown,
	upsellType = SocialUpsellType.Unknown,
}

return function(object)
	local element = React.useMemo(function()
		local element
		local props = Cryo.Dictionary.union(v, object.data or {})
		props.containerRef = object.containerRef

		if not FFlagEnableAEGIS2CommsFAEUpsell then
			props.isInExperience = false
		end

		if object.upsellType == SocialUpsellType.FacialAgeEstimation then
			element = React.createElement(FAEUpsellOverlay, props)
		end

		return element
	end, { object.upsellType, object.data })

	return element
end