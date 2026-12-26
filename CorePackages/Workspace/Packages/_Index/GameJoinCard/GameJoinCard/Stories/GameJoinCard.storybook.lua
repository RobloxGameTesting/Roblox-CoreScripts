local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)
local Cryo = require(parent.Dev.Cryo)
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local DesignTokenProvider = Style.DesignTokenProvider
local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale
local Rodux = require(parent.Dev.Rodux)
local RoactRodux = require(parent.Dev.RoactRodux)

local v = {}

local function createStore(_)
	return Rodux.Store.new(function()
		return {
			ScreenSize = Vector2.new(600, 600),
			TopBar = { topBarHeight = 0 },
			GlobalGuiInset = { left = 0, top = 0, right = 0, bottom = 0 },
		}
	end, {}, { Rodux.thunkMiddleware })
end

return {
	name = "GameJoinCard",
	storyRoot = GameJoinCard.Stories,
	roact = React,
	reactRoblox = ReactRoblox,
	mapDefinition = function(props)
		local joined = Cryo.Dictionary.join(v, props.controls or {})
		return Cryo.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(p)
			local withDarkTheme = p.theme == nil or p.theme ~= "Light"
			return React.createElement(StyleProviderWithDefaultTheme, {
				withDarkTheme = withDarkTheme,
				withUiModeSupport = false,
			}, {
				React.createElement(RoactRodux.StoreProvider, { store = createStore(nil) }, {
					designTokenProvider = React.createElement(DesignTokenProvider, {
						tokenMappers = {},
					}, {
						Child = mockLocale(props, p),
					}),
				}),
			})
		end
	end,
}