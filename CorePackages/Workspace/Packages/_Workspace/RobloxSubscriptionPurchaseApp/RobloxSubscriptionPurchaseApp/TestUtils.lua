local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local function makeTestRoot(child)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{ Child = child }
	)
end

local function newNativePurchaseFinishedWithLocalPlayer()
	local bindableEvent = Instance.new("BindableEvent")
	return {
		getSignal = function()
			return bindableEvent.Event
		end,
		fire = function(p: number, flag: boolean)
			bindableEvent:Fire(p, flag)
		end,
	}
end

local function newNativePurchaseFinishedWithLocalPlayerV2()
	local bindableEvent = Instance.new("BindableEvent")
	return {
		getSignal = function()
			return bindableEvent.Event
		end,
		fire = function(p: number, flag: boolean, p2: string)
			bindableEvent:Fire(p, flag, p2)
		end,
	}
end

local function newNativePurchaseFinished()
	local bindableEvent = Instance.new("BindableEvent")
	return {
		getSignal = function()
			return bindableEvent.Event
		end,
		fire = function(p, p2: number, flag: boolean)
			bindableEvent:Fire(p, p2, flag)
		end,
	}
end

local function newNativePurchaseFinishedV2()
	local bindableEvent = Instance.new("BindableEvent")
	return {
		getSignal = function()
			return bindableEvent.Event
		end,
		fire = function(p, p2: number, flag: boolean, p3: string)
			bindableEvent:Fire(p, p2, flag, p3)
		end,
	}
end

local function newMockLocalPlayerHasRobloxSubscription()
	local bindableEvent = Instance.new("BindableEvent")
	return {
		HasRobloxSubscription = false,
		GetPropertyChangedSignal = function(_, kind: string)
			assert(kind == "HasRobloxSubscription", "Invalid property name")
			return bindableEvent.Event
		end,
		setHasRobloxSubscription = function(p, hasRobloxSubscription: boolean)
			p.HasRobloxSubscription = hasRobloxSubscription
			bindableEvent:Fire()
		end,
	}
end

return {
	makeTestRoot = makeTestRoot,
	NativePurchaseFinishedWithLocalPlayer = { new = newNativePurchaseFinishedWithLocalPlayer },
	NativePurchaseFinishedWithLocalPlayerV2 = { new = newNativePurchaseFinishedWithLocalPlayerV2 },
	NativePurchaseFinished = { new = newNativePurchaseFinished },
	NativePurchaseFinishedV2 = { new = newNativePurchaseFinishedV2 },
	LocalPlayerHasRobloxSubscription = { new = newMockLocalPlayerHasRobloxSubscription },
}