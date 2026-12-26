local StarterGui = game:GetService("StarterGui")

local parent = script.Parent.Parent

local SetRespawnBehavior = require(parent.Actions.SetRespawnBehavior)

local function registerSetCores(object)
	StarterGui:RegisterSetCore("ResetButtonCallback", function(value)
		local v = true
		local v2

		if typeof(value) == "boolean" then
			v = value
			v2 = nil
		elseif typeof(value) == "Instance" and value:IsA("BindableEvent") then
			v = true
			v2 = value
		else
			error("ResetButtonCallback must be set to a BindableEvent or a boolean", 0)
		end

		object:dispatch(SetRespawnBehavior(v, v2))
	end)
end

return registerSetCores