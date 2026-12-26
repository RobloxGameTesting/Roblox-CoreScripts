local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BannerContextPresentation = require(Foundation.Enums.BannerContextPresentation)
local BannerContextVariant = require(Foundation.Enums.BannerContextVariant)
local InternalNotice = require(Foundation.Components.InternalNotice)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useBannerContextVariants = require(script.Parent.useBannerContextVariants)

local v = {
	variant = BannerContextVariant.Standard,
	presentation = BannerContextPresentation.Inline,
	testId = "--foundation-banner-context",
}

local function BannerContext(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local variantProps = useBannerContextVariants(tokens, result.presentation, result.variant)

	return React.createElement(
		InternalNotice,
		withCommonProps(result, {
			text = result.text,
			icon = result.icon,
			link = result.link,
			onClose = result.onClose,
			truncation = true,
			variantProps = variantProps,
			ref = ref,
		})
	)
end

return React.memo(React.forwardRef(BannerContext))