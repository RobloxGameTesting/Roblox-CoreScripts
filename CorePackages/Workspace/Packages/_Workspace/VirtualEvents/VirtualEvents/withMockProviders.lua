local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local ApolloClient = require(VirtualEvents.Parent.ApolloClient)
local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local React = require(VirtualEvents.Parent.React)
local Rodux = require(VirtualEvents.Parent.Rodux)
local RoactNavigation = require(VirtualEvents.Parent.RoactNavigation)
local RoactRodux = require(VirtualEvents.Parent.RoactRodux)
local RobloxAppLocales = require(VirtualEvents.Parent.RobloxAppLocales)
local Localization = require(VirtualEvents.Parent.Localization)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local DesignTokenProvider = require(VirtualEvents.Parent.Style).DesignTokenProvider
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local MockContentProvider = UIBlox.UnitTestHelpers.MockContentProvider
local Foundation = require(VirtualEvents.Parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Constants = UIBlox.App.Style.Constants
local ContentProvider = UIBlox.App.Context.ContentProvider

local combinedReducers = Rodux.combineReducers({
	VirtualEvents = VirtualEventsState.installReducer(),
})

local function withMockProviders(children, data)
	local store = if data then data.store else nil

	local store2 = store
		or Rodux.Store.new(combinedReducers, if data then data.initialStoreState else nil, { Rodux.thunkMiddleware })

	local children2 = {
		StoreProvider = React.createElement(RoactRodux.StoreProvider, { store = store2 }, {
			ContentProvider = React.createElement(ContentProvider.Provider, {
				value = MockContentProvider.new(),
			}, {
				LocalizationProvider = React.createElement(
					Localization.LocalizationProvider,
					{
						localization = RobloxAppLocales.Localization.new("en-us"),
					},
					{
						FoundationProvider = React.createElement(FoundationProvider, {
							colorMode = ColorMode.Dark,
						}, {
							StyleProvider = React.createElement(AppStyleProvider, {
								style = {
									themeName = ColorMode.Dark,
									fontName = Constants.FontName.Gotham,
								},
							}, {
								NavigationProvider = React.createElement(RoactNavigation.Provider, {
									value = {
										isFocused = function(): boolean
											return true
										end,
										goBack = function() end,
										addListener = function()
											return {
												remove = function() end,
											}
										end,
									},
								}, {
									DesignTokenProvider = React.createElement(
										DesignTokenProvider,
										{ tokenMappers = {} },
										{
											Children = React.createElement(React.Fragment, nil, children),
										}
									),
								}),
							}),
						}),
					}
				),
			}),
		}),
	}

	if data then
		if data.mockResolvers then
			local graphQLServer = GraphQLServer.GraphQLServer.new({
				mockResolvers = data.mockResolvers,
			})

			local apolloClient = ApolloClient.ApolloClient.new({
				cache = ApolloClient.InMemoryCache.new({}),
				link = ApolloClient.HttpLink.new({
					uri = "/api",
					fetch = function(_, p)
						return graphQLServer:fetchLocal(p)
					end,
				}),
			})

			children2 = {
				ApolloProvider = React.createElement(ApolloClient.ApolloProvider, {
					client = apolloClient,
				}, children2),
			}
		end

		if data.mockNavigation then
			children2 = {
				NavigationProvider = React.createElement(
					RoactNavigation.Provider,
					{ value = data.mockNavigation },
					children2
				),
			}
		end
	end

	return React.createElement(React.Fragment, nil, children2)
end

return withMockProviders