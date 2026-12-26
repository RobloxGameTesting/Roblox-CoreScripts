local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = UIBlox.Core.Style.useStyle
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local getPartialPageModalMiddleContentWidth = UIBlox.App.Dialog.Modal.getPartialPageModalMiddleContentWidth
local mergeProps = require(PhoneUpsell.Utils.mergeProps)

local function noOp() end

local v = {
	onClose = noOp,
	isButtonDisabled = false,
	onExtraButtonClick = noOp,
	isExtraButtonDisabled = false,
}

local function getButtonStackProps(
	text: string,
	onActivated,
	isDisabled: boolean,
	text2: string,
	onActivated2,
	isDisabled2: boolean
)
	local buttons = {
		{
			buttonType = ButtonType.PrimarySystem,
			props = {
				onActivated = onActivated,
				text = text,
				isDisabled = isDisabled,
			},
		},
	}
	if text2 and text2 ~= "" then
		table.insert(buttons, 1, {
			buttonType = ButtonType.Secondary,
			props = {
				onActivated = onActivated2,
				text = text2,
				isDisabled = isDisabled2,
			},
		})
	end
	return {
		buttonHeight = 48,
		forcedFillDirection = Enum.FillDirection.Vertical,
		buttons = buttons,
	}
end

local function EntryView(p)
	local mergedProps = mergeProps(v, p)

	local partialPageModalMiddleContentWidth = getPartialPageModalMiddleContentWidth(mergedProps.screenSize.X)

	local keys = {
		titleKey = mergedProps.titleKey,
		descriptionKey = mergedProps.descriptionKey,
		buttonKey = mergedProps.buttonKey,
	}
	if mergedProps.extraButtonKey and mergedProps.extraButtonKey ~= "" then
		keys.extraButtonKey = mergedProps.extraButtonKey
	end

	local style = useStyle()
	useLocalization(keys)

	local config = {
		titleKey = "Before you leave",
		descriptionKey = "This experience would be even more exciting with Voice Chat turned on. Unlock now before your next session.",
		buttonKey = "Unlock voice chat",
		extraButtonKey = "Leave experience",
	}

	local baseSize = style.Font.BaseSize

	return React.createElement(PartialPageModal, {
		title = config.titleKey,
		screenSize = mergedProps.screenSize,
		buttonStackProps = getButtonStackProps(
			config.buttonKey,
			mergedProps.onButtonClick,
			mergedProps.isButtonDisabled,
			config.extraButtonKey,
			mergedProps.onExtraButtonClick,
			mergedProps.isExtraButtonDisabled
		),
		onCloseClicked = mergedProps.onClose,
	}, {
		Middle = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			ContentPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 24),
			}),
			ListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 6),
			}),
			BodyText = React.createElement("TextLabel", {
				LayoutOrder = 0,
				BackgroundTransparency = 1,
				Text = config.descriptionKey,
				TextSize = baseSize,
				TextColor3 = style.Theme.TextDefault.Color,
				TextTransparency = style.Theme.TextDefault.Transparency,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				Size = UDim2.new(0, partialPageModalMiddleContentWidth, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				RichText = true,
			}),
		}),
	})
end

return EntryView