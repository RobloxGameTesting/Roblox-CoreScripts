local MarketplaceService = game:GetService("MarketplaceService")
local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local InitiateCancelUserSubscriptionFlow = require(CancelSubscriptionApp.Store.Thunks.InitiateCancelUserSubscriptionFlow)
local useNetwork = require(parent.EconomyCommonCoreScriptHooks).useNetwork
local CancelUserSubscriptionAsyncPromptStateEnum = require(CancelSubscriptionApp.Enums.CancelUserSubscriptionAsyncPromptStateEnum)

local function useCancelSubscriptionRequestedListenerEffect(p)
	local dispatch = useDispatch()
	local network = useNetwork()
	React.useEffect(function()
		local promptCancelSubscriptionRequestedConnection
		if dispatch and network then
			promptCancelSubscriptionRequestedConnection = MarketplaceService.PromptCancelSubscriptionRequested:Connect(
				function(p2: string)
					if p == CancelUserSubscriptionAsyncPromptStateEnum.None then
						dispatch(InitiateCancelUserSubscriptionFlow(network, p2))
					end
				end
			)
		end
		return function()
			if promptCancelSubscriptionRequestedConnection then
				promptCancelSubscriptionRequestedConnection:Disconnect()
				promptCancelSubscriptionRequestedConnection = nil
			end
		end
	end, { dispatch, network, p })
end
return useCancelSubscriptionRequestedListenerEffect