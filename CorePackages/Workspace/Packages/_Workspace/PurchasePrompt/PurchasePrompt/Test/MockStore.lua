local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Rodux = PurchasePromptDeps.Rodux

local Reducer = require(PurchasePrompt.Reducers.Reducer)
local ABTest = require(PurchasePrompt.Services.ABTest)
local Network = require(PurchasePrompt.Services.Network)
local Analytics = require(PurchasePrompt.Services.Analytics)
local PlatformInterface = require(PurchasePrompt.Services.PlatformInterface)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local Thunk = require(PurchasePrompt.Thunk)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)

local MockStore = {}

function MockStore.getMockPurchaseFlow(player)
	return player or PurchaseFlow.Product
end

function MockStore.getMockNativeUpsell(_: string?, _: string?, _: number?)
	return {
		robuxProductId = "testRobuxProductId",
		productId = "testProductId",
		robuxPurchaseAmount = 500,
	}
end

function MockStore.getMockRobuxUpsellSuggestions(products)
	return {
		products = products or {
			{
				providerId = "testRobuxProductId",
				productId = "testProductId",
				robuxAmount = 500,
				robuxAmountBeforeBonus = 450,
				price = "4.99",
			},
		},
		selection = 1,
	}
end

function MockStore.getMockStore()
	local abTest = ABTest.new()
	local network = Network.new()
	local analytics = Analytics.new()
	local platformInterface = PlatformInterface.new()
	local externalSettings = ExternalSettings.new()

	return Rodux.Store.new(Reducer, {}, {
		Thunk.middleware({
			[ABTest] = abTest,
			[Network] = network,
			[Analytics] = analytics,
			[PlatformInterface] = platformInterface,
			[ExternalSettings] = externalSettings,
		}),
	})
end

return MockStore