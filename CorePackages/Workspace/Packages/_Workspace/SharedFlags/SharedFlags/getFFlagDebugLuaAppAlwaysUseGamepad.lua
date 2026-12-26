local RunService = game:GetService("RunService")

local SharedFlags = script:FindFirstAncestor("SharedFlags")
local parent = SharedFlags.Parent
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface

game:DefineFastFlag("DebugLuaAppAlwaysUseGamepad", false)

game:DefineFastInt("DebugLuaAppForceGamepad", 0)

return function()
	return game:GetFastFlag("DebugLuaAppAlwaysUseGamepad") and RunService:IsStudio() and isTenFootInterface()
		or game:GetFastInt("DebugLuaAppForceGamepad") > 0
end