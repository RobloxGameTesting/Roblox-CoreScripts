local HttpService = game:GetService("HttpService")
local Package = script.Parent.Parent

local Promise = require(Package.Promise)

local LuauPolyfill = require(Package.LuauPolyfill)

local Body = {}
Body.__index = Body

function Body.new(body: string?)
	local self = {}

	if type(body) == "string" then
		self.body = body
	elseif body == nil then
		self.body = nil
	else
		error(string.format("Expected string or nil as the first argument to Body.new(), but got: %s", type(body)))
	end

	self.bodyUsed = false
	setmetatable(self, Body)
	return self
end

function Body:arrayBuffer()
	return Promise.new(function(_, reject)
		reject("arrayBuffer not implemented")
	end)
end

function Body:blob()
	return Promise.new(function(_, reject)
		reject("blob not implemented")
	end)
end

function Body:formData()
	return Promise.new(function(_, reject)
		reject("formData not implemented")
	end)
end

function Body:json()
	return Promise.new(function(resolve, reject)
		if self._json then
			resolve(self._json)
			return
		end

		local success, result = pcall(function()
			return HttpService:JSONDecode(self.body)
		end)
		if success then
			self._json = result
			resolve(result)
		else
			reject(
				"Failed to decode response body as JSON. JSON decoding is only supported for Content-Type = application/json"
			)
		end
	end)
end

function Body:text()
	return Promise.new(function(resolve, _)
		resolve(self.body or "")
	end)
end

return { Body = Body }