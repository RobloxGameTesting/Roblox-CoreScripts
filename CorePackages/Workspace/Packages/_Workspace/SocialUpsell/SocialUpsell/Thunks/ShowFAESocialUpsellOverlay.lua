local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

return function(data)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.SocialUpsellOverlay, {
			data = data,
			upsellType = SocialUpsellType.FacialAgeEstimation,
		}))
	end
end