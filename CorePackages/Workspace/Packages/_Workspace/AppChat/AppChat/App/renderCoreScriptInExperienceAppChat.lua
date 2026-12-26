local CoreGui = game:GetService("CoreGui")

local AppChat = script:FindFirstAncestor("AppChat")

local parent = AppChat.Parent
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactRoblox = require(parent.ReactRoblox)
local Rodux = require(parent.Rodux)

local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider

local AppChatReducer = require(AppChat.App.AppChatReducer)
local InExperienceAppChat = require(AppChat.App.InExperienceAppChat)
local InExperienceAppChatProviders = require(AppChat.App.InExperienceAppChatProviders)
local FFlagUseSignalsForSquadExperienceInvite = require(parent.SharedFlags).FFlagUseSignalsForSquadExperienceInvite
local ChatModerationStatusHydrationMiddleware = require(AppChat.Middleware.ChatModerationStatusHydrationMiddleware)
local SignalsConversationMiddleware = require(AppChat.Middleware.SignalsConversationMiddleware)
local SignalsMessageIngestionMiddleware = require(AppChat.Middleware.SignalsMessageIngestionMiddleware)
local SignalsUnreadMessageCountMiddleware = require(AppChat.Middleware.SignalsUnreadMessageCountMiddleware)

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)

local function renderCoreScriptInExperienceAppChat(
	apolloClient,
	parentContainerContext,
	updateAppChatUnreadMessagesCount
)
	local appChat = Instance.new("Folder")
	appChat.Name = "AppChat"
	appChat.Parent = CoreGui

	if FFlagAppChatPerfTracking then
		AppChatPerfTracker.setSharedContext({
			placement = ChatPlacementContext.Enum.InExperienceDefault,
		})
	end

	local root = ReactRoblox.createRoot(appChat)
	local middlewares = { Rodux.thunkMiddleware }
	table.insert(middlewares, SignalsMessageIngestionMiddleware)
	table.insert(middlewares, SignalsConversationMiddleware)
	table.insert(middlewares, require(AppChat.Middleware.SignalsFriendsChatSettingsMiddleware))

	table.insert(middlewares, ChatModerationStatusHydrationMiddleware)
	table.insert(middlewares, SignalsUnreadMessageCountMiddleware)
	if FFlagUseSignalsForSquadExperienceInvite then
		table.insert(middlewares, require(parent.SquadsCore.Middleware).SignalsSquadMiddleware)
	end

	local SignalsMiddleware = require(parent.SignalsMiddleware)
	local actionHandlers = SignalsMiddleware.ActionHandlers.create()
	require(AppChat.Handlers.registerAppChatSignalsActionHandlers)(actionHandlers)
	table.insert(middlewares, SignalsMiddleware.createSignalsMiddleware(actionHandlers))
	local store = Rodux.Store.new(AppChatReducer, nil, middlewares)

	local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)

	local function AppChatMainWithFocusRoot()
		return React.createElement(
			ReactFocusNavigation.FocusNavigationContext.Provider,
			{ value = focusNavigationService },
			{
				FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
					InExperienceAppChatProviders = React.createElement(InExperienceAppChatProviders, {
						store = store,
						updateAppChatUnreadMessagesCount = updateAppChatUnreadMessagesCount,
						parentContainerContext = parentContainerContext,
						apolloClient = apolloClient,
					}, {
						appChat = React.createElement(InExperienceAppChat),
					}),
				}),
			}
		)
	end

	local appChatMainWithFocusRoot = AppChatMainWithFocusRoot()
	root:render(appChatMainWithFocusRoot)

	return root
end

return renderCoreScriptInExperienceAppChat