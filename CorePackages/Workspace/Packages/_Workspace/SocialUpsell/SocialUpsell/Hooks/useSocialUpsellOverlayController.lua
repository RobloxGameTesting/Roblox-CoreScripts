local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local React = require(parent.React)
local CentralOverlay = require(parent.CentralOverlay)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local FFlagEnableAEGIS2CommsFAEUpsell = require(parent.SharedFlags).FFlagEnableAEGIS2CommsFAEUpsell

local CentralOverlayType = RobloxAppEnums.CentralOverlayType

local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay

local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)

local getOverlayStore = require(SocialUpsell.Store.getOverlayStore)

local Constants = require(SocialUpsell.Constants)

local Cryo = require(parent.Cryo)

local overlayStore
if FFlagEnableAEGIS2CommsFAEUpsell then
	overlayStore = getOverlayStore(false)
end

return function(isInExperience: boolean)
	local dispatch = useDispatch()

	local openSocialOverlay = React.useCallback(function(upsellType, data)
		if isInExperience then
			if FFlagEnableAEGIS2CommsFAEUpsell and overlayStore then
				overlayStore.setCurrentOverlay(Constants.OVERLAY_TYPES.SocialUpsell, {
					upsellType = upsellType,
					data = Cryo.Dictionary.join(data, { isInExperience = isInExperience }),
				})
			end
		else
			dispatch(SetCentralOverlay(CentralOverlayType.SocialUpsellOverlay, {
				upsellType = upsellType,
				data = data,
			}))
		end
	end, { isInExperience })

	local closeSocialOverlay = React.useCallback(function()
		if isInExperience then
			if FFlagEnableAEGIS2CommsFAEUpsell and overlayStore then
				overlayStore.dismissCurrentOverlay()
			end
		else
			dispatch(CloseCentralOverlay())
		end
	end, { isInExperience })

	return React.useMemo(function()
		return {
			openSocialOverlay = openSocialOverlay,
			closeSocialOverlay = closeSocialOverlay,
		}
	end, { openSocialOverlay, closeSocialOverlay })
end