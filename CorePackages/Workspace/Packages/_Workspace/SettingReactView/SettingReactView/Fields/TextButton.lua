local SettingReactView = script:FindFirstAncestor("SettingReactView")
local parent = SettingReactView.Parent

local SettingsService = require(parent.SettingsService)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local Enums = Foundation.Enums
local ButtonVariant = Enums.ButtonVariant
local ButtonSize = Enums.ButtonSize

return function(p)
	local text

	if p.text and type(p.text) == "table" then
		local setState
		text, setState = React.useState(p.text:get())
		p.text:connect(setState)
	else
		text = p.text
	end

	local isDisabled = not p.onActivated
	local onActivated = React.useCallback(function()
		if p.onActivated then
			p.onActivated:signal():fire()
		end
	end, { p.onActivated })

	return React.createElement(Button, {
		onActivated = onActivated,
		text = text,
		isDisabled = isDisabled,
		variant = ButtonVariant.Standard,
		size = ButtonSize.Medium,
	})
end