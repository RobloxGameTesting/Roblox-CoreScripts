local symbols = require(script.Parent.symbols)
local Spy = require(script.Parent.Spy)
local setReturnValue = require(script.Parent.setReturnValue)
local setSideEffect = require(script.Parent.setSideEffect)

local function isKeyInSpec(metatable, key) -- 2 equivalent calls inferred from this helper
	local entry = metatable[symbols.Spec]
	if entry then
		local success, result = pcall(function()
			return entry[key]
		end)
		return success and result
	end

	return true
end

local MagicMock = {}
MagicMock.is = require(script.Parent.isAMagicMock)

local class = {}
function class:__tostring(): string
	local metatable = getmetatable(self)
	local texts = { "id=" .. metatable[symbols.Address] }

	local entry = metatable[symbols.Name]
	if entry ~= nil and entry ~= "mock" then
		table.insert(texts, "name=" .. entry)
	end

	return "<MagicMock " .. table.concat(texts, " ") .. ">"
end

function class:__index(key)
	local metatable = getmetatable(self)
	if not isKeyInSpec(metatable, key) then -- inferred equivalent call
		error(string.format("MagicMock Error: Cannot index key %q since it is out of spec.", tostring(key)))
	end

	local none = metatable[symbols.Children][key]
	if none == nil then
		local magicMock = MagicMock.new({ name = metatable[symbols.Name] .. "." .. tostring(key) })
		metatable[symbols.Children][key] = magicMock
		return magicMock
	elseif none == symbols.None then
		return nil
	end
	return none
end

function class:__newindex(key, value)
	local metatable = getmetatable(self)
	if not isKeyInSpec(metatable, key) then -- inferred equivalent call
		error(string.format("MagicMock Error: Cannot write key %q since it is out of spec", tostring(key)))
	end

	if type(value) == "function" then
		local _, v = Spy.new(value)
		value = v
	elseif value == nil then
		value = symbols.None
	end

	if key == symbols.ReturnValue then
		metatable[symbols.ReturnValue] = { value, n = 1 }
	else
		metatable[symbols.Children][key] = value
	end
end

local function isTuple(byIsTuple) -- 2 equivalent calls inferred from this helper
	if type(byIsTuple) == "table" and byIsTuple[symbols.isTuple] then
		return not MagicMock.is(byIsTuple)
	end
end

local function getReturnValue(metatable, ...)
	if metatable[symbols.ReturnValue] then
		return metatable[symbols.ReturnValue]
	end

	local entry = metatable[symbols.SideEffect]
	if entry then
		entry.calls += 1
		if type(entry.value) == "function" or Spy.is(entry.value) then
			return { entry.value(...) }
		elseif type(entry.value) == "table" then
			local calls = entry.calls

			local v = if isTuple(entry.value) then entry.value.values[calls] else entry.value[calls] -- inferred equivalent call

			if v then
				return { v }
			end
			error("MagicMock Error: SideEffect iteration reached")
		else
			error("MagicMock Error: Invalid SideEffect")
		end
	end

	return nil
end

function class:__call(...)
	local metatable = getmetatable(self)
	local state = {
		args = table.pack(...),
		result = getReturnValue(metatable, ...),
	}
	if state.result == nil then
		local magicMock = MagicMock.new({ name = metatable[symbols.Name] .. "()" })
		state.result = { magicMock, n = 1 }
		metatable[symbols.ReturnValue] = state.result
	elseif state.result == symbols.None then
		state.result = { n = 1 }
	elseif isTuple(state.result[1]) then -- inferred equivalent call
		local entry = state.result[1]
		state.result = entry.values
	end

	table.insert(metatable[symbols.Calls], state)
	return table.unpack(state.result)
end

local function operation(p) -- 8 equivalent calls inferred from this helper
	return function(value, value2)
		local metatable, text

		if type(value) ~= "string" and getmetatable(value) then
			metatable = getmetatable(value)
			text = string.format("__%s()", p)
		else
			metatable = getmetatable(value2)
			text = string.format("__r_%s()", p)
		end

		local entry = metatable[symbols.Operations][text]
		if entry == nil then
			local magicMock = MagicMock.new({ name = metatable[symbols.Name] .. "." .. text })
			metatable[symbols.Operations][text] = magicMock
			return magicMock
		end
		return entry
	end
end

class.__add = operation("add") -- inferred equivalent call
class.__sub = operation("sub") -- inferred equivalent call
class.__div = operation("div") -- inferred equivalent call
class.__mul = operation("mul") -- inferred equivalent call
class.__mod = operation("mod") -- inferred equivalent call
class.__pow = operation("pow") -- inferred equivalent call
class.__unm = operation("neg") -- inferred equivalent call
class.__concat = operation("concat") -- inferred equivalent call

function MagicMock.new(options)
	options = options or {}

	local function getName() -- 1 equivalent call inferred from this helper
		if options.name then
			return options.name
		elseif options.spec then
			return tostring(options.spec)
		end
		return "mock"
	end

	local v = {}
	local dict = {
		[symbols.isMagicMock] = true,
		[symbols.Address] = tostring(v),
		[symbols.Name] = getName(), -- inferred equivalent call
		[symbols.Operations] = {},
		[symbols.Calls] = {},
		[symbols.Children] = {},
		[symbols.Spec] = options.spec or nil,
		[symbols.ReturnValue] = nil,
		[symbols.SideEffect] = nil,
	}

	for k, v2 in pairs(class) do
		dict[k] = v2
	end

	local self = setmetatable(v, dict)
	if options.returnValue then
		setReturnValue(self, options.returnValue)
	end
	if options.sideEffect then
		setSideEffect(self, options.sideEffect)
	end

	return self
end

function MagicMock.is(value): boolean
	local metatable = getmetatable(value)
	if metatable then
		return metatable[symbols.isMagicMock] ~= nil
	end

	return false
end

return MagicMock