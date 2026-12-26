local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local KeybindContext = require(Package.Context.KeybindContext)

local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)
local useAbilities = if FFlagHelpPageCCL then require(script.Parent.useAbilities) else nil

return function()
	local keybind = React.useContext(KeybindContext)
	local abilities = if FFlagHelpPageCCL then useAbilities() else nil

	if abilities == nil or keybind.controls == nil then
		return keybind
	end

	local controls = {}
	for k, control in keybind.controls do
		if k ~= "Jump" then
			controls[k] = control
		end
	end
	for k, ability in abilities do
		controls[k] = ability
	end

	return {
		groups = keybind.groups,
		controls = controls,
		abilitiesAvailable = true,
	}
end