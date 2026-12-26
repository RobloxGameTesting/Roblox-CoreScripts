local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local InlineLayout = require(parent.InlineLayout)
local inlineLayout = InlineLayout.Components.InlineLayout
local LinkElement = InlineLayout.Components.InlineLayoutElements.LinkElement
local TextElement = InlineLayout.Components.InlineLayoutElements.TextElement
local RecycledInlineLayout = require(parent.RecycledInlineLayout)

local FFlagRecycledInlineLayoutLinkedText = require(parent.SharedFlags).FFlagRecycledInlineLayoutLinkedText

local isSupported = FFlagRecycledInlineLayoutLinkedText and RecycledInlineLayout.isSupported

local v = {
	disclosure = {
		"Feature.InExperienceShop.Description.RobuxPurchaseLegalDisclosure",
		termsLinkStart = "<a>",
		termsLinkEnd = "</a>",
	},
}

local function RobuxTermsDisclosure(props)
	local tokens = useTokens()
	local openWebView = useOpenWebView()
	local disclosure = useLocalization(v).disclosure

	local onActivated = React.useCallback(function()
		openWebView(UrlBuilder.static.about.terms(), "")
	end, { openWebView })

	local isMobile = props.isMobile == true
	local small = if isMobile then tokens.Typography.CaptionSmall else tokens.Typography.BodySmall
	local fontStyle = if isMobile then tokens.Typography.CaptionSmall else tokens.Typography.CaptionMedium
	local textStyle = if isMobile then tokens.Color.System.Neutral else tokens.Color.Content.Default
	local textStyle2 = if isMobile then tokens.Color.Content.Emphasis else textStyle

	local elements = React.useMemo(function()
		if not isSupported then
			return nil
		end
		local text, text2, text3 = string.match(disclosure, "^(.*)<a>(.*)</a>(.*)$")
		if text2 == nil then
			return {
				RecycledInlineLayout.Text({
					Text = disclosure,
					fontStyle = small,
					textStyle = textStyle,
				}),
			}
		end
		return {
			RecycledInlineLayout.Text({
				key = "leading",
				Text = text,
				fontStyle = small,
				textStyle = textStyle,
				testId = "RobuxTermsDisclosure-LeadingText",
			}),
			RecycledInlineLayout.Link({
				key = "RobuxTermsDisclosure-TermsLink",
				onActivated = onActivated,
				testId = "RobuxTermsDisclosure-TermsLink",
			}, {
				RecycledInlineLayout.Text({
					Text = text2,
					fontStyle = fontStyle,
					textStyle = textStyle2,
					testId = "RobuxTermsDisclosure-TermsLinkText",
				}),
			}),
			RecycledInlineLayout.Text({
				key = "trailing",
				Text = text3,
				fontStyle = small,
				textStyle = textStyle,
			}),
		}
	end, { disclosure, small, fontStyle, textStyle, textStyle2, onActivated })

	local elements2 = React.useMemo(function()
		local text, text2, text3 = string.match(disclosure, "^(.*)<a>(.*)</a>(.*)$")
		if text2 == nil then
			return {
				TextElement.new({
					Text = disclosure,
					fontStyle = small,
					textStyle = textStyle,
				}),
			}
		end

		return {
			TextElement.new({
				Text = text,
				fontStyle = small,
				textStyle = textStyle,
				testId = "RobuxTermsDisclosure-LeadingText",
			}),
			LinkElement.new({
				TextElement.new({
					Text = text2,
					fontStyle = fontStyle,
					textStyle = textStyle2,
					testId = "RobuxTermsDisclosure-TermsLinkText",
				}),
			}, {
				key = "RobuxTermsDisclosure-TermsLink",
				onActivated = onActivated,
			}),
			TextElement.new({
				Text = text3,
				fontStyle = small,
				textStyle = textStyle,
			}),
		}
	end, { disclosure, small, fontStyle, textStyle, textStyle2, onActivated })

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		testId = "RobuxTermsDisclosure",
		LayoutOrder = props.LayoutOrder,
	}, {
		Layout = if elements
			then React.createElement(RecycledInlineLayout.InlineLayout, { elements = elements })
			else React.createElement(inlineLayout, { Elements = elements2 }),
	})
end

return React.memo(RobuxTermsDisclosure)