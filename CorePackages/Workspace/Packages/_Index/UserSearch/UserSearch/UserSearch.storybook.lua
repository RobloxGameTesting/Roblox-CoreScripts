local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local Roact = require(parent.Roact)
local Dash = require(parent.Dash)
local UIBlox = require(parent.UIBlox)
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)

local mockLocale = require(parent.Dev.SocialTestHelpers).StoryHelpers.mockLocale
local ApolloClient = require(parent.ApolloClient)
local mockApolloClient = require(parent.GraphQLServer).ApolloClientTestUtils.mockApolloClient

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
		return state
	end, {}, { Rodux.thunkMiddleware })
end

return {
	name = "UserSearch",
	storyRoot = UserSearch,
	roact = Roact,
	mapDefinition = function(props)
		local joined = Dash.join(v2, props.controls or {})
		return Dash.join(props, {
			controls = joined,
			state = props.state or {},
		})
	end,
	mapStory = function(props)
		return function(p)
			local state = p.definition.state or {}
			return Roact.createElement(AppStyleProvider, {
				style = p and v[p.theme] or v.Default,
			}, {
				storeProvider = Roact.createElement(RoactRodux.StoreProvider, { store = fn(state) }, {
					apolloClient = Roact.createElement(ApolloClient.ApolloProvider, {
						client = mockApolloClient({}),
					}, {
						Child = mockLocale(props, p),
					}),
				}),
			})
		end
	end,
}