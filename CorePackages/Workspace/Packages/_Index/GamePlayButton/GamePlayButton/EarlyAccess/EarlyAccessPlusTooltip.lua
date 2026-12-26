local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local EducationalTooltip = Foundation.EducationalTooltip
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function EarlyAccessPlusTooltip(props)
	local localization = useLocalization({
		title = "Feature.RobloxSubscription.ToolTip.EarlyAccess.Title",
		body = "Feature.RobloxSubscription.ToolTip.EarlyAccess.Body",
	})

	local robloxSubscriptionSignals = RobloxSubscriptionPurchaseApp.RobloxSubscriptionSignals.get()
	local signalState = SignalsReact.useSignalState(robloxSubscriptionSignals.getHasRobloxSubscription)

	if not signalState then
		return nil
	end

	return React.createElement(EducationalTooltip, {
		isOpen = props.isOpen,
		onClose = props.onRequestClose,
		onPressedOutside = props.onRequestClose,
		anchorRef = props.anchorRef,
		title = localization.title,
		text = localization.body,
		side = PopoverSide.Top,
		align = PopoverAlign.Center,
	})
end

return React.memo(EarlyAccessPlusTooltip)