-- 21 of 21 functions are the same as in GenericPagination 0.1.1 (Roblox, MIT) and take their names from there

local inspect = {
	_VERSION = "inspect.lua 3.1.0",
	_URL = "http://github.com/kikito/inspect.lua",
	_DESCRIPTION = "human-readable representations of tables",
	_LICENSE = [[
	  MIT LICENSE

	  Copyright (c) 2013 Enrique García Cota

	  Permission is hereby granted, free of charge, to any person obtaining a
	  copy of this software and associated documentation files (the
	  "Software"), to deal in the Software without restriction, including
	  without limitation the rights to use, copy, modify, merge, publish,
	  distribute, sublicense, and/or sell copies of the Software, and to
	  permit persons to whom the Software is furnished to do so, subject to
	  the following conditions:

	  The above copyright notice and this permission notice shall be included
	  in all copies or substantial portions of the Software.

	  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
	  OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
	  MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
	  IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
	  CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
	  TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
	  SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
	]],
}

local tostring = tostring

inspect.KEY = setmetatable({}, {
	__tostring = function(): string
		return "inspect.KEY"
	end,
})
inspect.METATABLE = setmetatable({}, {
	__tostring = function(): string
		return "inspect.METATABLE"
	end,
})

local function rawpairs(p) -- 3 equivalent calls inferred from this helper
	return next, p, nil
end

local function smartQuote(str) -- 1 equivalent call inferred from this helper
	if str:match('"') and not str:match("'") then
		return "'" .. str .. "'"
	end
	return '"' .. str:gsub('"', '\\"') .. '"'
end

local shortControlCharEscapes = {
	["\7"] = "\\a",
	["\8"] = "\\b",
	["\f"] = "\\f",
	["\n"] = "\\n",
	["\r"] = "\\r",
	["\t"] = "\\t",
	["\11"] = "\\v",
}
local longControlCharEscapes = {}
for i = 0, 31 do
	local ch = string.char(i)
	if not shortControlCharEscapes[ch] then
		shortControlCharEscapes[ch] = "\\" .. i
		longControlCharEscapes[ch] = string.format("\\%03d", i)
	end
end

local function escape(str): string -- 1 equivalent call inferred from this helper
	return (str:gsub("\\", "\\\\"):gsub("(%c)%f[0-9]", longControlCharEscapes):gsub("%c", shortControlCharEscapes))
end

local function isIdentifier(str) -- 1 equivalent call inferred from this helper
	return type(str) == "string" and str:match("^[_%a][_%a%d]*$")
end

local function isSequenceKey(key, sequenceLength): boolean -- 1 equivalent call inferred from this helper
	return type(key) == "number" and key >= 1 and key <= sequenceLength and math.floor(key) == key
end

local defaultTypeOrders = {
	number = 1,
	boolean = 2,
	string = 3,
	table = 4,
	["function"] = 5,
	userdata = 6,
	thread = 7,
}

local function sortKeys(a, b): boolean
	local ta = type(a)
	local tb = type(b)

	if ta == tb and (ta == "string" or ta == "number") then
		return a < b
	end

	local dta, dtb = defaultTypeOrders[ta], defaultTypeOrders[tb]

	if dta and dtb then
		return defaultTypeOrders[ta] < defaultTypeOrders[tb]
	elseif dta then
		return true
	elseif dtb then
		return false
	end

	return ta < tb
end

local function getSequenceLength(metatable) -- 1 equivalent call inferred from this helper
	local len = 1
	local v = rawget(metatable, len)
	while v ~= nil do
		len += 1
		v = rawget(metatable, len)
	end
	return len - 1
end

local function getNonSequentialKeys(metatable)
	local keys = {}
	local keysLength = 0
	local sequenceLength = getSequenceLength(metatable) -- inferred equivalent call

	for key, _ in rawpairs(metatable) do -- inferred equivalent call
		if not isSequenceKey(key, sequenceLength) then -- inferred equivalent call
			keysLength += 1
			keys[keysLength] = key
		end
	end
	table.sort(keys, sortKeys)
	return keys, keysLength, sequenceLength
end

local function countTableAppearances(root, tableAppearances)
	tableAppearances = tableAppearances or {}

	if type(root) == "table" then
		if tableAppearances[root] then
			tableAppearances[root] += 1
		else
			tableAppearances[root] = 1
			for k, root2 in rawpairs(root) do -- inferred equivalent call
				countTableAppearances(k, tableAppearances)
				countTableAppearances(root2, tableAppearances)
			end
			countTableAppearances(getmetatable(root), tableAppearances)
		end
	end

	return tableAppearances
end

local function copySequence(path) -- 1 equivalent call inferred from this helper
	local copy = {}
	local len = #path
	for i = 1, len do
		copy[i] = path[i]
	end
	return copy, len
end

local function makePath(path, ...)
	local keys = { ... }
	local newPath, len = copySequence(path) -- inferred equivalent call
	for i = 1, #keys do
		newPath[len + i] = keys[i]
	end
	return newPath
end

local function processRecursive(process, item, path, visited)
	if item == nil then
		return nil
	end
	if visited[item] then
		return visited[item]
	end

	local processed = process(item, path)
	if type(processed) == "table" then
		local processedCopy = {}
		visited[item] = processedCopy

		for k, item2 in rawpairs(processed) do -- inferred equivalent call
			local processedKey = processRecursive(process, k, makePath(path, k, inspect.KEY), visited)
			if processedKey ~= nil then
				processedCopy[processedKey] = processRecursive(process, item2, makePath(path, processedKey), visited)
			end
		end

		local mt = processRecursive(process, getmetatable(processed), makePath(path, inspect.METATABLE), visited)
		if type(mt) ~= "table" then
			mt = nil
		end
		setmetatable(processedCopy, mt)
		processed = processedCopy
	end
	return processed
end

local Inspector = {}
local Inspector_mt = { __index = Inspector }

function Inspector:puts(...)
	local args = { ... }
	local buffer = self.buffer
	local len = #buffer
	for i = 1, #args do
		len += 1
		buffer[len] = args[i]
	end
end

function Inspector:down(callback)
	self.level += 1
	callback()
	self.level -= 1
end

function Inspector:tabify()
	self:puts(self.newline, string.rep(self.indent, self.level))
end

function Inspector:alreadyVisited(metatable): boolean
	return self.ids[metatable] ~= nil
end

function Inspector:getId(value): string
	local id = self.ids[value]
	if not id then
		local tv = type(value)
		id = (self.maxIds[tv] or 0) + 1
		self.maxIds[tv] = id
		self.ids[value] = id
	end
	return tostring(id)
end

function Inspector:putKey(nonSequentialKey)
	if isIdentifier(nonSequentialKey) then -- inferred equivalent call
		return self:puts(nonSequentialKey)
	end

	self:puts("[")
	self:putValue(nonSequentialKey)
	self:puts("]")
end

function Inspector:putTable(metatable)
	if metatable == inspect.KEY or metatable == inspect.METATABLE then
		self:puts(tostring(metatable))
	elseif self:alreadyVisited(metatable) then
		self:puts("<table ", self:getId(metatable), ">")
	elseif self.level >= self.depth then
		self:puts("{...}")
	else
		if self.tableAppearances[metatable] > 1 then
			self:puts("<", self:getId(metatable), ">")
		end

		local nonSequentialKeys, nonSequentialKeysLength, sequenceLength = getNonSequentialKeys(metatable)
		local mt = getmetatable(metatable)

		self:puts("{")
		self:down(function()
			local count = 0
			for i = 1, sequenceLength do
				if count > 0 then
					self:puts(",")
				end
				self:puts(" ")
				self:putValue(metatable[i])
				count += 1
			end

			for i = 1, nonSequentialKeysLength do
				local nonSequentialKey = nonSequentialKeys[i]
				if count > 0 then
					self:puts(",")
				end
				self:tabify()
				self:putKey(nonSequentialKey)
				self:puts(" = ")
				self:putValue(metatable[nonSequentialKey])
				count += 1
			end

			if type(mt) == "table" then
				if count > 0 then
					self:puts(",")
				end
				self:tabify()
				self:puts("<metatable> = ")
				self:putValue(mt)
			end
		end)

		if nonSequentialKeysLength > 0 or type(mt) == "table" then
			self:tabify()
		elseif sequenceLength > 0 then
			self:puts(" ")
		end

		self:puts("}")
	end
end

function Inspector:putValue(value)
	local tv = type(value)

	if tv == "string" then
		self:puts(smartQuote(escape(value))) -- inferred equivalent call
	elseif tv == "number" or tv == "boolean" or tv == "nil" or tv == "cdata" or tv == "ctype" then
		self:puts(tostring(value))
	elseif tv == "table" then
		self:putTable(value)
	else
		self:puts("<", tv, " ", self:getId(value), ">")
	end
end

function inspect.inspect(root, options): string
	options = options or {}

	local depth = options.depth or math.huge
	local newline = options.newline or "\n"
	local indent = options.indent or "  "
	local process = options.process

	if process then
		root = processRecursive(process, root, {}, {})
	end

	local inspector = setmetatable({
		depth = depth,
		level = 0,
		buffer = {},
		ids = {},
		maxIds = {},
		newline = newline,
		indent = indent,
		tableAppearances = countTableAppearances(root),
	}, Inspector_mt)

	inspector:putValue(root)

	return table.concat(inspector.buffer)
end

setmetatable(inspect, {
	__call = function(self, ...)
		return inspect.inspect(...)
	end,
})

return inspect