local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local NotificationService = game:GetService("NotificationService")

local RealtimeDelivery = require(parent.RealtimeDelivery)
local Signals = require(parent.Signals)

local signal, fn = Signals.createSignal(false)

local list
local a = {
	onActivityPing = function() end,
	onReconnected = function() end,
}
local currentConnectionState

local function onActivityEvent(p)
	if type(p) ~= "table" then
		return
	end

	if p.type ~= "ActivityPending" or p.surface ~= "moments" then
		return
	end
	fn(true)
	a.onActivityPing()
end

local function onConnectionChanged(connectionState)
	local previousConnectionState = currentConnectionState
	currentConnectionState = connectionState

	if
		connectionState == Enum.ConnectionState.Connected
		and previousConnectionState ~= nil
		and previousConnectionState ~= Enum.ConnectionState.Connected
	then
		a.onReconnected()
	end
end

local function subscribe(a2, b)
	if list ~= nil then
		return
	end
	a = a2 or {
		onActivityPing = function() end,
		onReconnected = function() end,
	}
	currentConnectionState = nil

	local v = b or RealtimeDelivery.RobloxEventReceiver.new(NotificationService)
	list = {
		v:observeEvent("EngagementActivityV1", onActivityEvent),
		v:observeEvent("signalR", onConnectionChanged),
	}
end

local function unsubscribe()
	if list ~= nil then
		for _, item in list do
			item:disconnect()
		end
		list = nil
	end
end

local function clearPendingActivity()
	fn(false)
end

return {
	subscribe = subscribe,
	unsubscribe = unsubscribe,
	getIsActivityPending = signal,
	clearPendingActivity = clearPendingActivity,
}