-- 9 of 9 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Types = require(Dash.Types)

local function throwNotImplemented(tags) -- 7 equivalent calls inferred from this helper
	local Error = require(Dash.Error)

	local NotImplemented = Error.new(
		"NotImplemented",
		'The method "{methodName}" is not implemented on the class "{className}"'
	)
	NotImplemented:throw(tags)
end

local function defaultConstructor()
	return {}
end

local function class(name: string, constructor)
	local classConstructor = constructor or defaultConstructor
	local Class = { name = name }

	function Class.new(...)
		local instance = classConstructor(...)
		setmetatable(instance, {
			__index = Class,
			__tostring = Class.toString,
			__eq = Class.equals,
			__lt = Class.__lt,
			__le = Class.__le,
			__add = Class.__add,
			__sub = Class.__sub,
			__mul = Class.__mul,
			__div = Class.__div,
			__mod = Class.__mod,
		})
		instance.Class = Class
		instance:_init(...)
		return instance
	end

	function Class:_init() end

	function Class.isInstance(value)
		local ok, isInstance = pcall(function(): boolean
			local metatable = getmetatable(value)
			while metatable do
				if metatable.__index == Class then
					return true
				end
				metatable = getmetatable(metatable.__index)
			end
			return false
		end)
		return ok and isInstance
	end

	function Class.extend(self, subClassName: string, subClassConstructor)
		local SubClass = class(subClassName, subClassConstructor or Class.new)
		setmetatable(SubClass, { __index = self })
		return SubClass
	end

	function Class.toString(p)
		return p.name
	end

	function Class.equals(a, b): boolean
		return rawequal(a, b)
	end

	function Class.__lt(self, _)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__lt",
			className = name,
		})
	end

	function Class.__le(self, _)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__le",
			className = name,
		})
	end

	function Class.__add(_)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__add",
			className = name,
		})
	end
	function Class.__sub(_)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__sub",
			className = name,
		})
	end
	function Class.__mul(_)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__mul",
			className = name,
		})
	end
	function Class.__div(_)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__div",
			className = name,
		})
	end
	function Class.__mod(_)
		throwNotImplemented({ -- inferred equivalent call
			methodName = "__mod",
			className = name,
		})
	end

	return Class
end

return class