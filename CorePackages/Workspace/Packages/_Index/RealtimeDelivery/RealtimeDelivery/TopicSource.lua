local TopicSource = {}
TopicSource.__index = TopicSource

local function pcallOrWarn(message: string, callback, ...)
	local success, result = pcall(callback, ...)
	if not success then
		warn(`TopicSource: {message} failed: {result}`)
	end
end

local function connectIfPresent(connections, notificationService, key: string, fn) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return notificationService[key]
	end)
	if success and result then
		table.insert(connections, result:Connect(fn))
	end
end

local function isTokenExpiry(data): boolean -- 1 equivalent call inferred from this helper
	return type(data) == "table"
		and type(data.token) == "string"
		and type(data.shouldExchange) == "boolean"
		and type(data.isSubscribable) == "boolean"
end

local function isSubscriptionError(data): boolean -- 1 equivalent call inferred from this helper
	return type(data) == "table"
		and type(data.token) == "string"
		and type(data.errorCode) == "string"
		and type(data.shouldRetry) == "boolean"
end

function TopicSource.new(notificationService)
	local self = {
		_notificationService = notificationService,
		_connections = nil,
	}
	return setmetatable(self, TopicSource)
end

function TopicSource:subscribe(p: string, value: string?)
	local notificationService = self._notificationService

	pcallOrWarn("SubscribeToTopic", function()
		notificationService:SubscribeToTopic(p, value or "")
	end)
end

function TopicSource:unsubscribe(p: string)
	local notificationService = self._notificationService
	pcallOrWarn("UnsubscribeFromTopic", function()
		notificationService:UnsubscribeFromTopic(p)
	end)
end

function TopicSource:startListening(data)
	if self._connections then
		return
	end
	local onNotification, onConnected = data.onNotification, data.onConnected
	local onTokenExpiry = data.onTokenExpiry
	local onSubscriptionError = data.onSubscriptionError
	local notificationService = self._notificationService
	local connections = {
		notificationService.TopicNotificationReceived:Connect(function(p)
			if type(p) == "table" and type(p.topicId) == "string" then
				local detail = if type(p.detail) == "string" then p.detail else ""
				pcallOrWarn("onNotification", onNotification, p.topicId, detail)
			end
		end),
		notificationService.RobloxConnectionChanged:Connect(function(a, b)
			if a == "signalR" and b == Enum.ConnectionState.Connected then
				pcallOrWarn("onConnected", onConnected)
			end
		end),
	}
	self._connections = connections
	if onTokenExpiry then
		connectIfPresent(connections, notificationService, "TopicTokenExpiry", function(data) -- inferred equivalent call
			if isTokenExpiry(data) then -- inferred equivalent call
				pcallOrWarn(
					"onTokenExpiry",
					onTokenExpiry,
					data.token,
					data.shouldExchange,
					data.isSubscribable,
					data.subscriptionActive == true
				)
			end
		end)
	end
	if onSubscriptionError then
		connectIfPresent(connections, notificationService, "TopicSubscriptionError", function(data) -- inferred equivalent call
			if isSubscriptionError(data) then -- inferred equivalent call
				pcallOrWarn("onSubscriptionError", onSubscriptionError, data.token, data.errorCode, data.shouldRetry)
			end
		end)
	end
end

function TopicSource:stopListening()
	local connections = self._connections
	if connections == nil then
		return
	end
	self._connections = nil
	for _, connection in connections do
		connection:Disconnect()
	end
end

return TopicSource