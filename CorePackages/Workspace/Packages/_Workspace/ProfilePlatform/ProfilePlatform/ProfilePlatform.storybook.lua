local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Roact = require(parent.Dev.Roact)

local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local UIBlox = require(parent.UIBlox)
local Cryo = require(parent.Cryo)
local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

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

local function fn(state)
	return Rodux.Store.new(function()
		return Cryo.Dictionary.join(state, { ScreenSize = Vector2.new(600, 600) })
	end, {}, { Rodux.thunkMiddleware })
end

return {
	name = "ProfilePlatform",
	storyRoot = ProfilePlatform,
	roact = Roact,
	roactRodux = RoactRodux,
	mapDefinition = function(props)
		local joined = Cryo.Dictionary.join(v2, props.controls or {})
		return Cryo.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			local state = p.definition.state or {}
			return Roact.createElement(AppStyleProvider, {
				style = p and v[p.theme] or v.Default,
			}, {
				storeProvider = Roact.createElement(RoactRodux.StoreProvider, { store = fn(state) }, {
					Child = mockLocale(props, p),
				}),
			})
		end
	end,
}