local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent
local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)

local ArgCheck = require(parent.ArgCheck)
local RobloxLocaleIdKey = require(script.Parent.RobloxLocaleIdKey)
local LocalizationRoactContext = require(script.Parent.LocalizationRoactContext)
local localizeStrings = require(script.Parent.localizeStrings)

local LocalizationConsumer = React.Component:extend("LocalizationConsumer")

function LocalizationConsumer:init()
	local localization = self.props.localization

	if localization == nil then
		error("LocalizationConsumer must be below a LocalizationProvider.")
	end

	self.state = { locale = LocalizationService.RobloxLocaleId }

	function self.updateLocalization(locale)
		locale = localization:GetLocale()
		if locale ~= self.state.locale then
			self:setState({ locale = locale })
		end
	end

	self.connections = { localization.changed:connect(self.updateLocalization) }
end

function LocalizationConsumer:willUnmount()
	for _, connection in pairs(self.connections) do
		connection:disconnect()
	end
end

function LocalizationConsumer:render()
	local localization = self.props.localization

	local render = self.props.render
	local stringsToBeLocalized = self.props.stringsToBeLocalized

	ArgCheck.isType(render, "function", "LocalizationConsumer.props.render")
	ArgCheck.isType(stringsToBeLocalized, "table", "LocalizationConsumer.props.stringsToBeLocalized")

	local result = localizeStrings(localization, stringsToBeLocalized)
	result[RobloxLocaleIdKey] = self.state.locale

	return render(result)
end

local function LocalizationContextConsumer(props)
	return React.createElement(LocalizationRoactContext.Consumer, {
		render = function(localization)
			return React.createElement(LocalizationConsumer, {
				localization = localization,
				render = props.render,
				stringsToBeLocalized = props.stringsToBeLocalized,
			})
		end,
	})
end

return LocalizationContextConsumer