local parent = script.Parent.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local instanceof = LuauPolyfill.instanceof

local Headers = require(script.Parent.Headers)
local headers = Headers.Headers

local Body = require(script.Parent.Body)
local body = Body.Body

local AbortSignal = require(script.Parent.AbortSignal)
local abortSignal = AbortSignal.AbortSignal

local Request = setmetatable({}, { __index = body })
Request.__index = Request

function Request.new(value, options)
	local options2 = options or {}
	local url
	local v

	if type(value) == "string" then
		url = value
		v = {}
	elseif instanceof(value, Request) then
		url = value.url
		v = value
	else
		error("The first argument of Request.new() must be a string or Request object")
	end

	local body2 = if not options2.body and instanceof(value, Request) then value.body else nil
	local self = setmetatable(body.new(options2.body or body2), Request)

	self.method = options2.method or v.method or "GET"
	if (options2.body or body2) and (self.method == "GET" or self.method == "HEAD") then
		error(string.format("'body' should not be provided as an option for request method %s", self.method))
	end

	self.url = url
	local headers2 = v.headers or headers.new()
	self.headers = if options2.headers then headers.new(options2.headers) else headers2
	self.cache = options2.cache or v.cache or Enum.HttpCachePolicy.None
	self.signal = options2.signal or v.signal or abortSignal.abort("Request Cancelled")

	self.destination = "document"
	self.referrer = "client"
	self.referrerPolicy = "no-referrer"
	self.mode = options2.mode or "cors"
	self.credentials = options2.credentials or v.credentials or "omit"
	self.redirect = options2.redirect or v.redirect or "error"
	self.integrity = options2.integrity or v.integrity or ""
	self.keepalive = options2.keepalive or v.keepalive or false
	self.isReloadNavigation = false
	self.isHistoryNavigation = false
	self.duplex = options2.duplex or v.duplex or "half"

	return self
end

function Request.clone(value)
	return Request.new(value)
end

return { Request = Request }