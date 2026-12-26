local parent = script.Parent.Parent
local lib = parent.lib
local src = parent.src
local parent2 = parent.Parent

local HttpService = game:GetService("HttpService")

local url = require(lib.url)
local Promise = require(parent2.Promise)

local json = require(src.json)
local response = require(src.response)
local cookies = require(src.cookies)
local ratelimit = require(src.ratelimit)
local util = require(src.util)

local cache = require(src.cache)

local Request = {}
Request.__index = Request
function Request.new(text, input_url, options)
	local self = setmetatable({}, Request)

	options = options or {}

	local parsed = url.parse(input_url)
	local headers = options.headers or {}

	self.method = text:upper()
	self.url = parsed
	self.input_url = input_url
	self.headers = headers
	self.query = {}
	self.data = nil

	self._ratelimits = { ratelimit.get("http", 250, 30) }

	self.ignore_ratelimit = options.ignore_ratelimit or false

	if options.data then
		self:set_data(options.data)
	end

	self:set_query(options.query or {})

	local cookies2 = options.cookies or {}
	if not cookies2.__cookiejar then
		local object = cookies.new()

		if cookies2 then
			for k, v in pairs(cookies2) do
				object:insert(k, v)
			end
		end

		cookies2 = object
	end

	self.cookies = cookies2
	self.headers.Cookie = cookies2:string(input_url)

	self._callback = nil

	self._log = options.log == nil or options.log

	return self
end

function Request:set_headers(headers)
	for k, header in pairs(headers) do
		self.headers[k] = header
	end

	return self
end
Request.update_headers = util.deprecate(Request.set_headers, "0.5", "update_headers")

function Request:set_query(query)
	for k, item in pairs(query) do
		self.query[k] = item
	end

	self.url:setQuery(self.query)

	return self
end
Request.update_query = util.deprecate(Request.set_headers, "0.5", "update_query")

function Request:set_data(data)
	if type(data) == "table" then
		if data.__FormData then
			self.headers["Content-Type"] = data.content_type
			data = data:build()
		else
			data = json.enc(data)
			self.headers["Content-Type"] = "application/json"
		end
	end

	self.data = data

	return self
end

function Request:_ratelimit(): boolean
	for _, ratelimit in ipairs(self._ratelimits) do
		if not ratelimit:request() then
			return false
		end
	end

	return true
end

function Request:_send()
	local v = {}
	v.Url = self.url:build()
	v.Method = self.method
	v.Headers = self.headers

	if self.data ~= nil then
		v.Body = self.data
	end

	local v2 = v.Url:sub(-1, -1) == "/" and v.Url:sub(1, -2) or v.Url

	local text = ("Request_%s_%s_%s"):format(self.method, v2, v.Body or "")

	if self.method:upper() == "GET" and cache.is_cached(v.Url, text) then
		local startTime = tick()
		local cached, v3 = cache.get_cached(v.Url, text)

		if startTime - cached.timestamp <= cache.get_expire(v.Url) then
			local object = response.new(self, cached, tick() - startTime)
			object.from_cache = true

			print("[http]", v3:upper(), "CACHE |", object.method, object.url)
			return object
		end
	end

	local count = 0
	local found = false
	local result, async

	while count < 5 do
		if self.ignore_ratelimit or self:_ratelimit() then
			local startTime = tick()

			async = HttpService:RequestAsync(v)
			result = response.new(self, async, tick() - startTime)
			self.timestamp = startTime
			found = true
			break
		end

		warn("[http] Rate limit exceeded. Retrying in 5 seconds")

		count += 1
		wait(5)
	end

	if not found then
		error("[http] Rate limit still exceeded after 5 attempts")
	end

	if self._log then
		local text2 = tostring(math.floor(self._ratelimits[#self._ratelimits]:consumption() * 1000) * 0.1) .. "%"

		print("[http]", result.code, result.message, "|", result.method, result.url, "(", text2, "ratelimit )")
	end

	if self._callback then
		self._callback(result)
	end

	if self.method:upper() == "GET" and result.ok and cache.should_cache(v.Url) then
		cache.update_cache(v.Url, text, async)
	end

	return result
end

function Request:send(flag)
	if flag then
		return Promise.new(function(resolve, reject)
			local success, result = pcall(self._send, self)

			if success and result.ok then
				resolve(result)
			elseif success then
				reject({ request_sent = true, response = result })
			else
				reject({ request_sent = false, error = result })
			end
		end)
	end
	return self:_send()
end

function Request:promise()
	return self:send(true)
end

return Request