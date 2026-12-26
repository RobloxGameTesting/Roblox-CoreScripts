local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local BuildAppStorage = require(BuildExperience.Storage.BuildAppStorage)
local PromptQueueTypes = require(script.Parent.PromptQueueTypes)

local function entryKey(userId: number, sessionId: string): string -- 1 equivalent call inferred from this helper
	return `{userId}:{sessionId}`
end

local function isFiniteNumber(value): boolean -- 3 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function isValidId(id): boolean -- 3 equivalent calls inferred from this helper
	return type(id) == "string" and #id >= 1 and #id <= 64 and string.match(id, "^[%w_%-]+$") ~= nil
end

local function validString(value, p: number) -- 9 equivalent calls inferred from this helper
	if type(value) == "string" and utf8.len(value) ~= nil and utf8.len(value) <= p then
		return value
	end
	return nil
end

local function sanitizeImages(images)
	if type(images) ~= "table" then
		return nil
	end
	local list = {}
	for _, image in images do
		local uri = if type(image) == "table" then validString(image.uri, 20000) else nil -- inferred equivalent call
		if uri ~= nil and uri ~= "" and #list < 8 then
			table.insert(list, { uri = uri })
		end
	end
	return if #list > 0 then list else nil
end

local function sanitizeResources(resources)
	if type(resources) ~= "table" then
		return nil
	end
	local list = {}
	for _, resource in resources do
		if type(resource) ~= "table" or #list >= 16 then
			continue
		end

		local kind = validString(resource.type, 100) -- inferred equivalent call
		if kind == "resource_link" then
			local uri = validString(resource.uri, 20000) -- inferred equivalent call
			if uri ~= nil then
				table.insert(list, {
					type = kind,
					uri = uri,
					name = validString(resource.name, 20000) or uri, -- inferred equivalent call
					mimeType = validString(resource.mimeType, 200), -- inferred equivalent call
				})
			end
		elseif kind == "resource" and type(resource.resource) == "table" then
			local resource2 = resource.resource
			local uri = validString(resource2.uri, 20000) -- inferred equivalent call
			local text = validString(resource2.text, 40000) -- inferred equivalent call
			if uri ~= nil and text ~= nil then
				table.insert(list, {
					type = kind,
					resource = { uri = uri, text = text, mimeType = validString(resource2.mimeType, 200) }, -- inferred equivalent call
				})
			end
		end
	end
	return if #list > 0 then list else nil
end

local function sanitizeOp(op)
	if type(op) ~= "table" then
		return nil
	end
	local op2 = op.op
	if op2 == "add" then
		local item = op.item
		if type(item) ~= "table" or not isValidId(item.id) then -- inferred equivalent call
			return nil
		end
		local text = if item.text ~= nil then validString(item.text, 100_000) else nil -- inferred equivalent call
		if item.text ~= nil and text == nil then
			return nil
		end
		local result = sanitizeImages(item.images)
		local resources = sanitizeResources(item.resources)
		if (text == nil or text == "") and result == nil and resources == nil then
			return nil
		end
		local images
		if result ~= nil then
			images = {}
			for _, v in result do
				table.insert(images, { uri = v.uri })
			end
		end

		return { op = "add", item = { id = item.id, text = text, resources = resources, images = images } }
	elseif op2 == "remove" then
		if isValidId(op.id) then -- inferred equivalent call
			return { op = "remove", id = op.id }
		end
	elseif op2 == "move" then
		if isValidId(op.id) and isFiniteNumber(op.toIndex) and op.toIndex >= 1 and op.toIndex <= 1000 then -- inferred equivalent call
			return { op = "move", id = op.id, toIndex = math.floor(op.toIndex) }
		end
	elseif op2 == "pause" then
		if op.reason == "failed" or op.reason == "stopped" then
			return { op = "pause", reason = op.reason }
		end
	elseif op2 == "resume" then
		return { op = "resume" }
	end
	return nil
end

local function sanitizeOutbox(outbox, p: number, expiryMs: number)
	local result = {}
	local v = 0
	if type(outbox) ~= "table" then
		return result, 0
	end
	local len = math.min(#outbox, 200)
	local v2 = v + (#outbox - len)
	local set = {}
	for i = 1, len do
		local item = outbox[i]
		local op = if type(item) == "table" then sanitizeOp(item.op) else nil
		if
			op == nil
			or type(item.key) ~= "string"
			or item.key == ""
			or #item.key > 100
			or set[item.key]
			or not isFiniteNumber(item.addedAtMs) -- inferred equivalent call
			or expiryMs < p - item.addedAtMs
		then
			v2 += 1
		else
			set[item.key] = true
			table.insert(result, {
				key = item.key,
				op = op,
				optimistic = item.optimistic == true,
				addedAtMs = item.addedAtMs,
				attempted = if item.attempted == true then true else nil,
			})
		end
	end
	return result, v2
end

local function dropNewest(outbox)
	for i = #outbox, 1, -1 do
		local op = outbox[i].op
		if op.op == "add" then
			local id = op.item.id
			local count = 0
			for j = #outbox, 1, -1 do
				local op2 = outbox[j].op
				local flag = op2.op == "add" and op2.item.id == id
					or (op2.op == "remove" or op2.op == "move") and op2.id == id
				if flag then
					table.remove(outbox, j)
					count += 1
				end
			end
			return count
		end
	end
	table.remove(outbox)
	return 1
end

local function createServerQueuePersistence(data)
	local appStorageService = data.appStorageService or game:GetService("AppStorageService")
	local v = if data.enabled ~= nil then data.enabled else game:GetEngineFeature("BuildAppStorageKey")
	local nowMs = data.nowMs or function()
		return DateTime.now().UnixTimestampMillis
	end
	local expiryMs = data.expiryMs or 86_400_000
	local maxEntries = data.maxEntries or 8
	local maxEntryBytes = data.maxEntryBytes or 48000
	local encode = data.encode or function(value): string
		return HttpService:JSONEncode(value)
	end
	local decode = data.decode or function(json: string)
		return HttpService:JSONDecode(json)
	end
	local log = data.log or function(_: string) end
	local key = entryKey(data.userId, data.sessionId) -- inferred equivalent call

	local function readAll()
		local success, result = pcall(function()
			return appStorageService:GetItem(BuildAppStorage.STORAGE_KEY)
		end)
		if not success then
			return nil, "read_error"
		end
		if type(result) ~= "string" or result == "" then
			return {}, nil
		end
		local success2, result2 = pcall(decode, result)
		if not success2 or type(result2) ~= "table" then
			return nil, "malformed"
		end
		return result2, nil
	end

	local function readEntry() -- 1 equivalent call inferred from this helper
		if not v then
			return nil
		end
		local all = readAll()
		if all == nil then
			return nil
		end
		local serverPromptQueues = all.serverPromptQueues
		local serverPromptQueue = if type(serverPromptQueues) == "table" then serverPromptQueues[key] else nil
		return if type(serverPromptQueue) == "table" then serverPromptQueue else nil
	end

	local function pruneEntries(serverPromptQueues, savedAtMs: number)
		local list = {}
		for key, serverPromptQueue in serverPromptQueues do
			local savedAtMs2 = if type(serverPromptQueue) == "table" then serverPromptQueue.savedAtMs else nil
			if not isFiniteNumber(savedAtMs2) or savedAtMs - savedAtMs2 > expiryMs then -- inferred equivalent call
				serverPromptQueues[key] = nil
			else
				table.insert(list, { key = key, savedAtMs = savedAtMs2 })
			end
		end
		table.sort(list, function(a, b)
			return a.savedAtMs > b.savedAtMs
		end)
		for i = maxEntries + 1, #list do
			serverPromptQueues[list[i].key] = nil
		end
	end

	local function update(callback): boolean
		if not v then
			return false
		end
		local all, v2 = readAll()
		if all == nil then
			log(`[ServerQueue] save failed reason={v2 or "read_error"}`)
			return false
		end
		local serverPromptQueues = if type(all.serverPromptQueues) == "table" then all.serverPromptQueues else {}
		local serverPromptQueue = serverPromptQueues[key]
		local serverPromptQueue2 = if type(serverPromptQueue) == "table" then serverPromptQueue else {}
		if not callback(serverPromptQueue2) then
			return true
		end
		local savedAtMs = nowMs()
		serverPromptQueue2.savedAtMs = savedAtMs
		local hasOutbox = type(serverPromptQueue2.outbox) == "table" and #serverPromptQueue2.outbox > 0
		serverPromptQueues[key] = if hasOutbox then serverPromptQueue2 else nil
		pruneEntries(serverPromptQueues, savedAtMs)
		all.serverPromptQueues = if next(serverPromptQueues) ~= nil then serverPromptQueues else nil
		local success, result = pcall(encode, all)
		if not success or type(result) ~= "string" then
			log("[ServerQueue] save failed reason=encode")
			return false
		end
		local success2 = pcall(function()
			appStorageService:SetItem(BuildAppStorage.STORAGE_KEY, result)
			appStorageService:Flush()
		end)
		if not success2 then
			log("[ServerQueue] save failed reason=write_error")
			return false
		end
		return true
	end

	local function entrySize(p) -- 1 equivalent call inferred from this helper
		local success, result = pcall(encode, p)
		return if success and type(result) == "string" then #result else math.huge
	end

	local set = {}

	return {
		load = function()
			local entry = readEntry() -- inferred equivalent call
			if entry == nil then
				return {}
			end
			local result, v = sanitizeOutbox(entry.outbox, nowMs(), expiryMs)
			if v > 0 then
				log(`[ServerQueue] outbox restore dropped={v}`)
			end
			for _, v2 in result do
				set[v2.key] = true
			end
			return result
		end,
		save = function(items)
			update(function(p): boolean
				local clone = table.clone(items)
				local result = sanitizeOutbox(p.outbox, nowMs(), expiryMs)
				for _, v in result do
					if not set[v.key] then
						table.insert(clone, v)
					end
				end
				for _, item in items do
					set[item.key] = true
				end

				local dict = {}
				for k, key in clone do
					dict[key] = k
				end
				table.sort(clone, function(a, b): boolean
					if a.addedAtMs ~= b.addedAtMs then
						return a.addedAtMs < b.addedAtMs
					end
					return dict[a] < dict[b]
				end)
				local outbox = {}
				for _, v in clone do
					table.insert(outbox, {
						key = v.key,
						op = v.op,
						optimistic = v.optimistic,
						addedAtMs = v.addedAtMs,
						attempted = v.attempted,
					})
				end
				p.outbox = outbox

				local sum = 0
				while #outbox > 0 and entrySize(p) > maxEntryBytes do -- inferred equivalent call
					sum += dropNewest(outbox)
				end
				if sum > 0 then
					log(`[ServerQueue] outbox too large for storage, not saved={sum}`)
				end
				if #outbox == 0 then
					p.outbox = nil
				end
				return true
			end)
		end,
	}
end

return createServerQueuePersistence