local HttpService = game:GetService("HttpService")

local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent
local HttpRequest = require(parent.HttpRequest)

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local Logger = require(parent.Loggers).Logger
local logger = Logger:new("AppChat.Networking")
local AppChatNetworkingTelemetry = require(AppChatNetworking.analytics.AppChatNetworkingTelemetry)

local getFFlagDebugUnfilteredThreads = require(parent.SharedFlags).getFFlagDebugUnfilteredThreads
local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper

local Telemetry = require(parent.SocialLuaAnalytics).Telemetry
local telemetry = Telemetry.new({
	name = "AppChat.NetworkResponse",
	description = "Event when a response is received from AppChat's networking layer",
	lastUpdated = { 2024, 10, 18 },
	backendsList = {
		{
			type = "RobloxTelemetryCounter",
			format = function(self)
				local result = string.match(self.url, ".%w+/(.*)")

				local endpoint = string.match(result or "", "([^?#]+)")

				return {
					endpoint = endpoint or "unknown",
					statusCode = tostring(self.statusCode),
					isOK = self.isOK,
				}
			end,
		},
	},
})

local function chunkAndLogString(text)
	local texts = {}
	for i = 1, #text, 800 do
		table.insert(texts, text:sub(i, i + 800 - 1))
	end
	for _, text2 in texts do
		logger:debug(text2)
	end
end

local config = HttpRequest.config({
	requestFunction = function(text, p, p2)
		logger:info(`Fetching: [ requestMethod = "{p}", url = "{text}" ]`)
		if getFFlagDebugUnfilteredThreads() then
			local postBody = p2 and p2.postBody or {}
			if string.find(text, "get%-conversations") then
				local ids = postBody.ids or {}
				local v = ""
				for _, id in ids do
					v = `{v}, {id}`
				end
				chunkAndLogString(`FETCHING CONVERSATIONS{v}`)
			elseif string.find(text, "get%-modal%-sequence") then
				local conversation_id = postBody.conversation_id or postBody.friend_id
				logger:debug(`FETCHING MODAL SEQUENCE sequence: {postBody.modal_sequence} id: {conversation_id}`)
			elseif string.find(text, "record%-modal%-sequence%-response") then
				local modal_id = postBody.modal_id
				local modal_variant = postBody.modal_variant
				local conversation_id = postBody.conversation_id or postBody.friend_id
				logger:debug(
					`RECORDING MODAL SEQUENCE RESPONSE action: {postBody.action_type} sequence: {postBody.modal_sequence} id: {modal_id} variant: {modal_variant} conversationId: {conversation_id}`
				)
			end
		end
		return HttpRequest.requestFunctions.RequestInternal(text, p, p2)
	end,
	postRequestFunction = function(data, data2)
		logger:debug(
			`Returned: [ requestMethod = "{data2.requestMethod}", url = "{data2.url}", statusCode = {data.StatusCode}{data.HttpError ~= Enum.HttpError.OK and `, HttpError = {data.HttpError}` or ""}]`
		)

		AppChatNetworkingTelemetry.emit(telemetry, {
			url = data2.url,
			statusCode = data.StatusCode,
			isOK = data.HttpError == Enum.HttpError.OK,
		})

		if getFFlagDebugUnfilteredThreads() then
			local success, result = pcall(function()
				return HttpService:JSONDecode(data.Body)
			end)
			if not success then
				return
			end
			local conversation_id = data2.options
				and data2.options.postBody
				and (data2.options.postBody.conversation_id or data2.options.postBody.friend_id)

			if string.find(data2.url, "get%-user%-conversations") or string.find(data2.url, "get%-conversations") then
				local conversations = result and result.conversations or {}
				local v = ""

				for _, conversation in conversations do
					v = `{v}, {conversation.id} {conversation.moderation_type} {conversation.user_pending_status}`
				end
				chunkAndLogString(`RETURNED CONVERSATIONS{v}`)
			elseif string.find(data2.url, "get%-modal%-sequence") then
				local modal_variant = result and result.modal_variant
				local modal_sequence = data2.options
					and data2.options.postBody
					and data2.options.postBody.modal_sequence
				logger:debug(
					`RETURNED MODAL VARIANT sequence: {modal_sequence} variant: {modal_variant} conversationId: {conversation_id}`
				)
			end
		end
	end,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("AppChatNetworkingHttpRetryCount", 4) else nil,
})

return {
	default = challengeRequestWrapper(config),
	logger = logger,
}