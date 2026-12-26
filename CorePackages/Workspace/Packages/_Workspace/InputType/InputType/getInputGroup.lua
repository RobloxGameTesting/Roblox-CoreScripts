local parent = script.Parent.Parent
local InputTypeConstants = require(script.Parent.InputTypeConstants)
local InputTypeMap = require(script.Parent.InputTypeMap)

local getFFlagDebugLuaAppAlwaysUseGamepad = require(parent.SharedFlags).getFFlagDebugLuaAppAlwaysUseGamepad

local function getInputGroup(key)
	if getFFlagDebugLuaAppAlwaysUseGamepad() then
		return InputTypeConstants.Gamepad
	end
	return InputTypeMap[key] or InputTypeConstants.None
end

return getInputGroup