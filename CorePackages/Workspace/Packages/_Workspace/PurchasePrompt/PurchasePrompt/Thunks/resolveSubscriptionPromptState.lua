local Package = script.Parent.Parent

local SetPromptState = require(Package.Actions.SetPromptState)
local ErrorOccurred = require(Package.Actions.ErrorOccurred)
local SubscriptionPurchaseInfoReceived = require(Package.Actions.SubscriptionPurchaseInfoReceived)

local PromptState = require(Package.Enums.PromptState)
local PurchaseError = require(Package.Enums.PurchaseError)

local Thunk = require(Package.Thunk)

local function resolveSubscriptionPromptState(player)
	return Thunk.new(script.Name, nil, function(object, _)
		object:dispatch(SubscriptionPurchaseInfoReceived(player))

		if player.CanPurchase == false then
			return object:dispatch(ErrorOccurred(PurchaseError.AlreadySubscribed))
		end

		return object:dispatch(SetPromptState(PromptState.PromptSubscriptionPurchase))
	end)
end

return resolveSubscriptionPromptState