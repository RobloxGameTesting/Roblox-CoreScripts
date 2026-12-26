local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local React = require(parent.React)

local Constants = require(InterventionShared.Utils.Constants)
local Types = require(InterventionShared.Utils.Types)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local InlineLayout = require(parent.InlineLayout)
local inlineLayout = InlineLayout.Components.InlineLayout
local LinkElement = InlineLayout.Components.InlineLayoutElements.LinkElement
local TextElement = InlineLayout.Components.InlineLayoutElements.TextElement

local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagUFRSupportDisclaimerVariant = require(InterventionShared.Flags.FFlagUFRSupportDisclaimerVariant)

local v = { name = "u", attributes = {} }
local dict = {
	SendFeedback = "Feature.UniversalFeatureRestrictions.Generic.Disclaimer.SendFeedback",
	SendAppeal = "Feature.UniversalFeatureRestrictions.Generic.Disclaimer.SendAppeal",
}

local function InlineAppealLink(props)
	local tokens = useTokens()
	local v2
	if FFlagUFRSupportDisclaimerVariant and props.disclaimerVariant then
		v2 = dict[props.disclaimerVariant]
	end

	local disclaimer = useLocalization({
		disclaimer = {
			v2 or Constants.localizationKeys.DisclaimerText,
			startLink = "<a>",
			endLink = "</a>",
		},
	}).disclaimer

	local bodyMedium = tokens.Typography.BodyMedium
	local default = tokens.Color.Content.Default

	local text, text2, text3 = disclaimer:match("^(.*)<a>(.*)</a>(.*)$")
	local elements = {
		TextElement.new({
			Text = text,
			fontStyle = bodyMedium,
			textStyle = default,
		}),
		LinkElement.new({
			TextElement.new({
				Text = text2,
				EngineTags = { v },
				fontStyle = bodyMedium,
				testId = "inline-appeal-link-action-text",
				textStyle = default,
			}),
		}, {
			key = "inline-appeal-link-action",
			onActivated = props.onActivated,
		}),
		TextElement.new({
			Text = text3,
			fontStyle = bodyMedium,
			textStyle = default,
		}),
	}

	local state, setState = React.useBinding(0)
	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		testId = "inline-appeal-link",
		LayoutOrder = props.LayoutOrder,
		sizeConstraint = {
			MinSize = state:map(function(y: number)
				return Vector2.new(0, y)
			end),
		},
	}, {
		MeasuredLayout = React.createElement(View, {
			tag = "size-full-0 auto-y",
			onAbsoluteSizeChanged = function(guiObject)
				setState(guiObject.AbsoluteSize.Y)
			end,
		}, {
			Layout = React.createElement(inlineLayout, { Elements = elements }),
		}),
	})
end

return React.memo(InlineAppealLink)