local parent = script.Parent
local parent2 = parent.Parent

local SettingsService = require(parent2.SettingsService)
local SettingEnum = SettingsService.SettingEnum
local React = require(parent2.React)
local fields = parent.Fields
local Toggle = require(fields.Toggle)
local TextButton = require(fields.TextButton)

return function(props)
	local element = {}
	if props.field_type == SettingEnum.Toggle then
		element = React.createElement(Toggle, props)
	elseif props.field_type == SettingEnum.TextButton then
		element = React.createElement(TextButton, props)
	end
	return element
end