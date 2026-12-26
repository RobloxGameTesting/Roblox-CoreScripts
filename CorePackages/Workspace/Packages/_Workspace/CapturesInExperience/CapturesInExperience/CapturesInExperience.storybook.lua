local parent = script.Parent
local parent2 = parent.Parent

local Dash = require(parent2.Dash)
local Roact = require(parent2.Roact)
local SocialTestHelpers = require(parent2.Dev.SocialTestHelpers)
local UIBlox = require(parent2.UIBlox)
local RobloxAppUIBloxConfig = require(parent2.Dev.RobloxAppUIBloxConfig)

local CapturesContext = require(parent.Context.CapturesContext)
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
	name = "CapturesInExperience",
	storyRoot = parent,
	roact = Roact,
	mapDefinition = function(props)
		local joined = Dash.join(v2, props.controls)
		return Dash.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			return Roact.createElement(CapturesContext.Provider, {
				value = { fireAnalyticsEvent = Dash.noop },
			}, {
				Element = Roact.createElement(AppStyleProvider, {
					style = p and v[p.theme] or v.Default,
				}, { Child = mockLocale(props, p) }),
			})
		end
	end,
}