local parent = script.Parent
local parent2 = parent.Parent

local parent3 = parent2.Parent
local Roact = require(parent3.Roact)
local t = require(parent3.t)

local LocaleRoactContext = require(parent.LocaleRoactContext)

local RobloxAppLocales = require(parent3.RobloxAppLocales)
local Localization = RobloxAppLocales.Localization

local LocaleProvider = Roact.Component:extend("LocaleProvider")

LocaleProvider.validateProps = t.interface({ locale = t.string })

function LocaleProvider:render()
	local localization = Localization.new(self.props.locale)
	return Roact.createElement(LocaleRoactContext.Provider, { value = localization }, self.props[Roact.Children])
end

return LocaleProvider