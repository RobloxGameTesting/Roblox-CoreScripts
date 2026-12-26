local class = {}
class.mt = { __index = class }

function class:new(list)
	local v = {}
	local flag
	if getmetatable(list) == class.mt then flag = true end

	if type(list) == "table" then
		if not flag and #list > 0 then
			for _, item in ipairs(list) do
				v[item] = true
			end
		else
			for k in pairs(list) do
				v[k] = true
			end
		end
	elseif list ~= nil then
		v = { [list] = true }
	end
	return setmetatable(v, class.mt)
end

function class:add(key)
	if key ~= nil then self[key] = true end

	return self
end

function class:remove(key)
	if key ~= nil then self[key] = nil end

	return self
end

function class:tolist()
	local keys = {}
	for key in pairs(self) do
		table.insert(keys, key)
	end
	return keys
end

class.to_list = class.tolist

function class.mt.__add(a, b)
	local result = class:new()
	local result2 = class:new(a)
	local result3 = class:new(b)
	for k in pairs(result2) do
		result[k] = true
	end
	for k in pairs(result3) do
		result[k] = true
	end
	return result
end

function class.mt.__sub(a, b)
	local result = class:new()
	local result2 = class:new(a)
	local result3 = class:new(b)
	for k in pairs(result2) do
		result[k] = true
	end
	for k in pairs(result3) do
		result[k] = nil
	end
	return result
end

function class.mt.__mul(a, b)
	local result = class:new()
	local result2 = class:new(a)
	local result3 = class:new(b)
	for k in pairs(result2) do
		result[k] = result3[k]
	end
	return result
end

function class.mt:__tostring()
	local text = "{"
	local text2 = ""
	for k in pairs(self) do
		text ..= text2 .. tostring(k)
		text2 = ", "
	end
	return text .. "}"
end

local ElementNode = {}
ElementNode.mt = { __index = ElementNode }
function ElementNode:new(index, text, parent, flag, p, p2)
	local self = {
		index = index,
		name = text,
		level = 0,
		parent = nil,
		root = nil,
		nodes = {},
		_openstart = p,
		_openend = p2,
		_closestart = p,
		_closeend = p2,
		attributes = {},
		id = nil,
		classes = {},
		deepernodes = class:new(),
		deeperelements = {},
		deeperattributes = {},
		deeperids = {},
		deeperclasses = {},
	}

	self.attrs = self.attributes
	self.children = self.nodes
	self.descendants = self.deepernodes
	self.descendant_elements = self.deeperelements
	self.descendant_attrs = self.deeperattributes
	self.descendent_ids = self.deeperids
	self.descendant_classes = self.deeperclasses

	if not parent then
		self.name = "root"
		self.root = self
		self._text = text
		local result = string.len(text)
		self._openstart = 1
		self._openend = result
		self._closestart = 1
		self._closeend = result
	elseif flag then
		self.root = parent.root
		self.parent = parent
		self.level = parent.level + 1
		table.insert(parent.nodes, self)
	else
		self.root = parent.root
		self.parent = parent.parent or parent
		self.level = parent.level
		table.insert(parent.parent and parent.parent.nodes or parent.nodes, self)
	end
	return setmetatable(self, ElementNode.mt)
end

function ElementNode:text(): string
	return string.sub(self.root._text, self._openstart, self._closeend)
end
ElementNode.gettext = ElementNode.text

function ElementNode:settext(text)
	self.root._text = text
end

function ElementNode:textonly(): string
	return (self:text():gsub("<[^>]*>", ""))
end

function ElementNode:content(): string
	return string.sub(self.root._text, self._openend + 1, self._closestart - 1)
end
ElementNode.getcontent = ElementNode.content

function ElementNode:addattribute(text, id)
	self.attributes[text] = id
	if string.lower(text) == "id" then
		self.id = id
	elseif string.lower(text) == "class" then
		for class in string.gmatch(id, "%S+") do
			table.insert(self.classes, class)
		end
	end
end

function ElementNode:links()
	local hrefs = {}

	for _, v in ipairs(self:select("a[href]")) do
		if #v.attributes.href > 0 then
			table.insert(hrefs, v.attributes.href)
		end
	end

	return hrefs
end

function ElementNode:absolutelinks(text)
	text = text or self.page_url or ""

	text = text:split("?")[1]:split("#")[1]

	local parts = text:split("://")
	parts = parts[#parts]
	parts = parts:split("/")[1]

	local v = text:find("://") and text:split("://")[1] or "http"

	while text:sub(-1, -1) == "/" do
		text = text:sub(1, -2)
	end

	local result = {}

	for _, v2 in ipairs(self:select("a[href]")) do
		if #v2.attributes.href > 0 then
			local href = v2.attributes.href

			if not href:find("://") then
				if href:sub(1, 2) == "//" then
					href = v .. ":" .. href
				elseif href:sub(1, 1) == "/" then
					href = v .. "://" .. parts .. href
				else
					href = text .. "/" .. href
				end
			end

			table.insert(result, href)
		end
	end

	return result
end

ElementNode.absolute_links = ElementNode.absolutelinks

local function insert(dict, key, state) -- 4 equivalent calls inferred from this helper
	dict[key] = dict[key] or class:new()
	dict[key]:add(state)
end

function ElementNode:close(closestart, closeend)
	if closestart and closeend then
		self._closestart = closestart
		self._closeend = closeend
	end

	local currentState = self
	while true do
		currentState = currentState.parent
		if not currentState then
			break
		end
		currentState.deepernodes:add(self)
		insert(currentState.deeperelements, self.name, self) -- inferred equivalent call
		for k in pairs(self.attributes) do
			insert(currentState.deeperattributes, k, self) -- inferred equivalent call
		end
		if self.id then
			insert(currentState.deeperids, self.id, self) -- inferred equivalent call
		end
		for _, class in ipairs(self.classes) do
			insert(currentState.deeperclasses, class, self) -- inferred equivalent call
		end
	end
end

local function escape(text) -- 2 equivalent calls inferred from this helper
	return string.gsub(text, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
end

local function select(data, text)
	if not text or type(text) ~= "string" or text == "" then return class:new() end
	local dict = {
		[""] = data.deeperelements,
		["["] = data.deeperattributes,
		["#"] = data.deeperids,
		["."] = data.deeperclasses,
	}
	local function match(key: string, text)
		local match2, match3, text2
		if key == "[" then
			text, match2, match3, text2 = string.match(
				text,
				"([^=|%*~%$!%^]+)([|%*~%$!%^]?)(=?)(.*)"
			)
		end

		local result = class:new(dict[key][text])

		if match3 == "=" then
			if #text2 < 2 then text2 = "'" .. text2 .. "'" end
			text2 = string.sub(text2, 2, #text2 - 1)
			if match2 == "!" then result = class:new(data.deepernodes) end
			for k in pairs(result) do
				local attribute = k.attributes[text]

				if
					match2 == "" and attribute ~= text2
					or match2 == "!" and attribute == text2
					or match2 == "|" and string.match(attribute, "^[^-]*") ~= text2
					or match2 == "*" and string.match(attribute, escape(text2)) ~= text2
				then
					result:remove(k)
				elseif match2 == "~" then
					result:remove(k)
					for match4 in string.gmatch(attribute, "%S+") do
						if match4 == text2 then
							result:add(k)
							break
						end
					end
				elseif
					match2 == "^" and string.match(attribute, "^" .. escape(text2)) ~= text2 -- inferred equivalent call
					or match2 == "$" and string.match(attribute, escape(text2) .. "$") ~= text2 -- inferred equivalent call
				then
					result:remove(k)
				end
			end
		end

		return result
	end

	local v, list, v2 = class:new({ data })
	for text2 in string.gmatch(text, "%S+") do
		if text2 == ">" then
			v2 = true
		else
			list = class:new()
			for k in pairs(v) do
				local deepernodes = k.deepernodes
				if v2 then
					deepernodes = class:new(k.nodes)
				end
				list += deepernodes
			end
			v2 = false
			if text2 ~= "*" then
				local v3, v4 = class:new()
				local v5 = 0

				while true do
					local _, finish, match2, match3, match4, v6, v7 = string.find(
						text2,
						"(%(?%)?)([:%[#.]?)([%w-_\\]+)([|%*~%$!%^]?=?)(['\"]?)",
						v5 + 1
					)
					v5 = finish
					local text3 = match4

					if not text3 then
						break
					end
					if match3 == ":" then
						v4 = text3
					else
						if match2 == ")" then
							v4 = nil
						end

						if match3 == "[" and v7 ~= "" then
							local _, finish2, match5 = string.find(
								text2,
								"(%b" .. v7 .. v7 .. ")]",
								v5
							)
							v5 = finish2

							text3 ..= v6 .. match5
						end
						local match5 = match(match3, text3)
						if v4 == "not" then
							v3 += match5
						else
							list *= match5
						end
					end
				end

				list -= v3
				v = class:new(list)
			end
		end
	end

	list = list:tolist()
	table.sort(list, function(a, b)
		return a.index < b.index
	end)
	return list
end

function ElementNode:select(text)
	return select(self, text)
end
ElementNode.mt.__call = select

return ElementNode