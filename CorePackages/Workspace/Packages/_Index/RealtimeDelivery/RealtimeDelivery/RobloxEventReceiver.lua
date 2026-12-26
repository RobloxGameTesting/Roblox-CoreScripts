local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local parent = RealtimeDelivery.Parent

local AppCommonLib = require(parent.AppCommonLib)

local Signal = AppCommonLib.Signal

local HttpService = game:GetService("HttpService")

local RobloxEventReceiver = {}
RobloxEventReceiver.__index = RobloxEventReceiver

function RobloxEventReceiver:observeEvent(value, callback)
	assert(type(value) == "string", "Expected namespace to be a string")
	assert(type(callback) == "function", "Expected callback to be a function")

	local v = self.namespaceTable[value]
	if v == nil then
		v = Signal.new()
		self.namespaceTable[value] = v
	end

	return v:connect(callback)
end

function RobloxEventReceiver.new(p)
	local self = { namespaceTable = {} }
	setmetatable(self, RobloxEventReceiver)

	self.connections = {
		p.RobloxEventReceived:Connect(function(data)
			local namespace = self.namespaceTable[data.namespace]
			if namespace == nil then
				return
			end

			local v

			if data.detail and data.detail ~= "" then
				local success, result = pcall(function()
					return HttpService:JSONDecode(data.detail)
				end)

				v = success and result or data.detail
			else
				v = {}
			end

			namespace:fire(v, data.detailType)
		end),
		p.RobloxConnectionChanged:Connect(
			function(key, p, p2, json)
				local namespace = self.namespaceTable[key]
				if namespace == nil then
					return
				end

				local result
				if json then
					local success, result2 = pcall(function()
						return HttpService:JSONDecode(json)
					end)

					result = if success then result2 else {}
				end

				namespace:fire(p, p2, result)
			end
		),
	}

	return self
end

return RobloxEventReceiver