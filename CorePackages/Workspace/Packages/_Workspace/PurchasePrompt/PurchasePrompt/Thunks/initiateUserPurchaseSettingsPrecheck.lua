local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local UpsellFlow = require(PurchasePrompt.Enums.UpsellFlow)
local Network = require(PurchasePrompt.Services.Network)
local checkUserPurchaseSettings = require(PurchasePrompt.Network.checkUserPurchaseSettings)
local getUpsellFlow = require(PurchasePrompt.NativeUpsell.getUpsellFlow)
local Analytics = require(PurchasePrompt.Services.Analytics)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local SetEconomicRestrictionError = require(PurchasePrompt.Actions.SetEconomicRestrictionError)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Thunk = require(PurchasePrompt.Thunk)
local initiatePurchasePrecheck = require(PurchasePrompt.Thunks.initiatePurchasePrecheck)

local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local PromptState = require(PurchasePrompt.Enums.PromptState)

local IAPExperience = require(parent.IAPExperience)
local CheckUserPurchaseSettingsFailureReason = IAPExperience.Enums.CheckUserPurchaseSettingsFailureReason

local mapCheckUserPurchaseSettingsFailureReasonToViolationType = IAPExperience.Utility.mapCheckUserPurchaseSettingsFailureReasonToViolationType
local EconomicRestrictionsViolationType = IAPExperience.Enums.EconomicRestrictionsViolationType

local list = {
	Analytics,
	Network,
	ExternalSettings,
}

local function validateResult(data): boolean -- 1 equivalent call inferred from this helper
	if data == nil then
		return false
	end

	local flag = data.isEligible == nil or data.failureReason == nil

	local mapped = mapCheckUserPurchaseSettingsFailureReasonToViolationType(data.failureReason)
	local hasExpirationTimeInMinutes = mapped ~= EconomicRestrictionsViolationType.None
		and data.expirationTimeInMinutes ~= nil

	if flag and not hasExpirationTimeInMinutes then
		return false
	end

	return true
end

local function initiateUserPurchaseSettingsPrecheck()
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local analytics = networks[Analytics]
		local externalSettings = networks[ExternalSettings]

		local studio = externalSettings.isStudio()

		if studio then
			return object:dispatch(initiatePurchasePrecheck())
		end

		local upsellFlow = getUpsellFlow(externalSettings.getPlatform())

		if upsellFlow == UpsellFlow.Web then
			return object:dispatch(initiatePurchasePrecheck())
		end

		return checkUserPurchaseSettings(network)
			:andThen(function(data)
				if validateResult(data) == false then -- inferred equivalent call
					return object:dispatch(ErrorOccurred(PurchaseError.UnknownFailure))
				end

				if data.isEligible == true then
					return object:dispatch(initiatePurchasePrecheck())
				end

				local mapped = mapCheckUserPurchaseSettingsFailureReasonToViolationType(data.failureReason)

				local flag = mapped ~= EconomicRestrictionsViolationType.None

				if data.failureReason == CheckUserPurchaseSettingsFailureReason.PurchaseNotEnabled then
					analytics.signalUserSettingEligibilityModal("PurchaseNotEnabled")
					return object:dispatch(SetPromptState(PromptState.EnablePurchaseVPCModal))
				elseif data.failureReason == CheckUserPurchaseSettingsFailureReason.SpendLimitExceeded then
					return object:dispatch(initiatePurchasePrecheck())
				elseif flag and data.expirationTimeInMinutes ~= nil then
					analytics.signalEconomicRestrictionError(
						mapped,
						data.expirationTimeInMinutes
					)
					object:dispatch(
						SetEconomicRestrictionError(
							mapped,
							data.expirationTimeInMinutes
						)
					)
					return object:dispatch(ErrorOccurred(PurchaseError.EconomicRestriction))
				end

				return object:dispatch(ErrorOccurred(PurchaseError.UnknownFailure))
			end)
			:catch(function(_)
				return object:dispatch(ErrorOccurred(PurchaseError.UnknownFailure))
			end)
	end)
end

return initiateUserPurchaseSettingsPrecheck