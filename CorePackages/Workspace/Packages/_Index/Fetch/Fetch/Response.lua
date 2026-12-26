local parent = script.Parent.Parent

local LuauPolyfill = require(parent.LuauPolyfill)

local Headers = require(script.Parent.Headers)
local headers = Headers.Headers

local Body = require(script.Parent.Body)
local body = Body.Body

local Response = setmetatable({}, { __index = body })
Response.__index = Response

function Response.new(p, options)
	local options2 = options or {}
	local self = setmetatable(body.new(p), Response)

	self.status = options2.status or 200
	self.statusText = options2.statusText or ""
	self.headers = headers.new(options2.headers or {})
	self.headers.guard = "response"
	self.type = "text"
	self.url = ""
	self.redirected = false
	self.ok = self.status >= 200 and self.status < 300
	return self
end

function Response.error()
	local response = Response.new(nil, { status = 0 })
	response.type = "error"
	return response
end

function Response.redirect(_: string, _: number?)
	error("Response.redirect not implemented")
end

function Response.STATIC_json(_, _)
	error("Response.json static method not implemented")
end

function Response:clone()
	return Response.new(self.body, {
		status = self.status,
		statusText = self.statusText,
		headers = self.headers.headerList,
	})
end

return { Response = Response }