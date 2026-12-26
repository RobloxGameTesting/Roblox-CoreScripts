local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)
local GoodSignal = require(parent.GoodSignal)

local function useEventConnection(object, callback, p)
	local result = React.useMemo(function()
		return callback
	end, p)

	React.useEffect(function()
		if object == nil then
			return nil
		end

		if typeof(object) == "RBXScriptSignal" then
			local connection = object:Connect(result)

			return function()
				connection:Disconnect()
			end
		end

		local connection = object:Connect(result)

		return function()
			connection:Disconnect()
		end
	end, { object, result })
end

return useEventConnection