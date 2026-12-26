-- 4 of 4 functions are the same as in Dash 3.3.1 (Roblox/dash, MIT) and take their names from there

local Dash = script.Parent
local Error = require(Dash.Error)
local format = require(Dash.format)

local ReadonlyKey = Error.new(
	"ReadonlyKey",
	"Attempted to write to readonly key {key:?} of frozen object {objectName:?}"
)
local MissingKey = Error.new("MissingKey", "Attempted to read missing key {key:?} of frozen object {objectName:?}")

local function freeze(objectName: string, object, throwIfMissing: boolean?)
	local proxy = {}

	assert(
		type(object) == "table",
		`Attempted to call Dash.freeze with argument #2 of type {type(object)}, but it should be table `
	)

	setmetatable(proxy, {
		__index = function(_, key)
			local value = object[key]
			if value == nil and throwIfMissing then
				MissingKey:throw({
					key = key,
					objectName = objectName,
				})
			end
			return value
		end,
		__newindex = function(_, key)
			ReadonlyKey:throw({
				key = key,
				objectName = objectName,
			})
		end,
		__len = function()
			return #object
		end,
		__tostring = function()
			return format("Frozen({})", objectName)
		end,
		__call = function(self, ...)
			return object(...)
		end,
	})

	return proxy
end

return freeze