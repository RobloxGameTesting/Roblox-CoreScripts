local Url = {}
Url.version = "0.9.0"

Url.options = { separator = "&" }

Url.services = {
	acap = 674,
	cap = 1026,
	dict = 2628,
	ftp = 21,
	gopher = 70,
	http = 80,
	https = 443,
	iax = 4569,
	icap = 1344,
	imap = 143,
	ipp = 631,
	ldap = 389,
	mtqp = 1038,
	mupdate = 3905,
	news = 2009,
	nfs = 2049,
	nntp = 119,
	rtsp = 554,
	sip = 5060,
	snmp = 161,
	telnet = 23,
	tftp = 69,
	vemmi = 575,
	afs = 1483,
	jms = 5673,
	rsync = 873,
	prospero = 191,
	videotex = 516,
}

local set = {
	["-"] = true, _ = true, ["."] = true, ["!"] = true,
	["~"] = true, ["*"] = true, ["'"] = true, ["("] = true,
	[")"] = true, [":"] = true, ["@"] = true, ["&"] = true,
	["="] = true, ["+"] = true, ["$"] = true, [","] = true,
	[";"] = true,
}

local function decode(p, flag): string -- 5 equivalent calls inferred from this helper
	local v = p
	if not flag then
		v = v:gsub("+", " ")
	end
	return (v:gsub("%%(%x%x)", function(p)
		return string.char(tonumber(p, 16))
	end))
end

local function encode(text): string -- 3 equivalent calls inferred from this helper
	return (text:gsub("([^A-Za-z0-9%_%.%-%~])", function(text)
		return string.upper(string.format("%%%02x", string.byte(text)))
	end))
end

local function encodeValue(text): (string, number) -- 1 equivalent call inferred from this helper
	local encoded = encode(text) -- inferred equivalent call
	return encoded:gsub("%%20", "+")
end

local function encodeSegment(text): (string, number)
	local function fn(text)
		if set[text] then
			return text
		end
		return encode(text) -- inferred equivalent call
	end

	return text:gsub("([^a-zA-Z0-9])", fn)
end

local function concat(p, object)
	return p .. object:build()
end

function Url:build()
	local text = ""
	if self.path then
		local path = self.path
		path:gsub("([^/]+)", function(text) return encodeSegment(text) end)
		text ..= tostring(path)
	end
	if self.query then
		local query = tostring(self.query)
		if query ~= "" then
			text ..= "?" .. query
		end
	end
	if self.host then
		local text2 = self.host
		if self.port and self.scheme and Url.services[self.scheme] ~= self.port then
			text2 ..= ":" .. self.port
		end
		local user
		if self.user and self.user ~= "" then
			user = self.user
			if self.password then
				user ..= ":" .. self.password
			end
		end
		if user and user ~= "" then
			text2 = user .. "@" .. text2
		end
		if text2 then
			if text ~= "" then
				text = "//" .. text2 .. "/" .. text:gsub("^/+", "")
			else
				text = "//" .. text2
			end
		end
	end
	if self.scheme then
		text = self.scheme .. ":" .. text
	end
	if self.fragment then
		text ..= "#" .. self.fragment
	end
	return text
end

function Url.buildQuery(items, separator, p): string
	local list = {}
	if not separator then
		separator = Url.options.separator or "&"
	end
	local list2 = {}
	for k in pairs(items) do
		list2[#list2 + 1] = k
	end
	table.sort(list2)
	for _, item in ipairs(list2) do
		local item2 = items[item]
		local v = encode(tostring(item)) -- inferred equivalent call
		if p then
			v = string.format("%s[%s]", tostring(p), tostring(v))
		end
		if type(item2) == "table" then
			list[#list + 1] = Url.buildQuery(item2, separator, v)
		else
			local value = encodeValue(tostring(item2)) -- inferred equivalent call
			if value ~= "" then
				list[#list + 1] = string.format("%s=%s", v, value)
			else
				list[#list + 1] = v
			end
		end
	end
	return table.concat(list, separator)
end

function Url.parseQuery(text, p)
	if not p then
		p = Url.options.separator or "&"
	end

	local self = {}
	for match, v in text:gmatch(string.format("([^%q=]+)(=*[^%q=]*)", p, p)) do
		local result = decode(match) -- inferred equivalent call
		local list = {}
		result = result:gsub("%[([^%]]*)%]", function(text): string
			local v = if string.find(text, "^-?%d+$") then tonumber(text) else decode(text) -- inferred equivalent call

			table.insert(list, v)
			return "="
		end)
		result = result:gsub("=+.*$", "")
		result = result:gsub("%s", "_")
		v = v:gsub("^=+", "")

		if not self[result] then
			self[result] = {}
		end
		if #list > 0 and type(self[result]) ~= "table" then
			self[result] = {}
		elseif #list == 0 and type(self[result]) == "table" then
			self[result] = decode(v) -- inferred equivalent call
		end

		local v2 = self[result]
		for i, item in ipairs(list) do
			if type(v2) ~= "table" then
				v2 = {}
			end
			if item == "" then
				item = #v2 + 1
			end
			if not v2[item] then
				v2[item] = {}
			end
			if i == #list then
				v2[item] = decode(v) -- inferred equivalent call
			end
			v2 = v2[item]
		end
	end
	setmetatable(self, { __tostring = Url.buildQuery })
	return self
end

function Url.setQuery(p, query)
	local currentQuery = query
	if type(currentQuery) == "table" then
		currentQuery = Url.buildQuery(currentQuery)
	end
	p.query = Url.parseQuery(currentQuery)
	return currentQuery
end

function Url.setAuthority(state, authority)
	state.authority = authority
	state.port = nil
	state.host = nil
	state.userinfo = nil
	state.user = nil
	state.password = nil

	authority = authority:gsub("^([^@]*)@", function(userinfo): string
		state.userinfo = userinfo
		return ""
	end)
	authority = authority:gsub("^%[[^%]]+%]", function(host): string
		state.host = host
		return ""
	end)
	authority = authority:gsub(":([^:]*)$", function(port): string
		state.port = tonumber(port)
		return ""
	end)
	if authority ~= "" and not state.host then
		state.host = authority:lower()
	end
	if state.userinfo then
		local userinfo = state.userinfo
		userinfo = userinfo:gsub(":([^:]*)$", function(password): string
			state.password = password
			return ""
		end)
		state.user = userinfo
	end
	return authority
end

function Url.parse(value)
	local self = {}
	Url.setAuthority(self, "")
	Url.setQuery(self, "")

	local text = tostring(value or "")
	text = text:gsub("#(.*)$", function(fragment): string
		self.fragment = fragment
		return ""
	end)
	text = text:gsub("^([%w][%w%+%-%.]*)%:", function(text): string
		self.scheme = text:lower()
		return ""
	end)
	text = text:gsub("%?(.*)", function(query): string
		Url.setQuery(self, query)
		return ""
	end)
	text = text:gsub("^//([^/]*)", function(authority): string
		Url.setAuthority(self, authority)
		return ""
	end)
	self.path = decode(text, true) -- inferred equivalent call

	setmetatable(self, {
		__index = Url,
		__concat = concat,
		__tostring = Url.build,
	})
	return self
end

function Url.removeDotSegments(text)
	local list = {}
	if string.len(text) == 0 then
		return ""
	end
	local flag = false
	local flag2 = false
	if string.sub(text, 1, 1) == "/" then
		flag = true
	end
	if (string.len(text) > 1 or flag == false) and string.sub(text, -1) == "/" then
		flag2 = true
	end

	text:gsub("[^/]+", function(p) table.insert(list, p) end)

	local list2 = {}
	local count = 0

	for _, item in ipairs(list) do
		if item == ".." then
			if count > 0 then
				count -= 1
			end
		elseif item ~= "." then
			count += 1
			list2[count] = item
		end
	end

	local text2 = if #list2 > 0 and count > 0 then table.concat(list2, "/", 1, count) else ""

	if flag then
		text2 = "/" .. text2
	end
	if flag2 then
		text2 ..= "/"
	end
	return text2
end

local function absolutePath(path, text)
	if string.sub(text, 1, 1) == "/" then
		return "/" .. string.gsub(text, "^[%./]+", "")
	end
	local text2 = path
	if text ~= "" then
		text2 = "/" .. text2:gsub("[^/]*$", "")
	end
	text2 ..= text
	text2 = text2:gsub("([^/]*%./)", function(kind)
		if kind ~= "./" then return kind end
		return ""
	end)
	text2 = string.gsub(text2, "/%.$", "/")
	local lastText
	while lastText ~= text2 do
		lastText = text2
		text2 = string.gsub(lastText, "([^/]*/%.%./)", function(kind)
			if kind ~= "../../" then return "" end
			return kind
		end)
	end
	text2 = string.gsub(text2, "([^/]*/%.%.?)$", function(kind)
		if kind ~= "../.." then return "" end
		return kind
	end)
	local lastText2
	while lastText2 ~= text2 do
		lastText2 = text2
		text2 = string.gsub(lastText2, "^/?%.%./", "")
	end
	return "/" .. text2
end

function Url.resolve(value, value2)
	if type(value) == "string" then
		value = Url.parse(value)
	end
	if type(value2) == "string" then
		value2 = Url.parse(value2)
	end
	if value2.scheme then
		return value2
	end
	value2.scheme = value.scheme
	if not value2.authority or value2.authority == "" then
		value2:setAuthority(value.authority)
		if not value2.path or value2.path == "" then
			value2.path = value.path
			local query = value2.query
			if not query or not next(query) then
				value2.query = value.query
			end
		else
			value2.path = absolutePath(value.path, value2.path)
		end
	end
	return value2
end

function Url.normalize(value)
	if type(value) == "string" then
		value = Url.parse(value)
	end
	if value.path then
		local path = value.path
		path = absolutePath(path, "")

		path = string.gsub(path, "//+", "/")
		value.path = path
	end
	return value
end

return Url