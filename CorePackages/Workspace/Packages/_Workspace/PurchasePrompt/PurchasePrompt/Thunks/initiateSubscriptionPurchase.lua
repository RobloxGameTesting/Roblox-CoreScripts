local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local HttpService = game:GetService("HttpService")
local Promise = require(PurchasePrompt.Promise)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local SetPurchaseFlowUUID = require(PurchasePrompt.Actions.SetPurchaseFlowUUID)

local RequestSubscriptionPurchase = require(PurchasePrompt.Actions.RequestSubscriptionPurchase)
local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local getSubscriptionPurchaseInfo = require(PurchasePrompt.Network.getSubscriptionPurchaseInfo)
local Network = require(PurchasePrompt.Services.Network)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local resolveSubscriptionPromptState = require(PurchasePrompt.Thunks.resolveSubscriptionPromptState)
local hasPendingRequest = require(PurchasePrompt.Utils.hasPendingRequest)
local Logging = require(parent.AppCommonLib).Logging
local Thunk = require(PurchasePrompt.Thunk)
local LoggingProtocol = require(parent.LoggingProtocol)

local FFlagEnablePurchaseFlowUUIDMigration = require(PurchasePrompt.Flags.FFlagEnablePurchaseFlowUUIDMigration)

local PurchaseFlowUUIDTelemetry = require(PurchasePrompt.Events.PurchaseFlowUUIDTelemetry)

local list = {
	Network,
	ExternalSettings,
}

local function initiateSubscriptionPurchase(player)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local externalSettings = networks[ExternalSettings]

		if FFlagEnablePurchaseFlowUUIDMigration then
			local guid = HttpService:GenerateGUID(false)
			object:dispatch(SetPurchaseFlowUUID(guid))

			LoggingProtocol.default:logRobloxTelemetryCounter(PurchaseFlowUUIDTelemetry.InitiatePurchaseCounter, 1, {
				method = "initiateSubscriptionPurchase",
			})
		end

		if hasPendingRequest(object:getState()) then
			return nil
		end

		object:dispatch(RequestSubscriptionPurchase(player))

		if externalSettings.getFlagOrder66() then
			object:dispatch(ErrorOccurred(PurchaseError.PurchaseDisabled))
			return nil
		end
		return getSubscriptionPurchaseInfo(network, player)
			:andThen(function(p)
				object:dispatch(resolveSubscriptionPromptState(p))
			end)
			:catch(function(err)
				object:dispatch(ErrorOccurred(err))
			end)
	end)
end

return initiateSubscriptionPurchase