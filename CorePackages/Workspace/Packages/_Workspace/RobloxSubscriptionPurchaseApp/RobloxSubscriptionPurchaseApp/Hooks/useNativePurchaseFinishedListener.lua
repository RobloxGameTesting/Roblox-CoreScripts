local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local React = require(parent.React)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local completeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.completeRobloxSubscriptionUpsellFlow)

local FFlagEnableHeadlessSubscriptionNativePurchaseCancelCallback = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnableHeadlessSubscriptionNativePurchaseCancelCallback)

local FFlagLuaAppEnableNativePurchaseFinishedV2Signals = require(parent.SharedFlags).FFlagLuaAppEnableNativePurchaseFinishedV2Signals

local function useNativePurchaseFinishedListenerLegacy(callback, callback2, callback3, callback4)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local ref = React.useRef(robloxSubscriptionStore)

	local fn = React.useMemo(function()
		if callback then
			return callback
		end
		return function()
			local MarketplaceService = game:GetService("MarketplaceService")
			return MarketplaceService.NativePurchaseFinishedWithLocalPlayer
		end
	end, { callback })

	local fn2 = React.useMemo(function()
		if callback2 then
			return callback2
		end
		return function()
			local MarketplaceService = game:GetService("MarketplaceService")
			return MarketplaceService.NativePurchaseFinished
		end
	end, { callback2 })

	React.useEffect(
		function()
			local connection = fn():Connect(
				function(_, flag)
					local current = ref.current

					if current.getPromptState() == PromptState.SubscriptionPurchaseInProgress then
						if flag then
							current.setDidTryPurchasing(true)
							completeRobloxSubscriptionUpsellFlow()
						else
							current.setPromptState(PromptState.SubscriptionPurchaseUIReady)
						end
					end
				end
			)

			local connection2 = fn2():Connect(
				function(_, _, flag)
					local current = ref.current

					if current.getPromptState() == PromptState.SubscriptionPurchaseInProgress then
						if flag then
							current.setDidTryPurchasing(true)
							completeRobloxSubscriptionUpsellFlow()
						else
							current.setPromptState(PromptState.SubscriptionPurchaseUIReady)
						end
					end
				end
			)

			local connection3
			local connection4

			if FFlagLuaAppEnableNativePurchaseFinishedV2Signals then
				local v
				if callback3 then
					v = callback3()
				else
					v = game:GetService("MarketplaceService").NativePurchaseFinishedWithLocalPlayerV2
				end
				connection3 = v:Connect(
					function(_, flag, _)
						local current = ref.current
						if current.getPromptState() == PromptState.SubscriptionPurchaseInProgress then
							if flag then
								current.setDidTryPurchasing(true)
								completeRobloxSubscriptionUpsellFlow()
							else
								current.setPromptState(PromptState.SubscriptionPurchaseUIReady)
							end
						end
					end
				)

				local v2
				if callback4 then
					v2 = callback4()
				else
					v2 = game:GetService("MarketplaceService").NativePurchaseFinishedV2
				end
				connection4 = v2:Connect(
					function(_, _, flag, _)
						local current = ref.current
						if current.getPromptState() == PromptState.SubscriptionPurchaseInProgress then
							if flag then
								current.setDidTryPurchasing(true)
								completeRobloxSubscriptionUpsellFlow()
							else
								current.setPromptState(PromptState.SubscriptionPurchaseUIReady)
							end
						end
					end
				)
			end

			return function()
				if connection then
					connection:Disconnect()
				end
				if connection2 then
					connection2:Disconnect()
				end
				if connection3 then
					connection3:Disconnect()
				end
				if connection4 then
					connection4:Disconnect()
				end
			end
		end,
		{
			fn,
			fn2,
			callback3,
			callback4,
		}
	)
end

local function useNativePurchaseFinishedListenerWithCancelCallback(callback, callback2, current, callback3, callback4)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local ref = React.useRef(robloxSubscriptionStore)
	local ref2 = React.useRef(current)
	ref2.current = current

	local fn = React.useMemo(function()
		if callback then
			return callback
		end
		return function()
			local MarketplaceService = game:GetService("MarketplaceService")
			return MarketplaceService.NativePurchaseFinishedWithLocalPlayer
		end
	end, { callback })

	local fn2 = React.useMemo(function()
		if callback2 then
			return callback2
		end
		return function()
			local MarketplaceService = game:GetService("MarketplaceService")
			return MarketplaceService.NativePurchaseFinished
		end
	end, { callback2 })

	local function onNativePurchaseFinished(_: string, flag: boolean)
		local current = ref.current

		if current.getPromptState() ~= PromptState.SubscriptionPurchaseInProgress then
			return
		end

		if flag then
			current.setDidTryPurchasing(true)
			completeRobloxSubscriptionUpsellFlow()
		elseif ref2.current then
			ref2.current()
		else
			current.setPromptState(PromptState.SubscriptionPurchaseUIReady)
		end
	end

	React.useEffect(
		function()
			local connection = fn():Connect(
				function(a, b)
					onNativePurchaseFinished(a, b)
				end
			)

			local connection2 = fn2():Connect(
				function(_, p, p2)
					onNativePurchaseFinished(p, p2)
				end
			)

			local connection3
			local connection4

			if FFlagLuaAppEnableNativePurchaseFinishedV2Signals then
				local v
				if callback3 then
					v = callback3()
				else
					v = game:GetService("MarketplaceService").NativePurchaseFinishedWithLocalPlayerV2
				end
				connection3 = v:Connect(
					function(p, p2, _)
						onNativePurchaseFinished(p, p2)
					end
				)

				local v2
				if callback4 then
					v2 = callback4()
				else
					v2 = game:GetService("MarketplaceService").NativePurchaseFinishedV2
				end
				connection4 = v2:Connect(
					function(_, p, p2, _)
						onNativePurchaseFinished(p, p2)
					end
				)
			end

			return function()
				if connection then
					connection:Disconnect()
				end
				if connection2 then
					connection2:Disconnect()
				end
				if connection3 then
					connection3:Disconnect()
				end
				if connection4 then
					connection4:Disconnect()
				end
			end
		end,
		{
			fn,
			fn2,
			callback3,
			callback4,
		}
	)
end

local function useNativePurchaseFinishedListener(callback, callback2, current, callback3, callback4)
	if FFlagEnableHeadlessSubscriptionNativePurchaseCancelCallback then
		useNativePurchaseFinishedListenerWithCancelCallback(
			callback,
			callback2,
			current,
			callback3,
			callback4
		)
	else
		useNativePurchaseFinishedListenerLegacy(
			callback,
			callback2,
			callback3,
			callback4
		)
	end
end

return useNativePurchaseFinishedListener