local HttpService = game:GetService("HttpService")

local function toError(err)
	if typeof(err) == "table" and typeof(err.message) == "string" then
		local result = {}
		for k, v in err do
			if typeof(k) == "string" then
				result[k] = v
			end
		end
		return result
	end
	return { message = debug.traceback(tostring(err)) }
end

local function createShell(data)
	local reconnectInterval = data.reconnectInterval or 2
	local webSocketService = data.webSocketService
	local dict = {}

	local dict2 = {}
	local contexts = {}
	local currentResult
	local debounce = false
	local debounce2 = false

	local shell = ({})

	local function methodNames() -- 1 equivalent call inferred from this helper
		local keys = {}
		for key in dict do
			table.insert(keys, key)
		end
		table.sort(keys)
		return keys
	end

	function shell.hello()
		return { contexts = table.clone(contexts), methods = methodNames() } -- inferred equivalent call
	end

	local function sendHello() -- 4 equivalent calls inferred from this helper
		local currentResult2 = currentResult
		if currentResult2 == nil then
			return
		end
		pcall(function()
			currentResult2:Send(HttpService:JSONEncode({
				jsonrpc = "2.0",
				method = "shell.hello",
				params = shell.hello(),
			}))
		end)
	end

	dict["shell.methods"] = function()
		return shell.hello()
	end

	function shell.registerMethods(text: string, items)
		if text == "" or string.find(text, ".", 1, true) then
			error(`DevShell: namespace "{text}" must be non-empty and contain no "."`, 2)
		end
		if text == "shell" then
			error('DevShell: namespace "shell" is reserved', 2)
		end
		local v = dict2[text] and dict2[text][items]
		if v then
			return v
		end
		local dict3 = {}
		for k, item in items do
			local text2 = `{text}.{k}`
			if dict[text2] ~= nil then
				error(`DevShell: method "{text2}" is already registered`, 2)
			end
			dict3[text2] = item
		end
		for k, v2 in dict3 do
			dict[k] = v2
		end
		sendHello() -- inferred equivalent call

		local function unregister()
			for k, v in dict3 do
				if dict[k] == v then
					dict[k] = nil
				end
			end
			dict3 = {}
			local entry = dict2[text]
			if entry and entry[items] == unregister then
				entry[items] = nil
			end
			sendHello() -- inferred equivalent call
		end
		dict2[text] = dict2[text] or {}
		dict2[text][items] = unregister
		return unregister
	end

	function shell.handleRequest(data)
		local isTable = typeof(data) == "table"
		local state = {
			id = if isTable then data.id else nil,
			jsonrpc = if isTable then data.jsonrpc else nil,
			result = nil,
			error = nil,
		}

		if not isTable or typeof(data.method) ~= "string" then
			state.error = { message = "Invalid JSON-RPC request" }
			return state
		end

		local fn = dict[data.method]
		if fn == nil and not string.find(data.method, ".", 1, true) then
			fn = dict[`memory.{data.method}`]
		end
		if fn == nil then
			state.error = { message = string.format('Unknown method "%s"', data.method) }
			return state
		end

		local success, result = xpcall(function()
			return fn(data.params)
		end, toError)
		if success then
			state.result = result
		else
			state.error = result
		end
		return state
	end

	function shell.isConnected(): boolean
		return currentResult ~= nil
	end

	local connectWithRetry

	local function tryConnect(): boolean
		if currentResult ~= nil then
			return true
		end

		local currentWebSocketService = webSocketService
		if currentWebSocketService == nil then
			return false
		end
		local success, result = pcall(function()
			return currentWebSocketService:CreateClient(data.host)
		end)
		if not success or not result then
			return false
		end
		currentResult = result

		result.Closed:Connect(function()
			if currentResult ~= result then
				return
			end
			currentResult = nil
			if not debounce then
				return
			end

			task.delay(reconnectInterval, connectWithRetry)
		end)

		result.MessageReceived:Connect(function(json: string)
			pcall(function()
				local data = HttpService:JSONDecode(json)
				if typeof(data) == "table" and data.id == nil then
					return
				end
				result:Send(HttpService:JSONEncode(shell.handleRequest(data)))
			end)
		end)
		sendHello() -- inferred equivalent call

		return true
	end

	function connectWithRetry()
		if debounce2 or not debounce then
			return
		end
		debounce2 = true
		task.spawn(function()
			while debounce and currentResult == nil and not tryConnect() do
				task.wait(reconnectInterval)
			end
			debounce2 = false
		end)
	end

	function shell.start(p)
		if not table.find(contexts, p.context) then
			table.insert(contexts, p.context)
			sendHello() -- inferred equivalent call
		end
		if debounce or not data.enabled then
			return
		end
		if webSocketService == nil then
			local success, result = pcall(function()
				return game:GetService("WebSocketService")
			end)
			if not success or result == nil then
				return
			end
			webSocketService = result
		end
		debounce = true
		connectWithRetry()
	end

	function shell.stop()
		debounce = false
		local currentResult2 = currentResult
		currentResult = nil
		if currentResult2 then
			pcall(function()
				currentResult2:Close()
			end)
		end
	end

	return shell
end

return createShell