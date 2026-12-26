local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RobloxEventReceiver = require(parent.RealtimeDelivery).RobloxEventReceiver

local createRealtimePort = require(AppChat.AppChatData.Ports.createRealtimePort)

local function createEngineSignal()
	local list = {}
	return {
		Connect = function(_, callback)
			table.insert(list, callback)
			return {
				Disconnect = function()
					local index = table.find(list, callback)
					if index ~= nil then
						table.remove(list, index)
					end
				end,
			}
		end,
		Fire = function(_, ...)
			for _, fn in table.clone(list) do
				fn(...)
			end
		end,
	}
end

local function createFakeRealtime()
	local engineSignals = {
		RobloxEventReceived = createEngineSignal(),
		RobloxConnectionChanged = createEngineSignal(),
	}

	local realtimePort = createRealtimePort(function()
		return RobloxEventReceiver.new(engineSignals)
	end)

	local function push(namespace: string, value)
		engineSignals.RobloxEventReceived:Fire({
			namespace = namespace,
			detail = HttpService:JSONEncode(value),
		})
	end

	return {
		port = realtimePort,
		push = push,
	}
end

return createFakeRealtime