local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local ReactRoblox = require(parent2.ReactRoblox)
local Localization = require(parent2.InExperienceLocales).Localization
local LocalizationProvider = require(parent2.Localization).LocalizationProvider
local KeybindContextProvider = require(parent.Context.KeybindContextProvider)
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local FoundationProvider = Foundation.FoundationProvider

local function StoryBookMapStory(props)
	return function(props2)
		return React.createElement(LocalizationProvider, { localization = localization }, {
			KeybindContextProvider = React.createElement(KeybindContextProvider, nil, {
				FoundationProvider = React.createElement(
					FoundationProvider,
					{ colorMode = Foundation.Enums.ColorMode.Dark },
					{ React.createElement(props, props2) }
				),
			}),
		})
	end
end

return {
	name = parent.Name,
	storyRoot = parent,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = StoryBookMapStory,
}