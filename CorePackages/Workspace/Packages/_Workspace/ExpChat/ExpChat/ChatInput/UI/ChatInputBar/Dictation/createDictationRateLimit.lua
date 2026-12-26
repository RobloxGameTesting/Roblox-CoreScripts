local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Signal = require(parent.AppCommonLib).Signal
local ExpChatShared = require(parent.ExpChatShared)
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local function createDictationRateLimit(p)
	local signal = Signal.new()

	local function onIncomingMessage(p2, userId: number?): boolean
		if not p.getIsListening() or userId == nil then
			return false
		end
		if p2.Status ~= Enum.TextChatMessageStatus.Floodchecked then
			return false
		end

		local textSource = p2.TextSource
		if textSource ~= nil and textSource.UserId ~= userId then
			return false
		end

		local success, result2 = pcall(function()
			signal:fire()
		end)
		if not success then
			result:error("Failed to stop dictation after a rate limit: {}", tostring(result2))
		end
		return true
	end

	local function getStoppedMessage(object)
		local success, result = pcall(function()
			return object:FormatByKey("CoreScripts.TextChat.MessageStatus.Warning.DictationRateLimited")
		end)
		return if success then result else ""
	end

	return {
		stopRequested = signal,
		onIncomingMessage = onIncomingMessage,
		getStoppedMessage = getStoppedMessage,
	}
end

return createDictationRateLimit