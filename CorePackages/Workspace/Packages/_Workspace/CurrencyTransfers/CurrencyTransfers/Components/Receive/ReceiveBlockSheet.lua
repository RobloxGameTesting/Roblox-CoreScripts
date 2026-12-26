local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)

local TransferFAEBlockSheet = require(CurrencyTransfers.Components.Generic.TransferFAEBlockSheet)
local VPCBlockContainer = require(CurrencyTransfers.Components.Generic.VPCBlockContainer)

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)

local AmpWizardTransferConstants = require(CurrencyTransfers.Constants.AmpWizardTransferConstants)

local function ReceiveBlockSheet(_)
	local transferStore = useTransferStore()
	local direction = transferStore.getDirection(false)
	local ampRecourseActions = transferStore.getAmpRecourseActions(false)
	local ampFeatureCheck = transferStore.getAmpFeatureCheck(false)

	local flag = false
	local flag2 = false
	if ampRecourseActions then
		for _, ampRecourseAction in ipairs(ampRecourseActions) do
			if
				ampRecourseAction == AmpWizardTransferConstants.RECOURSE_ID_VERIFICATION
				or ampRecourseAction == AmpWizardTransferConstants.RECOURSE_AGE_ESTIMATION
			then
				flag = true
			elseif
				ampRecourseAction == AmpWizardTransferConstants.RECOURSE_PARENT_LINK
				or ampRecourseAction == AmpWizardTransferConstants.RECOURSE_PARENT_CONSENT
			then
				flag2 = true
			end
		end
	end

	if flag and direction then
		return React.createElement(TransferFAEBlockSheet, {
			direction = direction,
			ampRecourseActions = ampRecourseActions,
			ampFeatureCheck = ampFeatureCheck,
		})
	end

	if flag2 and direction then
		return React.createElement(VPCBlockContainer, {
			direction = direction,
			ampRecourseActions = ampRecourseActions,
			ampFeatureCheck = ampFeatureCheck,
		})
	end

	return React.createElement(React.Fragment)
end

return ReceiveBlockSheet