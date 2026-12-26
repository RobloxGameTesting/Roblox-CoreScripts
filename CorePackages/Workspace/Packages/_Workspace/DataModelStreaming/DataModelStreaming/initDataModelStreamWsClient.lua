game:DefineFastFlag("LuaAppEnableCompactDataModelPayload", false)
game:DefineFastFlag("LuaAppEnableWebViewStateTrackerInDataModelStreaming", false)

local defineFastFlag = game:DefineFastFlag("LuaAppDisableDataModelStreamingInStudio", false)

local RunService = game:GetService("RunService")

local Package = script.Parent.Parent
local SharedFlags = require(Package.SharedFlags)

local FFlagLuaAppEnableInExperienceDataModelStreamStarter = SharedFlags.FFlagLuaAppEnableInExperienceDataModelStreamStarter
local FFlagEnableWebViewStateTracker = SharedFlags.FFlagEnableWebViewStateTracker
local result = require(Package.Loggers).Logger:new("DataModelStreaming")
local HttpService = game:GetService("HttpService")
local getDataModelStreamAllowedHosts = require(script.Parent.getDataModelStreamAllowedHosts)
local getDataModelRoot = require(script.Parent.getDataModelRoot)
local compactDataModelPayload = require(script.Parent.compactDataModelPayload)
local WebViewStateTracker = require(Package.WebViewUtils).WebViewStateTracker

local dataModelStreamAllowedHosts = getDataModelStreamAllowedHosts()
local index = 0
local currentHostToTry

local WebSocketService
local success = pcall(function()
	WebSocketService = game:GetService("WebSocketService")
end)
if not success then
	return function(_: string?)
		result:error("WebSocketService is not available...")
	end
end

local function splitIntoChunks(text, step)
	local texts = {}
	for i = 1, #text, step do
		table.insert(texts, string.sub(text, i, i + step - 1))
	end
	return texts
end

local function streamDataModel(object, p, properties)
	local success, result2 = pcall(function(): string
		if
			WebViewStateTracker
			and FFlagEnableWebViewStateTracker
			and game:GetFastFlag("LuaAppEnableWebViewStateTrackerInDataModelStreaming")
			and WebViewStateTracker.isOpen()
		then
			return HttpService:JSONEncode({
				type = "webview",
				webViewMetadata = WebViewStateTracker.getWebViewMetadata(),
			})
		end

		if game:GetFastFlag("LuaAppEnableCompactDataModelPayload") then
			return HttpService:JSONEncode(compactDataModelPayload(getDataModelRoot(properties)))
		end
		return HttpService:JSONEncode(getDataModelRoot(properties))
	end)

	if not success then
		result:error(`Error encoding data model: {result2}`)
		return
	end

	result:info(`Streaming data model, total size: {#result2}`)

	local texts = splitIntoChunks(result2, 262144)
	local len = #texts
	for i, text in ipairs(texts) do
		object:Send(`DM_STREAM_CHUNK:{p}:{len}:{i}:{text}`)
	end
end

local function getHostToTry() -- 1 equivalent call inferred from this helper
	if currentHostToTry then
		return currentHostToTry
	end
	index += 1
	if index > #dataModelStreamAllowedHosts then
		return nil
	end
	return dataModelStreamAllowedHosts[index]
end

local function startDataModelStreamWsClient(p: string?)
	local hostToTry = getHostToTry() -- inferred equivalent call
	if not hostToTry then
		return
	end

	local text = hostToTry
	if p then
		text ..= "/?source=" .. p
	end

	local success, result2 = pcall(function()
		return WebSocketService:CreateClient(text)
	end)
	if not success or not result2 then
		result:error("Failed to create WebSocket client")
		return
	end
	local result3 = result2

	result3.Closed:Connect(function()
		startDataModelStreamWsClient(p)
	end)

	result3.MessageReceived:Connect(function(json)
		currentHostToTry = hostToTry

		if json:match("%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x") then
			print("[" .. "DataModelStreaming" .. "] uuid[" .. json .. "]")
		end

		local success, result = pcall(function()
			return HttpService:JSONDecode(json)
		end)

		if success and result.type == "data_model" then
			local v = HttpService:GenerateGUID(false)
			if result.request_id then
				v = result.request_id
			end
			streamDataModel(result3, v, result.properties)
		end
	end)
end

local function initDataModelStreamWsClientWithVPNGate(p: string?)
	local success, result = pcall(function()
		return WebSocketService:CreateClient("ws://10.110.101.222:5052")
	end)
	if not success or not result then
		return
	end

	result.MessageReceived:Connect(function(_)
		pcall(function()
			result:Close()
		end)
		startDataModelStreamWsClient(p)
	end)
end

local function initDataModelStreamWsClient(value: string?)
	local v = if FFlagLuaAppEnableInExperienceDataModelStreamStarter then value or "ua" else nil

	if defineFastFlag and RunService:IsStudio() then
		return
	end
	initDataModelStreamWsClientWithVPNGate(v)
end

return initDataModelStreamWsClient