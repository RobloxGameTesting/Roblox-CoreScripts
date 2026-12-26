local SocialCards = script:FindFirstAncestor("SocialCards")

local parent = SocialCards.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)
local UIBlox = require(parent.Dev.UIBlox)

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local v = {
	Default = Foundation.Enums.ColorMode.Dark,
	Light = Foundation.Enums.ColorMode.Light,
	Dark = Foundation.Enums.ColorMode.Dark,
}

local byPlatform = {
	Default = "Desktop",
	Desktop = "Desktop",
	Console = "Console",
}

return {
	name = SocialCards.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	storyRoot = SocialCards,
	mapStory = function(props)
		return function(props2)
			local colorMode = props2 and v[props2.theme] or v.Default
			return React.createElement(Foundation.FoundationProvider, {
				colorMode = colorMode,
				device = props2 and byPlatform[props2.platform] or "Desktop",
			}, {
				AppStyleProvider = React.createElement(AppStyleProvider, {
					style = {
						themeName = colorMode.themeName,
						fontName = "Gotham",
					},
				}, {
					Child = React.createElement(props, props2),
				}),
			})
		end
	end,
}