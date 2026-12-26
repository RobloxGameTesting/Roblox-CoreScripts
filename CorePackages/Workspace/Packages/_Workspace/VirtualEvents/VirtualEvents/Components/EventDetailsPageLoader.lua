local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local ApolloClient = require(VirtualEvents.Parent.ApolloClient)
local AppUserLayers = require(VirtualEvents.Parent.ExperimentLayers).AppUserLayers
local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)
local RoactAppExperiment = require(VirtualEvents.Parent.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local Foundation = require(VirtualEvents.Parent.Foundation)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local EventDetailsPage = require(VirtualEvents.Components.EventDetailsPage)
local EventDetailsVerticalPage = require(VirtualEvents.Components.EventDetailsVerticalPage)
local EventNotFoundModal = require(VirtualEvents.Components.EventNotFoundModal)
local requests = require(VirtualEvents.requests)
local getRetrievalStatusFromApolloQuery = require(VirtualEvents.Common.getRetrievalStatusFromApolloQuery)

local useQuery = ApolloClient.useQuery
local LoadingStateContainer = UIBlox.App.Container.LoadingStateContainer
local RetrievalStatus = UIBlox.App.Loading.Enum.RetrievalStatus
local EmptyState = UIBlox.App.Indicator.EmptyState
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local FFlagLuaAppCreatorSuccessVirtualEventsLayerUseRoactExperiment = require(VirtualEvents.Flags.FFlagLuaAppCreatorSuccessVirtualEventsLayerUseRoactExperiment)
local FFlagLuaAppFixEventNotFoundErrorStateExit = require(VirtualEvents.Flags.FFlagLuaAppFixEventNotFoundErrorStateExit)

local function EventDetailsPageLoader(props)
	local query = useQuery(requests.GET_VIRTUAL_EVENT, {
		variables = { virtualEventId = props.virtualEventId },
	})

	local status = getRetrievalStatusFromApolloQuery(query)

	local localization = useLocalization({ notFound = "Feature.VirtualEvents.EventNotFound" })

	if props.mockNetworkStatus then
		status = props.mockNetworkStatus
	end

	local userExperiment, v
	if FFlagLuaAppCreatorSuccessVirtualEventsLayerUseRoactExperiment then
		userExperiment, v = useUserExperiment(
			{ AppUserLayers.CreatorSuccessVirtualEvents },
			function(dict)
				local v = dict[AppUserLayers.CreatorSuccessVirtualEvents] or {}
				return v.EnableEventDetailsNewModal, v.NotifyMeUseEmphasisVariant
			end,
			true
		)
	end

	return React.createElement(LoadingStateContainer, {
		dataStatus = RetrievalStatus.fromRawValue(status),
		renderOnLoaded = function()
			local joined = Cryo.Dictionary.join(props, {
				virtualEvent = query.data.virtualEvent,
				virtualEventId = Cryo.None,
				notifyMeUseEmphasisVariant =
					if FFlagLuaAppCreatorSuccessVirtualEventsLayerUseRoactExperiment then v else false,
			})

			local userExperiment2
			if FFlagLuaAppCreatorSuccessVirtualEventsLayerUseRoactExperiment then
				userExperiment2 = userExperiment
			else
				userExperiment2 = false
			end

			if userExperiment2 then
				return React.createElement(React.Fragment, nil, {
					FoundationProvider = React.createElement(
						Foundation.FoundationProvider,
						{ colorMode = Foundation.Enums.ColorMode.Dark },
						{
							AppStyleProvider = React.createElement(
								AppStyleProvider,
								{
									style = { themeName = "dark" },
								},
								{
									EventDetailsPage = React.createElement(EventDetailsVerticalPage, joined),
								}
							),
						}
					),
				})
			end

			return React.createElement(React.Fragment, nil, {
				EventDetailsPage = React.createElement(EventDetailsPage, joined),
			})
		end,
		renderOnFailed = function()
			if FFlagLuaAppFixEventNotFoundErrorStateExit then
				return (React.createElement(EventNotFoundModal, { onClose = props.onClose }))
			end
			return (React.createElement(React.Fragment, nil, {
				EventNotFound = React.createElement(EmptyState, { text = localization.notFound }),
			}))
		end,
	})
end

return EventDetailsPageLoader