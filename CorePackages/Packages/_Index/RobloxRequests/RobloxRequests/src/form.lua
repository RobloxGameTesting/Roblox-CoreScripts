local parent = script.Parent.Parent
local lib = parent.lib
local src = parent.src

local HttpService = game:GetService("HttpService")

local mimetypes = require(lib.mimetypes)
local b64 = require(lib.b64)

local function randomString(count)
	local text = ""

	for _ = 1, count do
		text ..= string.char(math.random(97, 122))
	end

	return text
end

local File = {}
File.__index = File
function File.new(...)
	local self = setmetatable({}, File)

	self.__IsFile = true

	self.name = "unknown"
	self.content = ""
	self.content_type = nil

	local args = { ... }
	if #args == 1 then
		self.content = args[1]
	elseif #args >= 2 then
		self.name = args[1]
		self.content = args[2]
		self.content_type = args[3]
	end

	if not self.content_type then
		local parts = self.name:split(".")
		parts = parts[#parts]

		self.content_type = mimetypes[parts:lower()] or "text/plain"
	end

	if type(self.content) ~= "string" then
		error(("[http] Invalid file content for file %s"):format(self.name))
	end

	return self
end

function File:__tostring(): string
	return ("File('%s', '%s')"):format(self.name, self.content_type)
end

local FormData = {}
FormData.__index = FormData
function FormData.new(options)
	local self = setmetatable({}, FormData)
	self.__FormData = true

	options = options or {}

	self.boundary = "--FormBoundary-" .. randomString(28)
	self.content_type = "application/x-www-form-urlencoded"

	self.fields = {}
	for k, option in pairs(options) do
		self:AddField(k, option)
	end

	return self
end

function FormData:AddField(name, value)
	if value.__IsFile then
		self.content_type = 'multipart/form-data; boundary="' .. self.boundary .. '"'
	end

	table.insert(self.fields, {
		Name = name,
		Value = value,
	})
end

function FormData:build()
	local text = ""

	if self.content_type == "application/x-www-form-urlencoded" then
		for _, field in ipairs(self.fields) do
			if field.Value.__IsFile then
				error("[http] URL encoded forms cannot contain any files")
			end

			if field.Name:find("=") or field.Name:find("&") then
				error("[http] Form field names must not contain '=' or '&'")
			end

			if type(field.Value) == "table" then
				for _, v in ipairs(field.Value) do
					if #text > 0 then
						text ..= "&"
					end

					text ..= field.Name .. "=" .. HttpService:UrlEncode(v)
				end
			else
				if #text > 0 then
					text ..= "&"
				end

				text ..= field.Name .. "=" .. HttpService:UrlEncode(field.Value)
			end
		end
	else
		for _, field in pairs(self.fields) do
			text ..= "--" .. self.boundary .. "\r\n"

			local v = field.Value

			text ..= ('Content-Disposition: form-data; name="%s"'):format(field.Name)

			if field.Value.__IsFile then
				v = field.Value.content

				text ..= ('; filename="%s"'):format(field.Value.name)
				text ..= "\r\nContent-Type: " .. field.Value.content_type

				if field.Value.content_type:sub(1, 5) ~= "text/" then
					v = b64.encode(v)
					text ..= "\r\nContent-Transfer-Encoding: base64"
				end
			end

			text ..= "\r\n\r\n" .. v .. "\r\n"
		end
		text ..= "--" .. self.boundary .. "--"
	end

	return text
end

return {
	FormData = FormData,
	File = File,
}