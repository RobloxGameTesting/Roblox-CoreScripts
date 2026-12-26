local MessagingService = game:GetService("MessagingService")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local json = require(script.Parent.json)

local isStudio = RunService:IsStudio()

local function dlog(...)
	print("[http]", ...)
end

local Cache = {}

Cache.settings = {}
Cache.max_size = math.huge

Cache.data = {}

function Cache.update_settings(list, setting)
	list = type(list) == "table" and list or { list }

	local i = 0
	while i < #list do
		i += 1

		local item = list[i]

		if item:sub(1, 7) == "http://" then
			list[i] = item:sub(8)
			item = list[i]
		elseif item:sub(1, 8) == "https://" then
			list[i] = item:sub(9)
			item = list[i]
		end

		if item:sub(1, 2) == "*." then
			table.insert(list, item:sub(3))
		end

		if not item:find("/") then
			table.insert(list, item .. "/")
			table.insert(list, item .. "/*")
		end
	end

	for _, item in ipairs(list) do
		Cache.settings[item] = setting

		if setting.cache_locally == false and not setting.cache_globally then
			Cache.settings[item] = nil
		end
	end
end

function Cache.cache_locally(list, options)
	options = options or {}
	options.cache_globally = false

	Cache.update_settings(list, options)
end

function Cache.cache_globally(list, options)
	options = options or {}
	options.cache_globally = true

	Cache.update_settings(list, options)
end

function Cache.should_cache(text)
	text = text:split("?")[1]

	for k, _ in pairs(Cache.settings) do
		if text:match(".*://" .. k:gsub("%*", ".*")) then
			return k
		end
	end

	return false
end

function Cache.is_cached(text, key): boolean
	local should_cache = Cache.should_cache(text)
	local setting = Cache.settings[should_cache]

	if not should_cache then
		return false
	end

	if Cache.data[key] ~= nil then
		if setting.expires and tick() - Cache.data[key].timestamp > setting.expires then
			return false
		end

		return true
	end

	if Cache.settings[should_cache].cache_globally then
		if Cache.global_cache_index[key] then
			return true
		end
		return false
	end

	return false
end

Cache.global_cache_index = {}
local dict = {}

local success, result = pcall(function()
	return DataStoreService:GetDataStore("HttpRequestsCache")
end)

if success then
	local success2, result2 = pcall(function()
		return result:GetAsync("index") or {}
	end)
	if success2 then
		Cache.global_cache_index = result2

		Cache.global_cache_update_interval = 20

		coroutine.wrap(function()
			while wait(Cache.global_cache_update_interval) do
				pcall(function()
					local count = 0
					for key, value in pairs(dict) do
						result:SetAsync(key, value)
						count += 1
					end

					if count > 0 then
						dlog(("pushing %s requests to global cache index"):format(count))
					end

					local keys = {}

					result:UpdateAsync("index", function(options)
						options = options or {}
						for key, _ in pairs(dict) do
							table.insert(keys, key)

							options[key] = true
							Cache.global_cache_index[key] = true
						end

						return options
					end)

					if not isStudio then
						MessagingService:PublishAsync("RequestsCacheIndex", json.enc(keys))
					end

					dict = {}
				end)
			end
		end)()

		if not isStudio then
			MessagingService:SubscribeAsync("RequestsCacheIndex", function(p)
				local list = json.dec(p.Data)

				for _, item in ipairs(list) do
					Cache.global_cache_index[item] = true
				end
			end)
		end
	end
end

function Cache.get_expire(text)
	local should_cache = Cache.should_cache(text)

	return Cache.settings[should_cache].expires or math.huge
end

function Cache.get_cached(text, key)
	local should_cache = Cache.should_cache(text)

	local entry = Cache.data[key]
	if entry then
		return entry, "local"
	end

	if success and Cache.settings[should_cache].cache_globally then
		dlog("accessing datastore cache for", key)

		return result:GetAsync(key), "global"
	end
end

function Cache.update_cache(text, key, p)
	print(("[http] %s added to cache"):format(text))

	p.timestamp = tick()

	Cache.data[key] = p

	local should_cache = Cache.should_cache(text)

	if success and Cache.settings[should_cache].cache_globally then
		dlog("queued", key)
		dict[key] = p
	end
end

return Cache