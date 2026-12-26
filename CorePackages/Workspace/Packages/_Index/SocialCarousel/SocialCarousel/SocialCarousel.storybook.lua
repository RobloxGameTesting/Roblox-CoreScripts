local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local Roact = require(parent.Dev.Roact)

local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local UIBlox = require(parent.UIBlox)
local Cryo = require(parent.Cryo)
local Style = require(parent.Style)
local ApolloClient = require(parent.ApolloClient)
local Foundation = require(parent.Foundation)
local RoactNavigation = require(parent.RoactNavigation)
local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)
local UniversalAppPolicy = require(parent.UniversalAppPolicy).UniversalAppPolicy

UIBlox.init(RobloxAppUIBloxConfig)

local FoundationProvider = Foundation.FoundationProvider
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local mockApolloClient = require(parent.GraphQLServer).ApolloClientTestUtils.mockApolloClient
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device

Roact.setGlobalConfig({ elementTracing = true })

local v = { language = "en-us" }

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local devices = {
	Console = Device.Console,
	Desktop = Device.Desktop,
}

local function fn(state)
	return Rodux.Store.new(function()
		return Cryo.Dictionary.join(state, {
			ScreenSize = Vector2.new(600, 600),
			TopBar = { topBarHeight = 0 },
			GlobalGuiInset = { left = 0, top = 0, right = 0, bottom = 0 },
		})
	end, {}, { Rodux.thunkMiddleware })
end

return {
	name = "SocialCarousel",
	storyRoot = SocialCarousel,
	roact = Roact,
	roactRodux = RoactRodux,
	mapDefinition = function(props)
		local joined = Cryo.Dictionary.join(v, props.controls or {})
		return Cryo.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(props2)
			local colorMode = colorModes[props2.theme]
			local state = props2.definition.state or {}
			return Roact.createElement(
				StyleProviderWithDefaultTheme,
				{ withDarkTheme = true, withUiModeSupport = false },
				{
					Roact.createElement(UniversalAppPolicy.Provider, {
						policy = {
							function()
								return {
									useGridPageLayout = function(): boolean
										return true
									end,
								}
							end,
						},
					}, {
						navigationProvider = Roact.createElement(RoactNavigation.Provider, {
							value = {
								state = { routeName = "appPage" },
								isFocused = function(): boolean
									return false
								end,
								addListener = function()
									return {
										remove = function() end,
									}
								end,
								getParam = function(_, p)
									return p
								end,
								navigate = function() end,
							},
						}, {
							storeProvider = Roact.createElement(RoactRodux.StoreProvider, {
								store = fn(state),
							}, {
								apolloClient = Roact.createElement(
									ApolloClient.ApolloProvider,
									{ client = mockApolloClient({}) },
									{
										foundationProvider = Roact.createElement(FoundationProvider, {
											colorMode = colorMode,
											device = devices[props2.platform],
											preferences = props2.settings,
										}, {
											designTokenProvider = Roact.createElement(
												DesignTokenProvider,
												{ tokenMappers = {} },
												{ Child = mockLocale(props, props2) }
											),
										}),
									}
								),
							}),
						}),
					}),
				}
			)
		end
	end,
}