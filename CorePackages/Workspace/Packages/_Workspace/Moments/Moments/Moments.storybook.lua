local LocalizationService = game:GetService("LocalizationService")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Localization = require(parent.RobloxAppLocales).Localization

local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local FoundationProvider = Foundation.FoundationProvider

local colorModes = {
	Dark = ColorMode.Dark,
	Light = ColorMode.Light,
}

local function mapStory(props)
	return function(props2)
		local localization = React.useMemo(function()
			return Localization.new(LocalizationService.RobloxLocaleId)
		end, {})

		return React.createElement(LocalizationProvider, { localization = localization }, {
			Foundation = React.createElement(FoundationProvider, {
				colorMode = colorModes[props2.theme] or ColorMode.Dark,
				device = Device[props2.platform] or Device.Phone,
				preferences = props2.settings,
				scale = props2.settings and props2.settings.scale,
			}, {
				Child = React.createElement(props, props2),
			}),
		})
	end
end

return {
	name = "Moments",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { Moments },
}