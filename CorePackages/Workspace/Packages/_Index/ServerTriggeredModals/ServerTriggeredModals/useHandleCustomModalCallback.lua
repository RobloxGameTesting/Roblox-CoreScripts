local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local SocialUpsell = require(parent.SocialUpsell)

local CustomModalType = require(ServerTriggeredModals.CustomModalType)
local reportModalImpression = require(ServerTriggeredModals.reportModalImpression)
local sendModalImpressionEvent = require(parent.ServerTriggeredModalImpressions).sendModalImpressionEvent

local SocialUpsellType = SocialUpsell.Enums.SocialUpsellType
local UpsellEntrySurfaceType = SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType
local UpsellComponent = SocialUpsell.Analytics.Enum.UpsellComponent
local useSocialUpsellOverlayController = SocialUpsell.Hooks.useSocialUpsellOverlayController

local function useHandleCustomModalCallback(p, p2)
	local socialUpsellOverlayController = useSocialUpsellOverlayController(false)

	return React.useCallback(function(p)
		if p.modalType == CustomModalType.SocialFaceAgeEstimationUpsell then
			socialUpsellOverlayController.openSocialOverlay(SocialUpsellType.FacialAgeEstimation, {
				upsellEntrySurface = UpsellEntrySurfaceType.Homepage,
				upsellEntryComponent = UpsellComponent.Modal,
				onMounted = function()
					reportModalImpression(p2, p.modalId, p.modalType)
					sendModalImpressionEvent(p.modalId, p.modalType)
				end,
			})
		end
	end, { p2, p, socialUpsellOverlayController.openSocialOverlay })
end

return useHandleCustomModalCallback