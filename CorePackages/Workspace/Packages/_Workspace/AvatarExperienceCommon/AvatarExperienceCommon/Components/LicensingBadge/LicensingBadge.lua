local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useEarlyIsFocused = require(parent.Navigation).useEarlyIsFocused

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local AXTooltip = AvatarExperienceUIKit.AXTooltipComponents.AXTooltip

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMarketplaceLicensingItemDetails = AvatarExperienceFlags.FFlagAXMarketplaceLicensingItemDetails
local FFlagAXMarketplaceLicensingItemCards = AvatarExperienceFlags.FFlagAXMarketplaceLicensingItemCards

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemLicenseType = AvatarExperienceModel.Enums.ItemLicenseType

local BadgeVariant = Foundation.Enums.BadgeVariant
local BadgeSize = Foundation.Enums.BadgeSize
local BadgeShape = Foundation.Enums.BadgeShape

local configs = {
	[ItemLicenseType.FirstParty] = {
		label = "Feature.Catalog.Label.LicensingOfficial",
		info = "Feature.Catalog.Label.LicensingOfficialInfo",
		passiveVariant = BadgeVariant.Contrast,
	},
	[ItemLicenseType.ThirdParty] = {
		label = "Feature.Catalog.Label.LicensingLicensed",
		info = "Feature.Catalog.Label.LicensingLicensedInfo",
		passiveVariant = BadgeVariant.OverMedia,
	},
}

local function PassiveLicensingBadge(props)
	local localization = useLocalization({ label = props.config.label })

	return React.createElement(Foundation.Badge, {
		text = localization.label,
		variant = props.config.passiveVariant,
		size = props.passiveSize or BadgeSize.Small,
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		testId = "LicensingBadge",
	})
end

local function InteractiveLicensingBadge(props)
	local tokens = useTokens()
	local isOpen, setIsOpen = React.useState(false)

	local localization = useLocalization({
		label = props.config.label,
		info = props.config.info,
	})

	local onActivated = React.useCallback(function()
		setIsOpen(function(flag)
			return not flag
		end)
	end, {})

	local onTooltipActivated = React.useCallback(function()
		setIsOpen(false)
	end, {})

	React.useImperativeHandle(props.dismissTooltipRef, function()
		return onTooltipActivated
	end, { onTooltipActivated })

	if FFlagAXMarketplaceLicensingItemDetails then
		local earlyIsFocused = useEarlyIsFocused()

		React.useEffect(function()
			if not earlyIsFocused then
				onTooltipActivated()
			end
		end, { earlyIsFocused, onTooltipActivated })
	end

	return React.createElement(Foundation.View, {
		tag = "auto-xy",
		LayoutOrder = props.LayoutOrder,
		onActivated = onActivated,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		testId = "LicensingBadge",
	}, {
		Badge = React.createElement(Foundation.Badge, {
			text = localization.label,
			variant = BadgeVariant.Standard,
			size = BadgeSize.Small,
			shape = BadgeShape.Box,
		}),
		Tooltip = React.createElement(AXTooltip, {
			isOpen = isOpen,
			popoverSide = props.popoverSide or "Bottom",
			tooltipText = localization.info,
			maxWidth = tokens.Size.Size_1200 * 3,
			onTooltipActivated = onTooltipActivated,
		}),
	})
end

local function LicensingBadge(props)
	local clone = table.clone(props)
	clone.config = configs[props.itemLicensingInfo.licenseType]

	if FFlagAXMarketplaceLicensingItemCards and props.isInteractive == false then
		return (React.createElement(PassiveLicensingBadge, clone))
	end
	return (React.createElement(InteractiveLicensingBadge, clone))
end

return React.memo(LicensingBadge)