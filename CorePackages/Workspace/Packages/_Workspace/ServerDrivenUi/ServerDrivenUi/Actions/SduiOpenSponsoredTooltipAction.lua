local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local localizeStrings = require(parent.Localization).localizeStrings
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local OpenInfoPeekView = require(parent.DiscoveryRouting).OpenInfoPeekView
local OpenCloseOnlyInteractiveAlert = require(parent.DiscoveryRouting).OpenCloseOnlyInteractiveAlert

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiResponsiveHelpers = SduiCoreSystem.SduiResponsiveHelpers

local function SduiOpenSponsoredTooltipAction(_, _, p)
	local dispatch = p.dependencies.dispatch
	local localization = p.dependencies.localization
	local localizeStrings2 = localizeStrings(localization, {
		SponsoredDisclosure = "CoreScripts.Ads.Label.SponsoredAdsDisclosureStatic",
		SponsoredTitle = "CoreScripts.Ads.Label.SponsoredAds",
	})

	local portraitOrientation = SduiResponsiveHelpers.isPortraitOrientation()
	local lastInputType = GetInputModeStore(false).getLastInputType(false)
	local sponsoredDisclosure = localizeStrings2.SponsoredDisclosure
	local sponsoredTitle = localizeStrings2.SponsoredTitle
	if lastInputType == Responsive.Input.Touch and portraitOrientation then
		dispatch(OpenInfoPeekView(sponsoredTitle, sponsoredDisclosure))
	else
		dispatch(OpenCloseOnlyInteractiveAlert(sponsoredTitle, sponsoredDisclosure, function()
			return dispatch(closeCentralOverlay())
		end))
	end
end

return SduiOpenSponsoredTooltipAction