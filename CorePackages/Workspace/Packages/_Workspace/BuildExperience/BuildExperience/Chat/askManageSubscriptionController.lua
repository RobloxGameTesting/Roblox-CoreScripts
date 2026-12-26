local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local DeveloperSubscription = require(parent.DataHydration.DeveloperSubscription)
local Promise = require(parent.Promise)

local FFlagBuildExperienceManageMonetizationTool = require(parent.SharedFlags).FFlagBuildExperienceManageMonetizationTool

local chatTypes = require(script.Parent.chatTypes)
local localToolOverlay = require(script.Parent.localToolOverlay)
local createManageSubscriptionStore = require(script.Parent.createManageSubscriptionStore)
local createMonetizationToolController = require(script.Parent.createMonetizationToolController)
local toolControllerUtils = require(script.Parent.toolControllerUtils)

local ProductStatusType = DeveloperSubscription.ProductStatusType
local productTypes = {
	consumable = DeveloperSubscription.DeveloperSubscriptionProductType.Consumable,
	currency = DeveloperSubscription.DeveloperSubscriptionProductType.Currency,
	durable = DeveloperSubscription.DeveloperSubscriptionProductType.Durable,
}

local manageSubscriptionStore

local function getStore() -- 6 equivalent calls inferred from this helper
	if manageSubscriptionStore == nil then
		manageSubscriptionStore = createManageSubscriptionStore()
	end
	return manageSubscriptionStore
end

local function deletionResult(id: string, p)
	if p == nil or p.productStatusType == ProductStatusType.Deleted then
		return { id = id, deleted = true }
	end

	return {
		id = id,
		deleted = false,
		deletionAccepted = true,
		productStatusType = p.productStatusType,
	}
end

local v = {
	tool = if FFlagBuildExperienceManageMonetizationTool
		then CreatorAgentChat.StudioManageMonetizationTool.forKind("subscription")
		else CreatorAgentChat.StudioManageSubscriptionTool,
	itemKind = "subscription",
	resultKey = "subscription",
	list = function(p: number)
		return getStore().list(p):andThen(function(data) -- inferred equivalent call
			return {
				count = #data.developerSubscriptions,
				subscriptions = data.developerSubscriptions,
				nextCursor = data.nextCursor,
				truncated = data.isIncomplete == true,
			}
		end, function(data)
			if typeof(data) == "table" and data.code == "IncompleteDeveloperSubscriptionList" then
				return {
					count = #data.developerSubscriptions,
					subscriptions = data.developerSubscriptions,
					nextCursor = data.nextCursor,
					truncated = true,
					truncatedReason = data.message,
				}
			end
			return Promise.reject(data)
		end)
	end,
	mutate = function(p: number, data)
		local subscriptionId = data.subscriptionId
		if data.action == "create" then
			return toolControllerUtils.withGeneratedImage(
				data.imageAssetId,
				"The subscription image could not be loaded. No subscription was created.",
				function(imageFile)
					return getStore().create(p, { -- inferred equivalent call
						name = data.name,
						description = data.description,
						productType = productTypes[data.productType],
						currencyType = DeveloperSubscription.CurrencyType.Robux,
						priceInRobux = data.priceInRobux,
						isRegionalPricingEnabled = true,
						imageFile = imageFile,
					})
				end
			)
		elseif data.action == "update" then
			return toolControllerUtils.withGeneratedImage(
				data.imageAssetId,
				"The subscription image could not be loaded. No changes were made.",
				function(imageFile)
					return getStore().update(p, subscriptionId, { -- inferred equivalent call
						description = data.description,
						currencyType =
							if data.priceInRobux ~= nil then DeveloperSubscription.CurrencyType.Robux else nil,

						priceInRobux = data.priceInRobux,
						isRegionalPricingEnabled = if data.priceInRobux ~= nil then true else nil,
						imageFile = imageFile,
					})
				end
			)
		elseif data.action == "activate" then
			return getStore().activate(p, subscriptionId) -- inferred equivalent call
		elseif data.action == "deactivate" then
			return getStore().deactivate(p, subscriptionId, data.cancelRenewals == true) -- inferred equivalent call
		elseif data.action == "delete" then
			return getStore().delete(p, subscriptionId):andThen(function(p) -- inferred equivalent call
				return deletionResult(subscriptionId, p)
			end)
		end
		return Promise.reject({ errorMessage = ("Unsupported action '%s'."):format(tostring(data.action)) })
	end,
	itemIdOf = function(p)
		return p.subscriptionId
	end,
	cardFields = function(data)
		return {
			productType = data.productType,
			cancelRenewals = data.cancelRenewals,
			imageAssetId = data.imageAssetId,
		}
	end,
}

return function(p, p2, p3, p4)
	return createMonetizationToolController(v, p, p2, p3, p4)
end