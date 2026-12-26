local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactRoblox = require(parent2.ReactRoblox)
local Foundation = require(parent2.Foundation)
local Localization = require(parent2.InExperienceLocales).Localization
local LocalizationProvider = require(parent2.Localization).LocalizationProvider

local FoundationProvider = Foundation.FoundationProvider

local localization = Localization.new(LocalizationService.RobloxLocaleId)

local function StoryBookMapStory(props)
	return function(props2)
		return React.createElement(LocalizationProvider, { localization = localization }, {
			FoundationProvider = React.createElement(
				FoundationProvider,
				{ colorMode = Foundation.Enums.ColorMode.Dark },
				{
					Child = React.createElement(props, props2),
				}
			),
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