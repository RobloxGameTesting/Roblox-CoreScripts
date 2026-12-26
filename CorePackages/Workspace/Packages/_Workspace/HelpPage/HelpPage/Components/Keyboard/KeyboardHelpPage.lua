local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useKeybinds = require(Package.Hooks.useKeybinds)
local KeyboardGroup = require(script.Parent.KeyboardGroup)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)
local View = Foundation.View

local function KeyboardHelpPage()
	local keybinds = useKeybinds()
	local controls = keybinds.controls
	local groups = keybinds.groups

	local children = React.useMemo(function()
		if controls == nil or groups == nil then
			return nil
		end

		local valuesByKey = {}

		for _, group in groups do
			valuesByKey[group.id] = {
				controls = {},
				group = group,
			}
		end

		for k, control in controls do
			if control.keyboardInput ~= nil then
				local group = control.keyboardInput.group

				if valuesByKey[group.id] ~= nil then
					valuesByKey[group.id].controls[k] = control
				end
			end
		end

		local children = {}

		for _, props in valuesByKey do
			if next(props.controls) ~= nil then
				table.insert(
					children,
					React.createElement(View, {
						tag = "auto-y padding-xxsmall",
						LayoutOrder = props.group.layoutOrder,
						Size = UDim2.new(1 / 3, -1, 0, 0),
						key = props.group.id,
					}, React.createElement(KeyboardGroup, props))
				)
			end
		end

		return children
	end, { controls, groups })

	if children == nil then
		return nil
	end

	return React.createElement(View, {
		tag = {
			["col wrap align-x-left align-y-top size-full-0 auto-y"] = FFlagHelpPageCCL,
			["row wrap align-x-left align-y-top size-full-0 auto-y"] = not FFlagHelpPageCCL,
		},
	}, children)
end

return React.memo(KeyboardHelpPage)