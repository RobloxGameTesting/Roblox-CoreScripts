local Players = game:GetService("Players")

local Package = script.Parent.Parent.Parent
local TextKeys = require(Package.Common.TextKeys)
local dependencies = require(Package.dependencies)
local Analytics = Package.Analytics
local EventNames = require(Analytics.Enums.EventNames)

local React = dependencies.React
local UIBlox = dependencies.UIBlox
local Foundation = dependencies.Foundation
local Checkbox = Foundation.Checkbox
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useLocalization = dependencies.Hooks.useLocalization

local DiscoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist = require(Package.Flags.DiscoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist)

local useStyle = UIBlox.Core.Style.useStyle
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local RadioButtonList = UIBlox.App.InputButton.RadioButtonList
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local IconSize = UIBlox.App.Constant.IconSize

local dict = {
	["1"] = "Discoverable",
	["2"] = "NotDiscoverable",
	["nil"] = "Unset",
}

local function DiscoverabilityOverlay(props)
	local prefillDiscoverabilitySetting = props.prefillDiscoverabilitySetting

	if
		Players.LocalPlayer
		and DiscoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist.isWhitelistedUserId(Players.LocalPlayer.UserId)
	then
		prefillDiscoverabilitySetting = false
	end

	local initialValue, setInitialValue = React.useState(if prefillDiscoverabilitySetting then 1 else nil)

	local style = useStyle()
	local font = style.Font
	local theme = style.Theme

	local localization = useLocalization({
		optInText = TextKeys.DISCOVERABILITY_OPT_IN,
		infoText = TextKeys.DISCOVERABILITY_INFO,
		learnMoreText = TextKeys.LEARN_MORE,
		continueText = TextKeys.CONTINUE,
		yesText = TextKeys.YES_OPT_IN,
		noText = TextKeys.NO_OPT_OUT,
		titleText = TextKeys.DISCOVERABILITY_TITLE,
		titleTextPrefillDiscoverable = TextKeys.DISCOVERABILITY_TITLE_PREFILL_DISCOVERABLE,
		optInTextPrefillDiscoverable = TextKeys.DISCOVERABILITY_OPT_IN_PREFILL_DISCOVERABLE,
		infoTextPrefillDiscoverable = TextKeys.DISCOVERABILITY_INFO_PREFILL_DISCOVERABLE,
	})

	local function onActivated(p) -- 1 equivalent call inferred from this helper
		props.analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalRadioButtonClick, {
			selected = dict[tostring(p)],
		})
		setInitialValue(p)
	end

	local function onActivated2()
		props.onActivated(dict[tostring(initialValue)])
	end

	local title, offset, header, selector, text, color

	if prefillDiscoverabilitySetting then
		local function onActivated3()
			onActivated(if initialValue == 1 then 2 else 1) -- inferred equivalent call
		end

		title = localization.titleTextPrefillDiscoverable
		offset = 12
		header = React.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Images["icons/graphic/findfriends_xlarge"],
			ImageTransparency = theme.IconEmphasis.Transparency,
			Size = UDim2.fromOffset(IconSize.XLarge, IconSize.XLarge),
			Position = UDim2.fromScale(0.5, 0.5),
			LayoutOrder = 1,
		})
		selector = React.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 24),
			}),
			Checkbox = React.createElement(Checkbox, {
				label = "",
				onActivated = onActivated3,
				isChecked = initialValue == 1,
				LayoutOrder = 1,
			}),
			CheckboxLabel = React.createElement("TextButton", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				Size = UDim2.fromScale(1, 0),
				Text = localization.optInTextPrefillDiscoverable,
				TextColor3 = theme.TextDefault.Color,
				TextSize = font.Body.RelativeSize * font.BaseSize,
				TextTransparency = theme.TextDefault.Transparency,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				LayoutOrder = 2,
				[React.Event.Activated] = onActivated3,
			}),
		})
		text = localization.infoTextPrefillDiscoverable
		color = theme.TextLink.Color
	else
		title = localization.titleText
		offset = 24
		header = React.createElement(StyledTextLabel, {
			text = localization.optInText,
			fontStyle = font.Body,
			colorStyle = theme.TextDefault,
			size = UDim2.fromScale(1, 0),
			automaticSize = Enum.AutomaticSize.Y,
			textTruncate = Enum.TextTruncate.AtEnd,
			textXAlignment = Enum.TextXAlignment.Left,
			textYAlignment = Enum.TextYAlignment.Top,
			layoutOrder = 1,
		})
		selector = React.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			RadioButtonList = React.createElement(RadioButtonList, {
				radioButtons = {
					{ label = localization.yesText },
					{ label = localization.noText },
				},
				elementSize = UDim2.new(1, 0, 0, 50),
				onActivated = onActivated,
				initialValue = initialValue,
				padding = UDim.new(0, 0),
				layoutOrder = 1,
			}),
		})
		text = localization.infoText
		color = theme.TextEmphasis.Color
	end

	return React.createElement(PartialPageModal, {
		title = title,
		screenSize = props.screenSize,
		onCloseClicked = function()
			props.onCloseClicked(dict[tostring(initialValue)])
		end,
		buttonStackProps = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated2,
						text = localization.continueText,
					},
				},
			},
			buttonHeight = 48,
			marginBetween = 6,
			forcedFillDirection = Enum.FillDirection.Vertical,
		},
	}, {
		ViewContainer = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 12),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, offset),
				PaddingBottom = UDim.new(0, 36),
			}),
			Header = header,
			Selector = selector,
			Description = React.createElement(StyledTextLabel, {
				text = text,
				fontStyle = font.CaptionBody,
				colorStyle = theme.TextDefault,
				size = UDim2.fromScale(1, 0),
				automaticSize = Enum.AutomaticSize.Y,
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Top,
				layoutOrder = 3,
			}),
			LearnMore = React.createElement("TextButton", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodySmall.Font),
				Size = UDim2.fromScale(1, 0),
				Text = localization.learnMoreText,
				TextColor3 = color,
				TextSize = font.CaptionBody.RelativeSize * font.BaseSize,
				TextTransparency = theme.TextEmphasis.Transparency,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				LayoutOrder = 4,
				[React.Event.Activated] = props.onLearnMoreClick,
			}),
		}),
	})
end

return DiscoverabilityOverlay