local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local useForwardRef = require(script.Parent.useForwardRef)

local function usePropertiesBase(p, callback, flag: boolean, ...)
	local list = Array.concat({}, ...)
	local callback2 = React.useCallback(function(instance)
		local function onPropChange() -- 2 equivalent calls inferred from this helper
			callback(table.unpack(Array.map(list, function(item)
				return instance[item]
			end)))
		end
		local thread
		local function fn()
			if not thread then
				thread = task.defer(function()
					thread = nil
					onPropChange() -- inferred equivalent call
				end)
			end
		end
		local mapped = Array.map(list, function(propertyName)
			return instance:GetPropertyChangedSignal(propertyName)
				:Connect(if flag then fn else onPropChange)
		end)

		onPropChange() -- inferred equivalent call

		return function()
			for _, connection in mapped do
				connection:Disconnect()
			end
			if thread then
				task.cancel(thread)
			end
		end
	end, { callback, table.concat(list, ",") })
	return useForwardRef(p, callback2)
end

return usePropertiesBase