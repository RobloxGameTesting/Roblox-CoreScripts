local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local Players = game:GetService("Players")

local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local finalizeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.finalizeRobloxSubscriptionUpsellFlow)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)

local function useRobloxSubscriptionChangedListener(callback)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local ref = React.useRef(robloxSubscriptionStore)

	local fn = React.useMemo(function()
		if callback then
			return callback
		end
		return function()
			return Players.LocalPlayer
		end
	end, { callback })

	React.useEffect(function()
		local instance = fn()
		if not instance then
			return nil
		end

		local function onHasRobloxSubscriptionChanged()
			if instance.HasRobloxSubscription ~= true then
				return
			end

			local promptState = ref.current.getPromptState()
			if promptState == PromptState.SubscriptionStatusPolling then
				finalizeRobloxSubscriptionUpsellFlow(true)
			end
		end

		local hasRobloxSubscriptionChangedConnection = instance:GetPropertyChangedSignal("HasRobloxSubscription")
			:Connect(onHasRobloxSubscriptionChanged)

		return function()
			if hasRobloxSubscriptionChangedConnection then
				hasRobloxSubscriptionChangedConnection:Disconnect()
			end
		end
	end, { fn })
end

return useRobloxSubscriptionChangedListener