local Package = script.Parent.Parent
local parent = Package.Parent

local FFlagPlayerListReskin = require(Package.Flags.FFlagPlayerListReskin)
local FFlagEnableMobilePlayerListOnGamepad = require(Package.Flags.FFlagEnableMobilePlayerListOnGamepad)

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local function isGamepadPreferredInput(preferredInput, flag: boolean): boolean -- 1 equivalent call inferred from this helper
	return preferredInput == Enum.PreferredInput.Gamepad or flag and preferredInput == Enum.PreferredInput.MicroGamepad
end

local function isReskinConsoleMobileRoute(p, data)
	local v = if data ~= nil then data.isReskinEnabled else FFlagPlayerListReskin
	local v2
	if data ~= nil then
		v2 = data.isGamepadMobileEnabled
	else
		v2 = FFlagEnableMobilePlayerListOnGamepad
	end

	local v3
	if data ~= nil then
		v3 = data.isMicroGamepadEnabled
	else
		v3 = FFlagLuaSupportMicroGamepadPreferredInput
	end

	if not v then
		return false
	end

	local gamepadPreferredInput = isGamepadPreferredInput(p.preferredInput, v3) -- inferred equivalent call
	if
		(p.preferredInput == Enum.PreferredInput.Touch or gamepadPreferredInput)
		and p.displaySize == Enum.DisplaySize.Large
	then
		return true
	end

	return v2 and gamepadPreferredInput
end

return isReskinConsoleMobileRoute