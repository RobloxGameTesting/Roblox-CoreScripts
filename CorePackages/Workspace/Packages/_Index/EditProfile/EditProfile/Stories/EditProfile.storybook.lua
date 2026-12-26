local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local UIBlox = require(parent.UIBlox)
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

UIBlox.init(RobloxAppUIBloxConfig)

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local Style = require(parent.Style)
local ApolloClient = require(parent.ApolloClient)
local Foundation = require(parent.Foundation)
local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale

local FoundationProvider = Foundation.FoundationProvider
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local mockApolloClient = require(parent.GraphQLServer).ApolloClientTestUtils.mockApolloClient
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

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
	name = "EditProfile",
	storyRoot = EditProfile,
	roact = React,
	reactRoblox = ReactRoblox,
	roactRodux = RoactRodux,
	mapDefinition = function(props)
		local joined = Cryo.Dictionary.join(v, props.controls or {})
		return Cryo.Dictionary.join(props, { controls = joined })
	end,
	mapStory = function(props)
		return function(props2)
			local colorMode = colorModes[props2.theme]
			local state = props2.definition.state or {}
			return React.createElement(
				StyleProviderWithDefaultTheme,
				{ withDarkTheme = true, withUiModeSupport = false },
				{
					storeProvider = React.createElement(RoactRodux.StoreProvider, {
						store = fn(state),
					}, {
						policyProvider = React.createElement(UniversalAppPolicy.RoactAppPolicy.Provider, {
							policy = { UniversalAppPolicy.AppFeaturePolicies },
						}, {
							apolloClient = React.createElement(
								ApolloClient.ApolloProvider,
								{ client = mockApolloClient({}) },
								{
									foundationProvider = React.createElement(FoundationProvider, {
										colorMode = colorMode,
										device = devices[props2.platform],
										preferences = props2.settings,
									}, {
										designTokenProvider = React.createElement(
											DesignTokenProvider,
											{ tokenMappers = {} },
											{ Child = mockLocale(props, props2) }
										),
									}),
								}
							),
						}),
					}),
				}
			)
		end
	end,
}