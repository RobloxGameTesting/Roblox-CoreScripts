local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local IdentityIndicatorSize = require(Foundation.Enums.IdentityIndicatorSize)

local Icon = require(Foundation.Components.Icon)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useIdentityIndicatorVariants = require(script.Parent.useIdentityIndicatorVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local icon = BuilderIcons.Icon

local v = {
	size = IdentityIndicatorSize.Medium,
	isTrusted = false,
	isVerified = false,
	isPlus = false,
	isBuilder = false,
	testId = "--foundation-identity-indicator",
}

local list = {
	{ key = "Trusted", icon = icon.IndicatorCircleStar, testIdSuffix = "trusted" },
	{ key = "Verified", icon = icon.IndicatorVerifiedMono, testIdSuffix = "verified" },
	{ key = "Plus", icon = icon.IndicatorRobloxPlus, testIdSuffix = "plus" },
	{ key = "Builder", icon = icon.IndicatorTilt, testIdSuffix = "builder" },
}

local function IdentityIndicator(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local identityIndicatorVariants = useIdentityIndicatorVariants(tokens, result.size)

	local dict = {
		Trusted = result.isTrusted == true,
		Verified = result.isVerified == true,
		Plus = result.isPlus == true,
		Builder = result.isBuilder == true,
	}

	local children = {}
	for layoutOrder, item in list do
		if dict[item.key] then
			children[item.key] = React.createElement(Icon, {
				name = item.icon,
				size = identityIndicatorVariants.icon.size,
				style = identityIndicatorVariants.icon.style,
				LayoutOrder = layoutOrder,
				testId = `{result.testId}--{item.testIdSuffix}`,
			})
		end
	end

	if next(children) == nil then
		return nil
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = identityIndicatorVariants.container.tag,
			padding = identityIndicatorVariants.container.padding,
			ref = ref,
		}),
		children
	)
end

return React.memo(React.forwardRef(IdentityIndicator))