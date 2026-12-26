local DiscoveryRouting = script:FindFirstAncestor("DiscoveryRouting")
local parent = DiscoveryRouting.Parent
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType
local setCentralOverlay = require(parent.CentralOverlay).Actions.SetCentralOverlay

return function(
	titleText,
	bodyText,
	actionButtonText,
	cancelButtonText,
	onActionButtonClick,
	onCancelButtonClick,
	onCloseModal
)
	return function(object)
		object:dispatch(setCentralOverlay(CentralOverlayType.PlayButtonUpsellDialog, {
			titleText = titleText,
			bodyText = bodyText,
			actionButtonText = actionButtonText,
			cancelButtonText = cancelButtonText,
			onActionButtonClick = onActionButtonClick,
			onCancelButtonClick = onCancelButtonClick,
			onCloseModal = onCloseModal,
		}))
	end
end