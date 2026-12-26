local HttpService = game:GetService("HttpService")

local RealtimeDelivery = script:FindFirstAncestor("RealtimeDelivery")
local HttpClient = require(RealtimeDelivery.Parent.HttpClient)
local UrlBase = require(RealtimeDelivery.Parent.UrlBuilder).UrlBase

local RealtimeTypes = require(script.Parent.RealtimeTypes)
local TopicSource = require(script.Parent.TopicSource)

local config = table.freeze({
	maxRetries = 3,
	firstDelaySeconds = 1,
})

local function getRetryDelaySeconds(retryAttempts: number) -- 1 equivalent call inferred from this helper
	local product = config.firstDelaySeconds * 2 ^ (retryAttempts - 1)
	return product * (0.5 + math.random() / 2)
end

local function cancelPendingRetry(p) -- 5 equivalent calls inferred from this helper
	if p.retryThread then
		task.cancel(p.retryThread)
		p.retryThread = nil
	end
end

local TopicEventReceiver = {}
TopicEventReceiver.__index = TopicEventReceiver

local functions = {
	disconnect = function() end,
}

local function getTopicId(text) -- 2 equivalent calls inferred from this helper
	if type(text) ~= "string" then
		return nil
	end
	local text2 = string.match(text, "^([^%.]+)%.")
	if text2 == nil or string.find(text2, "!", 1, true) == nil then
		return nil
	end
	return text2
end

local function decodeDetail(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "" then
		return {}
	end
	local success, result = pcall(HttpService.JSONDecode, HttpService, kind)
	return if success then result else nil
end

local function requestExchange(token: string, network)
	return HttpClient.asPromise(HttpClient.fetch({
		method = "POST",
		url = UrlBase.APIS .. "/topic-token-exchange-service/v1/exchange",
		body = { token = token },
		analyticsKey = "RealtimeDelivery.TopicTokenExchange",
		network = network,
		decode = function(text)
			return text
		end,
	}))
end

local function callObserver(key: string, observer, detail) -- 1 equivalent call inferred from this helper
	local success, result = pcall(observer.callback, detail)
	if not success then
		warn(`TopicEventReceiver: a callback for {key} failed: {result}`)
	end
end

local function callErrorHandler(currentTopic: string, observer, p) -- 1 equivalent call inferred from this helper
	local onError = observer.onError
	if onError == nil then
		return
	end
	local success, result = pcall(onError, p)
	if not success then
		warn(`TopicEventReceiver: an error handler for {currentTopic} failed: {result}`)
	end
end

function TopicEventReceiver.new(p, p2)
	local self = {
		_source = TopicSource.new(p),
		_topics = {},
		_network = if p2 then p2.network else nil,
	}
	return setmetatable(self, TopicEventReceiver)
end

function TopicEventReceiver:observeTopic(p: string, callback, p2)
	assert(type(callback) == "function", "Expected a topic callback")
	local topicId = getTopicId(p) -- inferred equivalent call
	if topicId == nil then
		warn("TopicEventReceiver: ignoring a malformed topic token")
		return functions
	end

	if next(self._topics) == nil then
		self:_startListening()
	end
	local trackToken, token = self:_trackToken(topicId, p)
	local observer = { callback = callback, onError = if p2 then p2.onError else nil }
	table.insert(trackToken.observers, observer)
	cancelPendingRetry(trackToken) -- inferred equivalent call

	self._source:subscribe(trackToken.token, token)

	return {
		disconnect = function()
			self:_removeObserver(topicId, trackToken, observer)
		end,
	}
end

function TopicEventReceiver:_startListening()
	self._source:startListening({
		onNotification = function(a, b)
			self:_dispatch(a, b)
		end,
		onConnected = function()
			self:_resubscribeAll()
		end,
		onTokenExpiry = function(token, shouldExchange, p, p2)
			self:_onTokenExpiry(token, shouldExchange, p, p2)
		end,
		onSubscriptionError = function(token, errorCode, shouldRetry)
			self:_onSubscriptionError(token, errorCode, shouldRetry)
		end,
	})
end

function TopicEventReceiver:_trackToken(topicId: string, token: string)
	local topic = self._topics[topicId]
	if topic == nil then
		local topic2 = { token = token, observers = {} }
		self._topics[topicId] = topic2
		return topic2, nil
	end
	if topic.token == token then
		return topic, nil
	end
	local topicToken = topic.token
	topic.token = token
	topic.previousToken = topicToken
	return topic, topicToken
end

function TopicEventReceiver:_removeObserver(topicId: string, trackToken, observer)
	local index = table.find(trackToken.observers, observer)
	if index == nil then
		return
	end
	table.remove(trackToken.observers, index)

	if #trackToken.observers > 0 or self._topics[topicId] ~= trackToken then
		return
	end
	self._topics[topicId] = nil
	self._source:unsubscribe(trackToken.token)
	if next(self._topics) == nil then
		self._source:stopListening()
	end
end

function TopicEventReceiver:_dispatch(key: string, p: string)
	local topic = self._topics[key]
	if topic == nil then
		return
	end
	local detail = decodeDetail(p) -- inferred equivalent call
	if detail == nil then
		warn(`TopicEventReceiver: dropped a notification for {key} whose detail is not valid JSON`)
		return
	end
	for _, observer in table.clone(topic.observers) do
		if table.find(topic.observers, observer) then
			callObserver(key, observer, detail) -- inferred equivalent call
		end
	end
end

function TopicEventReceiver:_resubscribeAll()
	for _, topic in self._topics do
		topic.previousToken = nil
		cancelPendingRetry(topic) -- inferred equivalent call
		self._source:subscribe(topic.token)
	end
end

function TopicEventReceiver:_findCurrentTopic(token: string)
	local topicId = getTopicId(token) -- inferred equivalent call
	local topic = if topicId then self._topics[topicId] else nil
	if topic == nil or topic.token ~= token then
		return nil, nil
	end
	return topicId, topic
end

function TopicEventReceiver:_onTokenExpiry(token: string, shouldExchange: boolean, flag: boolean, flag2: boolean)
	local currentTopic, topic = self:_findCurrentTopic(token)
	if currentTopic == nil or topic == nil then
		return
	end

	topic.previousToken = nil
	if flag then
		cancelPendingRetry(topic) -- inferred equivalent call
		self._source:subscribe(token)
		return
	end

	if flag2 then
		cancelPendingRetry(topic) -- inferred equivalent call
		if shouldExchange then
			self:_exchange(currentTopic, topic)
		end
		return
	end
	self:_endTopic(currentTopic, topic, { type = "expired", shouldExchange = shouldExchange })
end

function TopicEventReceiver:_exchange(currentTopic: string, topic)
	local token = topic.token
	requestExchange(token, self._network)
		:andThen(function(p)
			local token2 = p.token
			if self._topics[currentTopic] ~= topic or topic.token ~= token then
				return
			end
			if type(token2) ~= "string" or token2 == token then
				return
			end
			topic.token = token2
			topic.previousToken = token
			cancelPendingRetry(topic) -- inferred equivalent call
			self._source:subscribe(token2, token)
		end)
		:catch(function(err)
			local v = if type(err) == "table" then err.errorMessage else err
			warn(`TopicEventReceiver: token exchange for {currentTopic} failed: {v}`)
		end)
end

function TopicEventReceiver:_onSubscriptionError(token: string, errorCode: string, shouldRetry: boolean)
	local currentTopic, topic = self:_findCurrentTopic(token)
	if currentTopic == nil or topic == nil then
		return
	end
	if topic.previousToken then
		topic.token = topic.previousToken
		topic.previousToken = nil
		return
	end
	local v = { type = "error", errorCode = errorCode, shouldRetry = shouldRetry }
	if shouldRetry and self:_retrySubscribe(currentTopic, topic) then
		return
	end
	self:_endTopic(currentTopic, topic, v)
end

function TopicEventReceiver:_retrySubscribe(currentTopic: string, topic): boolean
	if topic.retryThread then
		return true
	end
	local retryAttempts = (topic.retryAttempts or 0) + 1
	if retryAttempts > config.maxRetries then
		return false
	end
	topic.retryAttempts = retryAttempts
	topic.retryThread = task.delay(getRetryDelaySeconds(retryAttempts), function() -- inferred equivalent call
		topic.retryThread = nil

		if self._topics[currentTopic] == topic then
			self._source:subscribe(topic.token)
		end
	end)
	return true
end

function TopicEventReceiver:_endTopic(currentTopic: string, topic, p)
	self._topics[currentTopic] = nil
	if next(self._topics) == nil then
		self._source:stopListening()
	end
	for _, observer in table.clone(topic.observers) do
		if table.find(topic.observers, observer) then
			callErrorHandler(currentTopic, observer, p) -- inferred equivalent call
		end
	end
end

return TopicEventReceiver