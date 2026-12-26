local CorePackages = game:GetService("CorePackages")
local Chrome = script:FindFirstAncestor("Chrome")

local InExperienceAppChatModal = require(CorePackages.Workspace.Packages.AppChat.InExperienceAppChatModal)
local PolicyProvider = require(CorePackages.Packages.PolicyProvider)
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local registerPartyIntegration = require(script.Parent.registerPartyIntegration)

local Service = require(Chrome.Service)
local isConnectUnibarEnabled = require(Chrome.Integrations.Connect.isConnectUnibarEnabled)
local isConnectDropdownEnabled = require(Chrome.Integrations.Connect.isConnectDropdownEnabled)

local GetFFlagIsSquadEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagIsSquadEnabled

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")

local function canAccessParty() -- 1 equivalent call inferred from this helper
	return UniversalAppPolicy.getAppFeaturePolicies().getCanAccessParty()
end

local function shouldEnableIntegrationForParty() -- 1 equivalent call inferred from this helper
	return GetFFlagIsSquadEnabled() and canAccessParty() and isConnectDropdownEnabled() -- inferred equivalent call
end

local partyIntegration
local fn

local function updatePartyIntegration(flag)
	if not partyIntegration then
		partyIntegration = registerPartyIntegration(
			"party_entrypoint",
			if flag then Service.AvailabilitySignal.Pinned else Service.AvailabilitySignal.Unavailable
		)
	end

	if flag then
		if InExperienceAppChatModal.default.currentSquadId ~= "" then
			partyIntegration.availability:pinned()
		end

		if not fn then
			local eventConnection = InExperienceAppChatModal.default.currentSquadIdSignal.Event:Connect(function(kind)
				if kind == "" then
					partyIntegration.availability:unavailable()
				else
					partyIntegration.availability:pinned()
				end
			end)
			fn = function()
				eventConnection:Disconnect()
			end
		end
	else
		partyIntegration.availability:unavailable()

		if fn then
			fn()
			fn = nil
		end
	end
end

local function handlePolicyUpdate() -- 1 equivalent call inferred from this helper
	updatePartyIntegration(shouldEnableIntegrationForParty()) -- inferred equivalent call
end

if isConnectUnibarEnabled() then
	handlePolicyUpdate() -- inferred equivalent call
	memStorageService.onPolicyChanged(handlePolicyUpdate)
end

return partyIntegration