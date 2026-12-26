local TextChatService = game:GetService("TextChatService")

local function connectHistoryReplay(callback, callback2)
	local service = callback2 and callback2.service or TextChatService
	local fn = callback2 and callback2.defer or function(callback)
		task.defer(callback)
	end

	local success, result = pcall(function()
		return service.CoreMessageReceived
	end)
	if not success or not result then
		return
	end

	local list = {}
	local flag = false

	local function flush()
		flag = false
		local v = list
		list = {}
		callback(v)
	end

	result:Connect(function(p)
		if p.IsHistorical ~= true or p.TextSource == nil then
			return
		end

		table.insert(list, p)
		if not flag then
			flag = true
			fn(flush)
		end
	end)

	pcall(function()
		service:ChatIsLoaded()
	end)
end

return connectHistoryReplay