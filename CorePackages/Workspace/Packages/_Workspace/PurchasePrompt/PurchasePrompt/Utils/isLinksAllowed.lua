local Package = script.Parent.Parent
local parent = Package.Parent

local UserInputService = game:GetService("UserInputService")

local UpsellFlow = require(Package.Enums.UpsellFlow)
local getUpsellFlow = require(Package.NativeUpsell.getUpsellFlow)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

return function(): boolean
	local platform = UserInputService:GetPlatform()
	local upsellFlow = getUpsellFlow(platform)
	if getAppFeaturePolicies().getShouldUseDMCCALegalDisclosureInApp() then
		return true
	end
	return upsellFlow == UpsellFlow.Web
end