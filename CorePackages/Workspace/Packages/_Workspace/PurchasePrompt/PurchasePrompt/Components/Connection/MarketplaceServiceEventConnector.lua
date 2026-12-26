local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local ErrorOccurred = require(PurchasePrompt.Actions.ErrorOccurred)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local completePurchase = require(PurchasePrompt.Thunks.completePurchase)
local initiatePurchase = require(PurchasePrompt.Thunks.initiatePurchase)
local initiateBundlePurchase = require(PurchasePrompt.Thunks.initiateBundlePurchase)
local initiateSubscriptionPurchase = require(PurchasePrompt.Thunks.initiateSubscriptionPurchase)
local connectToStore = require(PurchasePrompt.connectToStore)

local ExternalEventConnection = require(script.Parent.ExternalEventConnection)

local GetFFlagEnablePromptPurchaseRequestedV2 = require(PurchasePrompt.Flags.GetFFlagEnablePromptPurchaseRequestedV2)
local GetFFlagEnablePromptPurchaseRequestedV2Take2 = require(PurchasePrompt.Flags.GetFFlagEnablePromptPurchaseRequestedV2Take2)
local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs
local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum

local FFlagEnablePromptRobloxSubscriptionPurchaseBinding = require(PurchasePrompt.Flags.FFlagEnablePromptRobloxSubscriptionPurchaseBinding)

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(PurchasePrompt.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName

local function marketplaceServiceEventConnector(props)
	local onPurchaseRequest = props.onPurchaseRequest
	local onPurchaseRequestV2 = props.onPurchaseRequestV2
	local onProductPurchaseRequest = props.onProductPurchaseRequest
	local onPurchaseGamePassRequest = props.onPurchaseGamePassRequest
	local onServerPurchaseVerification = props.onServerPurchaseVerification
	local onBundlePurchaseRequest = props.onBundlePurchaseRequest
	local onPremiumPurchaseRequest = props.onPremiumPurchaseRequest
	local onRobloxPurchaseRequest = props.onRobloxPurchaseRequest
	local onPromptCollectiblesPurchaseRequest = props.onPromptCollectiblesPurchaseRequest
	local onSubscriptionPurchaseRequest = props.onSubscriptionPurchaseRequest
	local onCollectibleBundlePurchaseRequest = props.onCollectibleBundlePurchaseRequest
	local onRobloxSubscriptionPurchaseRequest = props.onRobloxSubscriptionPurchaseRequest
	local onVIPServerPurchaseRequest = props.onVIPServerPurchaseRequest

	local function checkNewEventExists()
		return MarketplaceService.PromptPurchaseRequestedV2
	end

	local element
	if
		GetFFlagEnablePromptPurchaseRequestedV2()
		or GetFFlagEnablePromptPurchaseRequestedV2Take2() and pcall(checkNewEventExists)
	then
		element = Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptPurchaseRequestedV2,
			callback = onPurchaseRequestV2,
		})
	else
		element = Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptPurchaseRequested,
			callback = onPurchaseRequest,
		})
	end

	local function checkPromptCollectiblesPurchaseRequestedEventExists()
		return MarketplaceService.PromptCollectiblesPurchaseRequested
	end
	local element2
	if pcall(checkPromptCollectiblesPurchaseRequestedEventExists) then
		element2 = Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptCollectiblesPurchaseRequested,
			callback = onPromptCollectiblesPurchaseRequest,
		})
	end

	local function checkCollectibleBundlePurchaseEventExists()
		return MarketplaceService.PromptCollectibleBundlePurchaseRequested
	end

	local element3
	if pcall(checkCollectibleBundlePurchaseEventExists) then
		element3 = Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptCollectibleBundlePurchaseRequested,
			callback = onCollectibleBundlePurchaseRequest,
		})
	end

	local element4
	if FFlagLuaAppsEnablePromptVIPServerPurchase then
		element4 = Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptVIPServerPurchaseRequested,
			callback = onVIPServerPurchaseRequest,
		})
	end

	return Roact.createFragment({
		element,
		element2,
		element3,
		element4,
		RobloxPurchase = Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptRobloxPurchaseRequested,
			callback = onRobloxPurchaseRequest,
		}),
		Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptProductPurchaseRequested,
			callback = onProductPurchaseRequest,
		}),
		Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptGamePassPurchaseRequested,
			callback = onPurchaseGamePassRequest,
		}),
		Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.ServerPurchaseVerification,
			callback = onServerPurchaseVerification,
		}),
		Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptBundlePurchaseRequested,
			callback = onBundlePurchaseRequest,
		}),
		Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptPremiumPurchaseRequested,
			callback = onPremiumPurchaseRequest,
		}),
		Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptSubscriptionPurchaseRequested,
			callback = onSubscriptionPurchaseRequest,
		}),
		if FFlagEnablePromptRobloxSubscriptionPurchaseBinding then Roact.createElement(ExternalEventConnection, {
			event = MarketplaceService.PromptRobloxSubscriptionPurchaseRequested,
			callback = onRobloxSubscriptionPurchaseRequest,
		}) else nil,
	})
end

marketplaceServiceEventConnector = connectToStore(nil, function(callback)
	local function onPurchaseRequest(player, p, p2, _)
		if player == Players.LocalPlayer then
			callback(initiatePurchase(p, Enum.InfoType.Asset, p2, false, "", ""))
		end
	end

	local function onPurchaseRequestV2(player, p, p2, _, p3, p4)
		if player == Players.LocalPlayer then
			callback(
				initiatePurchase(
					p,
					Enum.InfoType.Asset,
					p2,
					false,
					p3,
					p4
				)
			)
		end
	end

	local function onRobloxPurchaseRequest(a, b)
		callback(initiatePurchase(a, Enum.InfoType.Asset, b, true))
	end

	local function onProductPurchaseRequest(player, p, p2, _)
		if player == Players.LocalPlayer then
			callback(initiatePurchase(p, Enum.InfoType.Product, p2))
		end
	end

	local function onPurchaseGamePassRequest(player, p)
		if player == Players.LocalPlayer then
			callback(initiatePurchase(p, Enum.InfoType.GamePass, false))
		end
	end

	local function onPromptCollectiblesPurchaseRequest(player, p, p2, p3, p4, p5, p6, p7)
		if player == Players.LocalPlayer then
			callback(
				initiatePurchase(
					p,
					Enum.InfoType.Asset,
					false,
					true,
					p6,
					p7,
					p2,
					p3,
					p4,
					p5
				)
			)
		end
	end

	local function onServerPurchaseVerification(player)
		if player then
			local playerId = player.playerId
			if playerId ~= nil then
				playerId = tonumber(player.playerId)
			end
			if playerId == Players.LocalPlayer.UserId then
				callback(completePurchase())
			end
		else
			callback(ErrorOccurred(PurchaseError.UnknownFailure))
		end
	end

	local function onBundlePurchaseRequest(player, p)
		if player == Players.LocalPlayer then
			callback(initiateBundlePurchase(p))
		end
	end

	local function onCollectibleBundlePurchaseRequest(player, p, p2, p3, p4, p5, p6, p7)
		if player == Players.LocalPlayer then
			callback(
				initiateBundlePurchase(
					p,
					p6,
					p7,
					p2,
					p3,
					p4,
					p5
				)
			)
		end
	end

	local function onPremiumPurchaseRequest(player)
		if player == Players.LocalPlayer then
			RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
				{},
				nil,
				nil,
				SurfaceName.PromptSubscriptionPurchase,
				SurfaceContext.InGame,
				{ skipWaitingForPurchaseResult = true }
			)
		end
	end

	local function onSubscriptionPurchaseRequest(player)
		if FFlagEnableUnifiedPurchaseFlowForDevSubs then
			callback(initiatePurchase(player, ProductTypeEnum.DeveloperSubscription))
		else
			callback(initiateSubscriptionPurchase(player))
		end
	end

	local function onRobloxSubscriptionPurchaseRequest()
		if FFlagEnablePromptRobloxSubscriptionPurchaseBinding then
			RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
				{},
				nil,
				nil,
				SurfaceName.PromptSubscriptionPurchase,
				SurfaceContext.InGame,
				{ skipWaitingForPurchaseResult = true }
			)
		end
	end

	local function onVIPServerPurchaseRequest(_)
		callback(initiatePurchase(game.GameId, ProductTypeEnum.VIPServer))
	end

	return {
		onPurchaseRequest = onPurchaseRequest,
		onPurchaseRequestV2 = onPurchaseRequestV2,
		onRobloxPurchaseRequest = onRobloxPurchaseRequest,
		onProductPurchaseRequest = onProductPurchaseRequest,
		onPurchaseGamePassRequest = onPurchaseGamePassRequest,
		onServerPurchaseVerification = onServerPurchaseVerification,
		onBundlePurchaseRequest = onBundlePurchaseRequest,
		onPremiumPurchaseRequest = onPremiumPurchaseRequest,
		onPromptCollectiblesPurchaseRequest = onPromptCollectiblesPurchaseRequest,
		onSubscriptionPurchaseRequest = onSubscriptionPurchaseRequest,
		onCollectibleBundlePurchaseRequest = onCollectibleBundlePurchaseRequest,
		onRobloxSubscriptionPurchaseRequest = onRobloxSubscriptionPurchaseRequest,
		onVIPServerPurchaseRequest = onVIPServerPurchaseRequest,
	}
end)(marketplaceServiceEventConnector)

return marketplaceServiceEventConnector