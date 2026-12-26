local Ads = script:FindFirstAncestor("Ads")
local parent = Ads.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local IconWithTooltip = require(parent.AppBlox).IconWithTooltip

local function SponsoredTooltipHover(p)
	local localization = useLocalization({ SponsoredDisclosure = "CoreScripts.Ads.Label.SponsoredAdsDisclosureStatic" })
	return React.createElement(
		IconWithTooltip,
		Cryo.Dictionary.join(p, {
			hoverText = localization.SponsoredDisclosure,
			triggerPointName = "SponsoredTooltip",
		})
	)
end

return SponsoredTooltipHover