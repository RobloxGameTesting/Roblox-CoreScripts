local SettingReactView = script:FindFirstAncestor("SettingReactView")
local parent = SettingReactView.Parent

local SettingsService = require(parent.SettingsService)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Toggle = Foundation.Toggle

return function(p)
	local isChecked, setIsChecked = React.useState(p.onChanged:get())
	p.onChanged:connect(function(flag: boolean)
		setIsChecked(flag)
	end)
	local onActivated = React.useCallback(function()
		p.onChanged:set(not isChecked)
	end, { isChecked })

	return React.createElement(Toggle, {
		label = "",
		isDisabled = false,
		isChecked = isChecked,
		onActivated = onActivated,
	})
end