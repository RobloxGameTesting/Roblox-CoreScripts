local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local ReactUtils = require(parent.ReactUtils)
local React = require(parent.React)

local function useExternalEvent(object, callback)
	React.useEffect(function()
		if object == nil then
			return nil
		end

		local connection = object:Connect(callback)
		return function()
			connection:Disconnect()
		end
	end, { object, callback })
end

return useExternalEvent