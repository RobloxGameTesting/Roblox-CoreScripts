local Package = script.Parent.Parent
local RequestAvatarCreationFeePurchase = require(Package.Actions.RequestAvatarCreationFeePurchase)
local Promise = require(Package.Promise)
local Thunk = require(Package.Thunk)
local Network = require(Package.Services.Network)
local ExternalSettings = require(Package.Services.ExternalSettings)
local getBalanceInfo = require(Package.Network.getBalanceInfo)
local getAccountInfo = require(Package.Network.getAccountInfo)
local ErrorOccurred = require(Package.Actions.ErrorOccurred)
local getUnifiedPurchaseFlowEligibility = require(Package.Network.getUnifiedPurchaseFlowEligibility)
local resolvePromptState = require(script.Parent.resolvePromptState)

local list = {
	Network,
	ExternalSettings,
}

local function initiateAvatarCreationFeePurchase(player, p, p2, priceInRobux)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]
		local externalSettings = networks[ExternalSettings]

		object:dispatch(RequestAvatarCreationFeePurchase(p2, p))

		return Promise.all({
			accountInfo = getAccountInfo(network, externalSettings),
			balanceInfo = getBalanceInfo(network, externalSettings, true),
			isUserEligibleForUnifiedPurchaseFlow = getUnifiedPurchaseFlowEligibility(network),
		}):andThen(function(data)
			local v = {
				PriceInRobux = priceInRobux,
				Name = player.name,
				Description = player.description,
			}
			object:dispatch(
				resolvePromptState(
					v,
					data.accountInfo,
					data.balanceInfo,
					false,
					true,
					priceInRobux,
					data.isUserEligibleForUnifiedPurchaseFlow
				)
			)
		end)
			:catch(function(err)
				object:dispatch(ErrorOccurred(err))
			end)
	end)
end

return initiateAvatarCreationFeePurchase