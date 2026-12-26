local Package = script.Parent.Parent

local SetPromptState = require(Package.Actions.SetPromptState)
local PromptState = require(Package.Enums.PromptState)
local PurchaseWarning = require(Package.Enums.PurchaseWarning)
local launchRobuxUpsell = require(Package.Thunks.launchRobuxUpsell)
local Thunk = require(Package.Thunk)

local function resolvePurchasePrecheck(player)
	return Thunk.new(script.Name, {}, function(object, _)
		if player == PurchaseWarning.U13PaymentModal then
			return object:dispatch(SetPromptState(PromptState.U13PaymentModal))
		elseif player == PurchaseWarning.U13MonthlyThreshold1Modal then
			return object:dispatch(SetPromptState(PromptState.U13MonthlyThreshold1Modal))
		elseif player == PurchaseWarning.RequireEmailVerification then
			return object:dispatch(SetPromptState(PromptState.RequireEmailVerification))
		elseif player == PurchaseWarning.U13MonthlyThreshold2Modal then
			return object:dispatch(SetPromptState(PromptState.U13MonthlyThreshold2Modal))
		elseif player == PurchaseWarning.ParentalConsentWarningPaymentModal13To17 then
			return object:dispatch(SetPromptState(PromptState.ParentalConsentWarningPaymentModal13To17))
		end

		return object:dispatch(launchRobuxUpsell())
	end)
end

return resolvePurchasePrecheck