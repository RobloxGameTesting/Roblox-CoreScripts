local parent = script.Parent.Parent
local lib = parent.lib
local src = parent.src

local json = require(src.json)
local url = require(lib.url)

local function maybe_number(value)
	local number = tonumber(value)

	return number or value
end

local function trim(part)
	part = part or ""

	while part:sub(1, 1) == " " do
		part = part:sub(2)
	end

	while part:sub(-1, -1) == " " do
		part = part:sub(1, -2)
	end

	return part
end

local class = {}
class.__index = class
function class.new(name, value, options)
	local self = setmetatable({}, class)

	options = options or {}

	self.name = name
	self.value = value

	self.domain = options.domain or ""
	self.path = options.path or ""

	return self
end

function class.fromSet(text)
	local options = {}

	local parts = text:split(";")

	local parts2 = parts[1]:split("=")
	local name = trim(parts2[1])
	local value = trim(parts2[2])

	for i = 2, #parts do
		local parts3 = parts[i]:split("=")
		local text2 = trim(parts3[1]):lower()
		options[text2] = trim(parts3[2])
	end

	return class.new(name, value, options)
end

function class:matches(p): boolean
	if not self.domain then
		return true
	end

	local parsed = url.parse(p)

	if self.domain:sub(1, 1) == "." then
		if parsed.host:sub(-#self.domain, -1) ~= self.domain and parsed.host ~= self.domain:sub(2) then
			return false
		end
	elseif parsed.host ~= self.domain then
		return false
	end

	if self.path and (not parsed.path:sub(1, #self.path)) == self.path then
		return false
	end

	return true
end

local Cookies = {}
Cookies.__index = Cookies
function Cookies.new()
	local self = setmetatable({}, Cookies)

	self.__cookiejar = true

	self.cookies = {}

	return self
end

function Cookies:insert(name, value, options)
	self.cookies[name] = class.new(name, value, options)

	return self
end

function Cookies:SetCookie(text)
	local result = class.fromSet(text)

	self.cookies[result.name] = result
end

function Cookies:delete(key)
	self.cookies[key] = nil
end

function Cookies:string(_)
	local text = ""

	for _, v in pairs(self.cookies) do
		if text then
			text ..= "; "
		end

		text ..= ("%s=%s"):format(v.name, v.value)
	end

	return text
end

function Cookies:__tostring()
	return json.enc(self.domains)
end

return Cookies