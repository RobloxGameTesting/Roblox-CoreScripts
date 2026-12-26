local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagEnableShopPrefetch = require(InExperienceShop.Flags.FFlagEnableShopPrefetch)
local FFlagEnableFreeTrialBlueDot = require(InExperienceShop.Flags.FFlagEnableFreeTrialBlueDot)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local logCounter = require(InExperienceShop.Internal.logCounter)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local FirstOpenCounter = require(InExperienceShop.Events.FirstOpenCounter)
local FirstOpenPrefetchHitCounter = require(InExperienceShop.Events.FirstOpenPrefetchHitCounter)
local OpenCounter = require(InExperienceShop.Events.OpenCounter)
local ShopView = require(script.Parent.ShopView)
local useShopViewModel = require(script.Parent.useShopViewModel)

local flag = false

local function ShopContainer(p)
	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)

	React.useEffect(function()
		local v = FFlagEnableShopPrefetch and not flag
		ShopDebugLogger.logLazy(function()
			return "ShopContainer: mount isFirstOpen=" .. tostring(v)
		end)
		logCounter(OpenCounter)
		if v then
			flag = true
			logCounter(FirstOpenCounter)

			local hasCategories = #signalState.getCategories(false) > 0
			ShopDebugLogger.logLazy(function()
				return "ShopContainer: prefetch cache hit=" .. tostring(hasCategories)
			end)
			if hasCategories then
				logCounter(FirstOpenPrefetchHitCounter)
			end
		end

		if FFlagEnableFreeTrialBlueDot then
			require(InExperienceShop.submitFreeTrialBlueDot).dismiss()
		end

		local NotificationsOrchestrator = require(parent.NotificationsOrchestrator)
		NotificationsOrchestrator.setInExperienceShopOpen(true)
		task.spawn(function()
			ShopDebugLogger.log("ShopContainer: calling onShopOpened")
			signalState.onShopOpened()
		end)
		return function()
			NotificationsOrchestrator.setInExperienceShopOpen(false)
		end
	end, { signalState.onShopOpened, signalState.getCategories })

	local shopViewModel = useShopViewModel(p)
	return React.createElement(ShopView, shopViewModel)
end

return ShopContainer