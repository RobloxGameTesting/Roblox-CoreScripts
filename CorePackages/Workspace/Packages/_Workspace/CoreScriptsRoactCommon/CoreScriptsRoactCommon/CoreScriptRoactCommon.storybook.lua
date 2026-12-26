local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local FoundationStorybookMiddleware = require(script.Parent.FoundationStorybookMiddleware)

local localization = Localization.new("en-us")

local function wrapWithProviders(p) -- 1 equivalent call inferred from this helper
	return function(props)
		return React.createElement(LocalizationProvider, { localization = localization }, {
			Child = React.createElement(p, props),
		})
	end
end

local function StoryBookMapStory(props)
	return FoundationStorybookMiddleware(wrapWithProviders(props)) -- inferred equivalent call
end

return {
	name = CoreScriptsRoactCommon.Name,
	storyRoot = CoreScriptsRoactCommon,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = StoryBookMapStory,
}