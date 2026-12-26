local MarketplaceService = game:GetService("MarketplaceService")
local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact

local retryAfterUpsell = require(PurchasePrompt.Thunks.retryAfterUpsell)
local connectToStore = require(PurchasePrompt.connectToStore)

local handleNativePurchaseFailureOrCancel = require(PurchasePrompt.Thunks.handleNativePurchaseFailureOrCancel)
local ExternalEventConnection = require(script.Parent.ExternalEventConnection)

local FFlagLuaAppEnableNativePurchaseFinishedV2Signals = require(PurchasePrompt.Parent.SharedFlags).FFlagLuaAppEnableNativePurchaseFinishedV2Signals

local function nativePurchaseFinishedConnector(props)
	local nativePurchaseFinished = props.nativePurchaseFinished
	local nativePurchaseFinishedWithLocalPlayer = props.nativePurchaseFinishedWithLocalPlayer

	if game:GetEngineFeature("NativePurchaseWithLocalPlayer") then
		return Roact.createFragment({
			NativePurchase = Roact.createElement(ExternalEventConnection, {
				event = MarketplaceService.NativePurchaseFinished,
				callback = nativePurchaseFinished,
			}),
			NativePurchaseWithLocalPlayer = Roact.createElement(ExternalEventConnection, {
				event = MarketplaceService.NativePurchaseFinishedWithLocalPlayer,
				callback = nativePurchaseFinishedWithLocalPlayer,
			}),
			NativePurchaseV2 = if FFlagLuaAppEnableNativePurchaseFinishedV2Signals
				then Roact.createElement(ExternalEventConnection, {
					event = MarketplaceService.NativePurchaseFinishedV2,
					callback = nativePurchaseFinished,
				})
				else nil,

			NativePurchaseWithLocalPlayerV2 = if FFlagLuaAppEnableNativePurchaseFinishedV2Signals
				then Roact.createElement(ExternalEventConnection, {
					event = MarketplaceService.NativePurchaseFinishedWithLocalPlayerV2,
					callback = nativePurchaseFinishedWithLocalPlayer,
				})
				else nil,
		})
	end

	if FFlagLuaAppEnableNativePurchaseFinishedV2Signals then
		return Roact.createFragment({
			NativePurchase = Roact.createElement(ExternalEventConnection, {
				event = MarketplaceService.NativePurchaseFinished,
				callback = nativePurchaseFinished,
			}),
			NativePurchaseV2 = Roact.createElement(ExternalEventConnection, {
				event = MarketplaceService.NativePurchaseFinishedV2,
				callback = nativePurchaseFinished,
			}),
		})
	end
	return Roact.createElement(ExternalEventConnection, {
		event = MarketplaceService.NativePurchaseFinished,
		callback = nativePurchaseFinished,
	})
end

local function mapDispatchToProps(callback)
	return {
		nativePurchaseFinished = function(_, _, flag, _)
			if flag then
				callback(retryAfterUpsell())
			else
				callback(handleNativePurchaseFailureOrCancel())
			end
		end,
		nativePurchaseFinishedWithLocalPlayer = function(_, flag, _)
			if flag then
				callback(retryAfterUpsell())
			else
				callback(handleNativePurchaseFailureOrCancel())
			end
		end,
	}
end

nativePurchaseFinishedConnector = connectToStore(nil, mapDispatchToProps)(nativePurchaseFinishedConnector)

return nativePurchaseFinishedConnector