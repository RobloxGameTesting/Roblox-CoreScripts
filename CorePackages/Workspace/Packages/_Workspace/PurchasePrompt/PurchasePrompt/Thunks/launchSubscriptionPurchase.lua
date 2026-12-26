local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local SetEconomicRestrictionError = require(PurchasePrompt.Actions.SetEconomicRestrictionError)
local PurchaseCompleteRecieved = require(PurchasePrompt.Actions.PurchaseCompleteRecieved)
local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local performSubscriptionPurchase = require(PurchasePrompt.Network.performSubscriptionPurchase)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local Network = require(PurchasePrompt.Services.Network)
local Thunk = require(PurchasePrompt.Thunk)
local hideWindow = require(PurchasePrompt.Thunks.hideWindow)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local IAPExperience = require(parent.IAPExperience)
local isErrorReasonPrefixWithEconomicRestrictions = IAPExperience.Utility.isErrorReasonPrefixWithEconomicRestrictions
local parseErrorReasonToEconomicRestriction = IAPExperience.Utility.parseErrorReasonToEconomicRestriction

local list = {
	ExternalSettings,
	Network,
}

local function launchSubscriptionPurchase(player)
	return Thunk.new(script.Name, list, function(object, externalSettings)
		local externalSettings2 = externalSettings[ExternalSettings]
		local network = externalSettings[Network]

		if externalSettings2.isStudio() then
			object:dispatch(PurchaseCompleteRecieved())
			object:dispatch(hideWindow())
			return nil
		end

		performSubscriptionPurchase(network, object:getState().promptRequest.id, player):catch(
			function(err)
				if isErrorReasonPrefixWithEconomicRestrictions(err) then
					local errorReasonToEconomicRestriction = parseErrorReasonToEconomicRestriction(err)
					object:dispatch(
						SetEconomicRestrictionError(
							errorReasonToEconomicRestriction.violationType,
							errorReasonToEconomicRestriction.timeoutMinutes
						)
					)
					object:dispatch(ErrorOccurred(PurchaseError.EconomicRestriction))
				else
					object:dispatch(ErrorOccurred(err))
				end
			end
		)
		object:dispatch(SetPromptState(PromptState.UpsellInProgress))
		object:dispatch(hideWindow())
		return nil
	end)
end

return launchSubscriptionPurchase