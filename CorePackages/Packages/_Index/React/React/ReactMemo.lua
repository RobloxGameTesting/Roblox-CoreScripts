-- 4 of 4 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local Shared = require(Packages.Shared)
local console = Shared.console
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local inspect = LuauPolyfill.util.inspect

local ReactSymbols = Shared.ReactSymbols
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE
local REACT_ELEMENT_TYPE = ReactSymbols.REACT_ELEMENT_TYPE
local isValidElementType = Shared.isValidElementType
local getComponentName = Shared.getComponentName

local exports = {}

function exports.memo(type_, compare)
	if ReactGlobals.__DEV__ and not isValidElementType(type_) then
		local info = ""
		if type_ == nil or typeof(type_) == "table" and #Object.keys(type_) == 0 then
			info ..= " You likely forgot to export your component from the file it's defined in, or you might have mixed up default and named imports."
		end

		local typeString

		if type_ == nil then
			typeString = "nil"
		elseif Array.isArray(type_) then
			typeString = "array"
		elseif type_ ~= nil and typeof(type_) == "table" and type_["$$typeof"] == REACT_ELEMENT_TYPE then
			typeString = string.format(
				"<%s />",
				getComponentName(type_.type) or "UNKNOWN"
			)

			info = " Did you accidentally export a JSX literal or Element instead of a component?"
		else
			typeString = typeof(type_)
			if type_ ~= nil then
				info = "\n" .. inspect(type_)
			end
		end
		console.error(
			"memo: The first argument must be a component. Instead received: `%s`.%s",
			typeString,
			info
		)
	end

	local elementType = {
		["$$typeof"] = REACT_MEMO_TYPE,
		type = type_,
		compare = compare or nil,
	}

	if ReactGlobals.__DEV__ then
		local name

		setmetatable(elementType, {
			__index = function(self, key)
				if key == "displayName" then
					return name
				end
				return rawget(self, key)
			end,
			__newindex = function(self, key, value)
				if key == "displayName" then
					name = value

					if typeof(type_) == "table" and type_.displayName == nil then
						type_.displayName = name
					end
				else
					rawset(self, key, value)
				end
			end,
		})
	end

	return elementType
end

return exports