local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local ReactRoblox = require(parent2.ReactRoblox)
local Foundation = require(parent2.Foundation)

local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local FFlagPlayerListContrastingTeamText = require(parent.Flags.FFlagPlayerListContrastingTeamText)

local colorModes = {
	Default = ColorMode.Dark,
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local function mapStory(props)
	return function(props2)
		local settings = props2.settings

		if not FFlagPlayerListContrastingTeamText then
			local UserGameSettings = UserSettings():GetService("UserGameSettings")
			local preferredTransparency = if settings then settings.preferredTransparency else nil

			React.useEffect(function()
				local preferredTransparency = UserGameSettings.PreferredTransparency
				return function()
					UserGameSettings.PreferredTransparency = preferredTransparency
				end
			end, {})

			React.useEffect(function()
				if preferredTransparency == nil then
					return
				end
				UserGameSettings.PreferredTransparency = preferredTransparency
			end, { preferredTransparency })
		end

		return React.createElement(FoundationProvider, {
			colorMode = colorModes[props2.theme] or ColorMode.Dark,
			preferences = settings,
			scale = if settings then settings.scale else nil,
		}, {
			Child = React.createElement(props, props2),
		})
	end
end

return {
	name = "PlayerList",
	storyRoots = { parent },
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}