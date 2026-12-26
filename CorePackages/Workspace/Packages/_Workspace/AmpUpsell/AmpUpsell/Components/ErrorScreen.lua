local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local AnalyticsService = require(AmpUpsell.Analytics.AnalyticsService)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local sendButtonClickEvent = require(AmpUpsell.Analytics.sendButtonClickEvent)

local function selectScreenSize(p)
	return p.ScreenSize
end

local function ErrorScreen(props)
	local onRetry = props.onRetry
	local onCancel = props.onCancel
	local featureName = props.featureName
	local localization = useLocalization({
		title = "Amp.ErrorScreen.Title",
		bodyText = "Amp.ErrorScreen.BodyText",
		buttonRetry = "Amp.ErrorScreen.Retry",
		buttonCancel = "Amp.ErrorScreen.Cancel",
	})
	local v = if props.analyticsService then props.analyticsService else AnalyticsService.EventStream
	local screenSize = useSelector(selectScreenSize)

	return React.createElement(InteractiveAlert, {
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 0.5, 0),
		screenSize = screenSize,
		title = localization.title,
		bodyText = localization.bodyText,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						isDisabled = false,
						onActivated = function()
							sendButtonClickEvent(v, "AmpErrorScreen", featureName, "Cancel")
							onCancel()
						end,
						text = localization.buttonCancel,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						isDisabled = false,
						onActivated = function()
							sendButtonClickEvent(v, "AmpErrorScreen", featureName, "Retry")
							onRetry()
						end,
						text = localization.buttonRetry,
					},
				},
			},
		},
	})
end

return ErrorScreen