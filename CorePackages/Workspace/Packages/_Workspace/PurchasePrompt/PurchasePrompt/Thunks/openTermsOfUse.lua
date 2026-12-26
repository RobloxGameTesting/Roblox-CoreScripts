local Package = script.Parent.Parent
local parent = Package.Parent

local UpsellFlow = require(Package.Enums.UpsellFlow)
local getUpsellFlow = require(Package.NativeUpsell.getUpsellFlow)
local ExternalSettings = require(Package.Services.ExternalSettings)
local PlatformInterface = require(Package.Services.PlatformInterface)
local Thunk = require(Package.Thunk)
local AppPage = require(parent.RobloxAppEnums).AppPage
local Constants = require(Package.Misc.Constants)
local TermsOfUse = Constants.TermsOfUse
local AppContext = require(Package.Utils.AppContext)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

local list = {
	ExternalSettings,
	PlatformInterface,
}

local function openTermsOfUse(p)
	return Thunk.new(script.Name, list, function(_, externalSettings)
		local externalSettings2 = externalSettings[ExternalSettings]
		local platformInterface = externalSettings[PlatformInterface]

		local upsellFlow = getUpsellFlow(externalSettings2.getPlatform())
		if getAppFeaturePolicies().getShouldUseDMCCALegalDisclosureInApp() then
			if AppContext.get() == AppContext.Enum.IN_APP then
				p.navigate(AppPage.GenericWebPage, {
					detail = TermsOfUse.DMCCAUrl,
					extraProps = { title = "" },
				})
			else
				platformInterface.openTermsOfUseDMCCA()
			end
			return
		end

		if upsellFlow == UpsellFlow.Web then
			platformInterface.openTermsOfUse()
		end
	end)
end

return openTermsOfUse