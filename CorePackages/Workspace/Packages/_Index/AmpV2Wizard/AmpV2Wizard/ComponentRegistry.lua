local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")

local Types = require(AmpV2Wizard.Types)
local FFlagAmpV2WizardRetryAmp = require(AmpV2Wizard.Flags.FFlagAmpV2WizardRetryAmp)
local TextScreenNode = require(AmpV2Wizard.Nodes.TextScreenNode)
local OdpHandoffNode = require(AmpV2Wizard.Nodes.OdpHandoffNode)
local CreateOdpSessionNode = require(AmpV2Wizard.Nodes.CreateOdpSessionNode)
local PinEntryNode = require(AmpV2Wizard.Nodes.PinEntryNode)
local UserAgreementNode = require(AmpV2Wizard.Nodes.UserAgreementNode)
local AgreementConsentsNode = require(AmpV2Wizard.Nodes.AgreementConsentsNode)
local VerificationMethodSelectionNode = require(AmpV2Wizard.Nodes.VerificationMethodSelectionNode)
local SessionPollingNode = require(AmpV2Wizard.Nodes.SessionPollingNode)
local RedirectNode = require(AmpV2Wizard.Nodes.RedirectNode)
local RemoteParentRequestNode = require(AmpV2Wizard.Nodes.RemoteParentRequestNode)
local OdpAgeEstimationNode = require(AmpV2Wizard.Nodes.OdpAgeEstimationNode)
local OdpGovernmentIdNode = require(AmpV2Wizard.Nodes.OdpGovernmentIdNode)

local default = {
	TextScreen = { component = TextScreenNode },

	OdpHandoff = { component = OdpHandoffNode, fillsViewport = true },
	CreateOdpSession = { component = CreateOdpSessionNode, ownsLoadingState = true },
	PinEntry = { component = PinEntryNode, fillsViewport = true },
	UserAgreement = { component = UserAgreementNode, fillsViewport = true },
	AgreementConsents = { component = AgreementConsentsNode, fillsViewport = true },
	VerificationMethodSelection = {
		component = VerificationMethodSelectionNode,
		fillsViewport = true,
	},
	SessionPolling = { component = SessionPollingNode, ownsLoadingState = true },
	Redirect = { component = RedirectNode, ownsLoadingState = true },
	RemoteParentRequest = { component = RemoteParentRequestNode, ownsLoadingState = true },
	OdpAgeEstimation = {
		component = OdpAgeEstimationNode,
		ownsLoadingState = true,
	},
	OdpGovernmentId = {
		component = OdpGovernmentIdNode,
		ownsLoadingState = true,
	},
}

local ComponentRegistry = {}

ComponentRegistry.default = default

function ComponentRegistry.get(dict, key: string)
	local entry = dict[key]
	return if entry then entry.component else nil
end

function ComponentRegistry.ownsLoadingState(dict, key: string): boolean
	local entry = dict[key]
	return entry ~= nil and entry.ownsLoadingState == true
end

function ComponentRegistry.fillsViewport(dict, key: string): boolean
	local entry = dict[key]
	return entry ~= nil and entry.fillsViewport == true
end

function ComponentRegistry.capabilities(p)
	local v = p or default
	local result = {}
	for k in v do
		table.insert(result, k)
	end
	if FFlagAmpV2WizardRetryAmp and ComponentRegistry.get(v, "RemoteParentRequest") == RemoteParentRequestNode then
		table.insert(result, "RemoteParentRequestRetryAmp")
	end
	table.sort(result)
	return result
end

return ComponentRegistry