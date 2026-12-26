local CoreGui = game:GetService("CoreGui")
local parent = script.Parent
local components = parent.Components
local parent2 = parent.Parent

local React = require(parent2.React)
local RoactRodux = require(parent2.RoactRodux)
local ReactRoblox = require(parent2.ReactRoblox)
local Style = require(parent2.Style)
local UniversalAppPolicy = require(parent2.UniversalAppPolicy)
local ApolloProvider = require(parent2.ApolloClient).ApolloProvider
local GameInviteConstants = require(parent.GameInviteConstants)
local GameInviteModal = require(components.GameInviteModal)
local gameInviteModalType = require(parent.gameInviteModalType)

local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies
local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local Localization = require(parent2.InExperienceLocales).Localization
local LocalizationProvider = require(parent2.Localization).LocalizationProvider
local LocalizationService = game:GetService("LocalizationService")
local Foundation = require(parent2.Foundation)
local FoundationProvider = Foundation.FoundationProvider

game:DefineFastFlag("FixGameInviteModalLoadTimeIncrease", false)

local result
if not game:GetFastFlag("FixGameInviteModalLoadTimeIncrease") then
	local initializeApolloClient = require(parent2.RobloxApolloClient).initializeApolloClient
	result = initializeApolloClient({})
end

local function renderCoreScriptGameInviteModalContainer(p)
	local GameInviteStore = require(parent.State.GameInviteStore)
	local gameInvite = Instance.new("Folder")
	gameInvite.Name = "GameInvite"
	gameInvite.Parent = CoreGui

	local element = React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			React.createElement(RoactRodux.StoreProvider, { store = GameInviteStore }, {
				PolicyProvider = React.createElement(RoactAppPolicy.Provider, {
					policy = { AppFeaturePolicies },
				}, {
					StyleProvider = React.createElement(StyleProviderWithDefaultTheme, {}, {
						ApolloClientProvider = React.createElement(
							ApolloProvider,
							{
								client = if game:GetFastFlag("FixGameInviteModalLoadTimeIncrease") then p else result,
							},
							{
								GameInviteModalWrapper = React.createElement(GameInviteModal, {
									displayOrder = -1,
									renderLocation = GameInviteConstants.RenderLocation.CoreScripts,
								}),
							}
						),
					}),
				}),
			}),
		}
	)

	local root = ReactRoblox.createRoot(gameInvite)
	root:render(React.createElement(FoundationProvider, nil, { element }))
	return root
end

return renderCoreScriptGameInviteModalContainer