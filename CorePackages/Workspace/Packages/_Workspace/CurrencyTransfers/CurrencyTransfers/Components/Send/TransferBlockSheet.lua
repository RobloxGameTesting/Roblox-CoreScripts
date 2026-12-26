local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)

local TransferFAEBlockSheet = require(CurrencyTransfers.Components.Generic.TransferFAEBlockSheet)
local SubscriptionUpsellContainer = require(CurrencyTransfers.Components.Generic.SubscriptionUpsellContainer)
local VPCBlockContainer = require(CurrencyTransfers.Components.Generic.VPCBlockContainer)

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)

local AmpWizardTransferConstants = require(CurrencyTransfers.Constants.AmpWizardTransferConstants)

local function TransferBlockSheet(_)
	local transferStore = useTransferStore()
	local direction = transferStore.getDirection(false)
	local ampRecourseActions = transferStore.getAmpRecourseActions(false)
	local ampFeatureCheck = transferStore.getAmpFeatureCheck(false)

	local flag = false
	local flag2 = false
	local flag3 = false
	if ampRecourseActions then
		for _, ampRecourseAction in ipairs(ampRecourseActions) do
			if ampRecourseAction == AmpWizardTransferConstants.RECOURSE_PLUS_SUBSCRIPTION then
				flag = true
			elseif
				ampRecourseAction == AmpWizardTransferConstants.RECOURSE_ID_VERIFICATION
				or ampRecourseAction == AmpWizardTransferConstants.RECOURSE_AGE_ESTIMATION
			then
				flag2 = true
			elseif
				ampRecourseAction == AmpWizardTransferConstants.RECOURSE_PARENT_LINK
				or ampRecourseAction == AmpWizardTransferConstants.RECOURSE_PARENT_CONSENT
			then
				flag3 = true
			end
		end
	end

	local v = {
		direction = direction,
		ampRecourseActions = ampRecourseActions,
		ampFeatureCheck = ampFeatureCheck,
	}

	if flag and direction then
		return React.createElement(SubscriptionUpsellContainer, {
			direction = v.direction,
			ampRecourseActions = v.ampRecourseActions,
			ampFeatureCheck = v.ampFeatureCheck,
		})
	end

	if flag2 and direction then
		return React.createElement(TransferFAEBlockSheet, {
			direction = v.direction,
			ampRecourseActions = v.ampRecourseActions,
			ampFeatureCheck = v.ampFeatureCheck,
		})
	end

	if flag3 and direction then
		return React.createElement(VPCBlockContainer, {
			direction = v.direction,
			ampRecourseActions = v.ampRecourseActions,
			ampFeatureCheck = v.ampFeatureCheck,
		})
	end

	return React.createElement(React.Fragment)
end

return TransferBlockSheet