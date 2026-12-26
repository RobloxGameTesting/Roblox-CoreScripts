local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)

local parent = script.Parent
local reducers = parent.Reducers
local Reducer = require(reducers.Reducer)

local Components = script.Parent.Components
local Connection = Components.Connection
local LayoutValues = require(Connection.LayoutValues)
local Provider = LayoutValues.Provider

local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LayoutValuesContext = PlayerList.Common.LayoutValuesContext
local LeaderboardStoreContext = PlayerList.LeaderboardStoreContext

local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local mockLeaderboardStore = LeaderboardStore.dev.createMockLeaderboardStore()
local result = mockLeaderboardStore()

local ApolloClient = require(CorePackages.Packages.ApolloClient)
local ApolloProvider = ApolloClient.ApolloProvider

local GraphQLServer = require(CorePackages.Workspace.Packages.GraphQLServer)
local ApolloClientTestUtils = GraphQLServer.ApolloClientTestUtils
local mockApolloClient = ApolloClientTestUtils.mockApolloClient

local Array = require(CorePackages.Packages.LuauPolyfill).Array

local CreateLayoutValues = require(parent.CreateLayoutValues)

local function TestProviders(props)
	local store = Rodux.Store.new(Reducer)
	local mockApolloClient2 = mockApolloClient({
		mockResolvers = {
			Query = {
				userProfiles = function(_, userId, _, _)
					local mapped = Array.map(userId.userIds, function(userId)
						return {
							userId = userId,
							names = {
								alias = `alias{userId}`,
								combinedName = `combinedName{userId}`,
								contactName = `contactName{userId}`,
								displayName = `displayName{userId}`,
								username = `username{userId}`,
								platformName = `platformName{userId}`,
								inExperienceCombinedName = `inExperienceCombinedName{userId}`,
							},
						}
					end)
					return mapped
				end,
			},
			UserProfile = {
				id = function(p): string
					return tostring(p.userId)
				end,
				names = function(p)
					return p.names
				end,
			},
		},
	})

	return Roact.createElement(RoactRodux.StoreProvider, {
		store = props.store or store,
	}, {
		ApolloProvider = Roact.createElement(ApolloProvider, {
			client = props.client or mockApolloClient2,
		}, {
			LayoutValuesProvider_DEPRECATED = Roact.createElement(Provider, {
				layoutValues = props.layoutValues or CreateLayoutValues(false),
			}, {
				ThemeProvider = Roact.createElement(UIBlox.App.Style.AppStyleProvider, {
					style = props.style,
				}, {
					FoundationProvider = Roact.createElement(
						Foundation.FoundationProvider,
						{ colorMode = Foundation.Enums.ColorMode.Dark },
						{
							LayoutValuesProvider = Roact.createElement(LayoutValuesContext.Provider, {
								value = props.layoutValues or CreateLayoutValues(false),
							}, {
								LeaderboardStoreProvider = Roact.createElement(LeaderboardStoreContext.Provider, {
									value = props.leaderboardStore or result,
								}, props.children),
							}),
						}
					),
				}),
			}),
		}),
	})
end

return TestProviders