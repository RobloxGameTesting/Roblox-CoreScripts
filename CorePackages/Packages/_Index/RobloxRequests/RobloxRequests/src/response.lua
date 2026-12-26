local parent = script.Parent.Parent
local lib = parent.lib
local src = parent.src

local nocasetable = require(lib.nocasetable)
local html = require(lib.html)

local json = require(src.json)
local cookies = require(src.cookies)

local list = { "text/html", "application/xhtml+xml" }

local Response = {}
Response.__index = Response
function Response.new(request, data, response_time)
	local self = setmetatable({}, Response)

	self.request = request

	self.response_time = response_time
	self.timestamp = self.request.timestamp

	self.url = request.url
	self.method = request.method

	self.code = data.StatusCode
	self.status_code = data.StatusCode

	self.success = data.Success
	self.ok = self.status_code >= 200 and self.status_code < 300

	self.message = data.StatusMessage
	self.headers = nocasetable(data.Headers)

	self.content = data.Body
	self.text = data.Body

	self.headers["content-type"] = self.headers["content-type"] or "text/plain"

	self.from_cache = false

	local parts = self.headers["content-type"]:split(";")
	self.content_type = parts[1]:lower()
	self.encoding = parts[2] and parts[2]:split("=")[2] or ""

	self.content_length = #self.text

	self.cookies = cookies.new()

	if self.headers["set-cookie"] then
		self.cookies:SetCookie(self.headers["set-cookie"])
	end

	return self
end

function Response:expand() end

function Response:__tostring()
	return self.text
end

function Response:json()
	local success, result = pcall(function()
		return json.dec(self.text)
	end)

	if not success then
		error(("[http] Failed to convert response content to JSON:\n%s"):format(self.text))
	end

	return result
end

function Response:html(flag)
	if flag or table.find(list, self.content_type) then
		return html.parse(self.text, 100_000, tostring(self.url))
	end
	error("[http] Response is not specified as HTML.")
end

function Response:xml(flag)
	if flag or self.content_type:find("+xml") or self.content_type:find("/xml") then
		return html.parse(self.text, 100_000)
	end
	error("[http] Response is not specified as XML.")
end

return Response