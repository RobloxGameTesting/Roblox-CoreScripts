local parent = script.Parent.Parent
local lib = parent.lib
local src = parent.src

local request = require(src.request)
local cookies = require(src.cookies)
local ratelimit = require(src.ratelimit)
local util = require(src.util)

local function randomString(count)
	local text = ""

	for _ = 1, count do
		text ..= string.char(math.random(97, 122))
	end

	return text
end

local Session = {}
Session.__index = Session
function Session.new(base_url)
	local self = setmetatable({}, Session)

	self.headers = {}
	self.cookies = cookies.new()

	self.base_url = base_url or ""

	self._ratelimit = nil
	self.ignore_ratelimit = false

	self.before_request = nil
	self.after_request = nil

	self.no_stats = false

	self.log = true

	return self
end

function Session:set_ratelimit(key, value: number?)
	if not key then
		self:disable_ratelimit()
	end

	value = value or 60

	if self._ratelimit then
		ratelimit.ratelimit[self._ratelimit.id] = nil
	end

	local text = "http.session-" .. randomString(12)

	self._ratelimit = ratelimit.get(text, key, value)
end

function Session:disable_ratelimit()
	if self._ratelimit then
		ratelimit.ratelimit[self._ratelimit.id] = nil
		self._ratelimit = nil
	end
end

function Session:set_headers(headers)
	for k, header in pairs(headers) do
		self.headers[k] = header
	end

	return self
end

function Session:Request(p, text, options)
	options = options or {}

	if text:sub(1, 7) ~= "http://" and text:sub(1, 8) ~= "https://" then
		text = self.base_url .. text
	end

	local log = self.log
	if options.log ~= nil then
		log = options.log
	end

	local object = request.new(p, text, {
		headers = self.headers,
		query = options.query,
		data = options.data,
		log = log,
		cookies = options.cookies or self.cookies,
		ignore_ratelimit = options.ignore_ratelimit or self.ignore_ratelimit,
		no_stats = self.no_stats or false,
	})

	if self._ratelimit then
		table.insert(object._ratelimits, self._ratelimit)
	end

	object:set_headers(options.headers or {})

	function object._callback(p)
		for _, v in ipairs(p.cookies.cookies) do
			table.insert(self.cookies.cookies, v)
		end
	end

	return object
end

function Session:request(p, text, options)
	options = options or {}

	local result = self:Request(p, text, options)
	return result:send()
end
Session.send = util.deprecate(Session.request, "0.5", "Session:send")

function Session:promise_request(p, text, options)
	options = options or {}

	local result = self:Request(p, text, options)
	return result:send(true)
end
Session.promise_send = util.deprecate(Session.promise_request, "0.5", "Session:promise_send")

for _, v in pairs({ "GET", "POST", "HEAD", "OPTIONS", "PUT", "DELETE", "PATCH" }) do
	Session[v:lower()] = function(object, p, p2)
		return object:send(v, p, p2)
	end

	Session["promise_" .. v:lower()] = function(object, p, p2)
		return object:promise_send(v, p, p2)
	end
end

return Session