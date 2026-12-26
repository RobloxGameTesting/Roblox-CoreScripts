local DiscoverabilityModal = script:FindFirstAncestor("DiscoverabilityModal")
local parent = DiscoverabilityModal.Parent
local dependencies = require(DiscoverabilityModal.dependencies)
local Roact = dependencies.Roact
local Dash = dependencies.Dash
local UIBlox = dependencies.UIBlox
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale

UIBlox.init(RobloxAppUIBloxConfig)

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
	name = "DiscoverabilityModal",
	storyRoot = DiscoverabilityModal,
	roact = Roact,
	mapDefinition = function(props)
		local joined = Dash.join(v2, props.controls or {})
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