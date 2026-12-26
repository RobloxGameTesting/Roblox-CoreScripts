local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local UIBlox = require(parent.UIBlox)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AnalyticsService = require(AmpUpsell.Analytics.AnalyticsService)
local sendButtonClickEvent = require(AmpUpsell.Analytics.sendButtonClickEvent)
local AppScreens = require(AmpUpsell.Common.AppScreens)
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle

function AccountSettingsUpsell(props)
	local onCloseModal = props.onCloseModal
	local propsOnCloseModal = props.onCloseModal
	local localizationStrings = props.localizationStrings
	local featureName = props.featureName
	local localization = useLocalization(localizationStrings)
	local style = useStyle()
	local v = if props.analyticsService then props.analyticsService else AnalyticsService.EventStream

	local content = React.createElement(PartialPageModal, {
		title = localization.title,
		screenSize = props.screenSize,
		onCloseClicked = function()
			sendButtonClickEvent(v, AppScreens.AccountSettingsUpsell, featureName, "CloseModal")
			onCloseModal()
		end,
		buttonStackProps = {
			forcedFillDirection = Enum.FillDirection.Horizontal,
			buttonHeight = 48,
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						isDisabled = false,
						onActivated = function()
							sendButtonClickEvent(
								v,
								AppScreens.AccountSettingsUpsell,
								featureName,
								"Cancelled"
							)
							propsOnCloseModal()
						end,
						text = localization.buttonCancel,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						isDisabled = false,
						onActivated = function()
							sendButtonClickEvent(
								v,
								AppScreens.AccountSettingsUpsell,
								featureName,
								"OpenAccountSettings"
							)
							props.openAccountSettings(localization.buttonSettings)
						end,
						text = localization.buttonSettings,
					},
				},
			},
		},
	}, {
		ViewFrame = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 24),
				PaddingBottom = UDim.new(0, 24),
			}),
			Text = React.createElement(StyledTextLabel, {
				fontStyle = style.Font.Body,
				colorStyle = style.Theme.TextEmphasis,
				size = UDim2.new(1, 0, 0, 0),
				fluidSizing = false,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
				automaticSize = Enum.AutomaticSize.Y,
				text = localization.message,
			}),
		}),
	})

	return React.createElement("ImageButton", {
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Overlay = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
		}, { Content = content }),
	})
end

AccountSettingsUpsell = RoactRodux.connect(function(p, _)
	return { screenSize = p.ScreenSize }
end)(AccountSettingsUpsell)

return AccountSettingsUpsell