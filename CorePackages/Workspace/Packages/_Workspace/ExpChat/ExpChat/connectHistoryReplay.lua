local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local isHistoricalMessage = require(ExpChat.isHistoricalMessage)

local function connectCoreMessageReceived(service, fn): boolean -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return service.CoreMessageReceived
	end)
	if not success or not result then
		return false
	end

	result:Connect(fn)
	return true
end

local function connectHistoryReplay(callback, callback2)
	local service = callback2 and callback2.service or TextChatService
	local fn = callback2 and callback2.defer or function(callback)
		task.defer(callback)
	end

	local list = {}
	local flag = false

	local function flush()
		flag = false
		local v = list
		list = {}
		callback(v)
	end

	if connectCoreMessageReceived(service, function(p) -- inferred equivalent call
		if not isHistoricalMessage(p) or p.TextSource == nil then
			return
		end

		table.insert(list, p)
		if not flag then
			flag = true
			fn(flush)
		end
	end) then
		pcall(function()
			service:ChatIsLoaded()
		end)
	end
end

return connectHistoryReplay