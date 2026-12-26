local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize

local BuilderIcons = require(parent.BuilderIcons)
local IconVariant = BuilderIcons.IconVariant

local useDesignTokens = require(parent.Style).useDesignTokens

local useProfileInsightsToIconsAndTexts = require(script.Parent.useProfileInsightsToIconsAndTexts)

local function SocialMetadataIconsAndTextsSection(data)
	local profileInsightsToIconsAndTexts = useProfileInsightsToIconsAndTexts(data.profileInsightIconItems)

	local designTokens = useDesignTokens()
	local tokens = useTokens()

	local callback = React.useCallback(function(p, layoutOrder)
		return React.createElement(View, {
			tag = "auto-xy size-0 row align-y-center gap-xsmall padding-x-xsmall",
			LayoutOrder = layoutOrder,
		}, {
			Icon = React.createElement(Icon, {
				name = p.icon,
				size = IconSize.XSmall,
				LayoutOrder = 1,
				variant = IconVariant.Filled,
			}),
			Text = React.createElement(Text, {
				tag = "auto-xy size-0 text-align-x-left text-truncate-end text-body-medium",
				Text = p.text,
				LayoutOrder = 2,
			}),
		})
	end, { designTokens, tokens })

	local list = {}
	for k, profileInsightsToIconsAndText in pairs(profileInsightsToIconsAndTexts) do
		local result = callback(profileInsightsToIconsAndText, k)
		table.insert(list, result)
	end

	return React.useMemo(function()
		return React.createElement(View, {
			tag = {
				["row auto-y size-full-0 wrap align-x-left"] = true,
				["gap-xsmall"] = data.isVerticallyConstrained,
				["gap-small"] = not data.isVerticallyConstrained,
			},
			LayoutOrder = data.layoutOrder,
		}, list)
	end, { data.profileInsightIconItems, list })
end

return SocialMetadataIconsAndTextsSection