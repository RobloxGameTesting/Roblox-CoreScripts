local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent
local Types = require(parent.Types)

local function dispatchEnhancedVideoConfig(p)
	task.spawn(function()
		local enhancedVideoConfig = ReplicatedStorage:WaitForChild("EnhancedVideoConfig", 60)
		if not enhancedVideoConfig or not enhancedVideoConfig:IsA("BindableEvent") then
			return
		end
		enhancedVideoConfig:Fire(p)
	end)
end

return dispatchEnhancedVideoConfig