local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local UIBlox = require(parent.UIBlox)

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))

local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale

local Cryo = require(parent.Cryo)
local Roact = require(parent.Dev.Roact)

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local v = {
	Default = {
		themeName = "Light",
		fontName = "Gotham",
	},
	Light = {
		themeName = "Light",
		fontName = "Gotham",
	},
	Dark = {
		themeName = "Dark",
		fontName = "Gotham",
	},
}

local v2 = { language = "en-us" }

return {
	name = "FriendsMenu",
	storyRoot = FriendsMenu,
	roact = Roact,
	mapDefinition = function(props)
		local joined = Cryo.Dictionary.join(v2, props.controls or {})
		return Cryo.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			return Roact.createElement(AppStyleProvider, {
				style = p and v[p.theme] or v.Default,
			}, { Child = mockLocale(props, p) })
		end
	end,
}