local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")

local parent = PlayerContextualMenu.Parent

local Dash = require(parent.Dash)
local Roact = require(parent.Dev.Roact)
local SocialTestHelpers = require(parent.Dev.SocialTestHelpers)
local UIBlox = require(parent.UIBlox)

local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

local mockLocale = SocialTestHelpers.StoryHelpers.mockLocale

UIBlox.init(RobloxAppUIBloxConfig)

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

Roact.setGlobalConfig({ elementTracing = true })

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
	name = "PlayerContextualMenu",
	storyRoot = PlayerContextualMenu,
	roact = Roact,
	mapDefinition = function(props)
		local joined = Dash.join(v2, props.controls)
		return Dash.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			return Roact.createElement(AppStyleProvider, {
				style = p and v[p.theme] or v.Default,
			}, { Child = mockLocale(props, p) })
		end
	end,
}