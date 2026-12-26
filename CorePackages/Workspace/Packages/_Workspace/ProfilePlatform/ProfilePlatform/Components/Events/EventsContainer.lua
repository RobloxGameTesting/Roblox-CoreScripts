local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local VirtualEvents = require(parent.VirtualEvents)
local EventsListCarousel = VirtualEvents.EventsListCarousel
local Enums = require(ProfilePlatform.Common.Enums)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)

local LaunchGame = require(ProfilePlatform.Parent.GameLaunch).LaunchGame
local useNavigation = require(ProfilePlatform.Parent.Navigation).useNavigation

local GraphQLServer = require(ProfilePlatform.Parent.GraphQLServer)

local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local AppGame = RoactServiceTags.AppGame

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin

local createGroupEventsStore = require(ProfilePlatform.Stores.createGroupEventsStore)

local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppSduiEventDetailsEnabled = SharedFlags.FFlagLuaAppSduiEventDetailsEnabled
local navigateToEventDetails = require(parent.VirtualEvents).navigateToEventDetails

local ApolloClient = require(parent.ApolloClient)
local useApolloClient = ApolloClient.useApolloClient
local RoactNavigation = require(parent.RoactNavigation)

local EventsSkeleton = require(ProfilePlatform.Components.Events.EventsSkeleton)

local FFlagEnableCommunityProfileLoadingSkeletons = require(ProfilePlatform.Flags.FFlagEnableCommunityProfileLoadingSkeletons)

local function EventsContainer(props)
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.Events)
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = tonumber(profileWrapperContext.profileId)

	local roactService = useRoactService(AppGame)
	local navigation = useNavigation()
	local apolloClient = useApolloClient()
	local profileAnalyticsContext = useProfileAnalyticsContext()

	local groupEventsStore = React.useMemo(function()
		return createGroupEventsStore(profileId)
	end, { profileId })

	local signalState = useSignalState(groupEventsStore.getEvents)

	local virtualEvents = React.useMemo(function()
		local result = {}

		if signalState == nil then
			return result
		end

		local statesById = {}
		for _, state in ipairs(signalState) do
			statesById[state.id] = state
		end

		for _, v in ipairs(if profileJsonComponent then profileJsonComponent.events else {}) do
			local state = statesById[v.id]
			if state ~= nil then
				table.insert(result, state)
			end
		end

		return result
	end, {
		signalState,
		profileJsonComponent,
	})

	local universeId = #virtualEvents > 0 and tonumber(virtualEvents[1].universeId) or 0

	local onRsvpChanged = React.useCallback(
		function(p, status)
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.EventRSVP, {
				virtualEventId = p.id,
				status = status,
			})
			VirtualEvents.fireVirtualEventRSVP({
				virtualEventId = p.id,
				universeId = tostring(p.universeId),
				channel = "communityPeekView",
				status = status,
			})
			groupEventsStore.updateRsvpStatus(p, status)

			apolloClient.cache:modify({
				id = "VirtualEvent:" .. p.id,
				fields = {
					userRsvpStatus = function(_, _, _)
						return status
					end,
					rsvpCounters = function(_, p, _)
						local sign = if status == "going" then 1 else -1
						return Cryo.Dictionary.join(p, {
							going = p.going + sign,
						})
					end,
				},
			})
		end,
		{ groupEventsStore }
	)

	local onTileActivated = React.useCallback(function(p)
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.EventOpened, { virtualEventId = p.id })
		if FFlagLuaAppSduiEventDetailsEnabled then
			navigateToEventDetails(navigation, p.id, tostring(p.universeId))
		else
			navigation.navigate(AppPage.EventDetails, {
				extraProps = {
					currentTime = DateTime.now(),
					virtualEventId = p.id,
				},
			})
		end
	end, { navigation })

	local onJoinEvent = React.useCallback(function(data)
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.EventJoined, {
			virtualEventId = data.id,
		})
		VirtualEvents.fireVirtualEventJoined({
			virtualEventId = data.id,
			universeId = tostring(data.universeId),
			channel = "communityPeekView",
		})
		LaunchGame(data.placeId, nil, { eventId = data.id }, roactService)
	end, {})

	local onEventImpression = React.useCallback(function(p)
		VirtualEvents.fireVirtualEventImpression({
			virtualEventId = p.id,
			universeId = p.universeId,
			channel = "communityPeekView",
		})
	end, {})

	local signalState2
	if FFlagEnableCommunityProfileLoadingSkeletons then
		signalState2 = useSignalState(groupEventsStore.isLoading)
	else
		signalState2 = false
	end

	return React.createElement(HorizontalPageMargin, {
		size = UDim2.new(1, 0, 0, 0),
		backgroundTransparency = 1,
		layoutOrder = props.layoutOrder,
		useAutomaticSizing = true,
	}, {
		NavEvents = React.createElement(RoactNavigation.NavigationEvents, {
			onDidFocus = function()
				groupEventsStore.refetch()
			end,
		}),
		EventsCarousel = if FFlagEnableCommunityProfileLoadingSkeletons and signalState2
			then React.createElement(EventsSkeleton, { numSkeletons = #profileJsonComponent.events })
			else React.createElement(EventsListCarousel, {
				virtualEvents = virtualEvents,
				onTileActivated = onTileActivated,
				onRsvpChanged = onRsvpChanged,
				onJoinEvent = onJoinEvent,
				onEventImpression = onEventImpression,
				peekViewFormat = true,
				referralSource = "communityPeekView",
				universeId = universeId,
			}),
	})
end

return EventsContainer