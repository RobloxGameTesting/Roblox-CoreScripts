local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local ApolloClient = require(VirtualEvents.Parent.ApolloClient)
local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useDeviceType = require(VirtualEvents.Parent.RobloxAppHooks).useDeviceType
local RobloxAppEnums = require(VirtualEvents.Parent.RobloxAppEnums)
local useRoactService = require(VirtualEvents.Parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(VirtualEvents.Parent.RoactServiceTags).RoactNetworking
local Responsive = require(VirtualEvents.Parent.Responsive)
local ReactFocusNavigation = require(VirtualEvents.Parent.ReactFocusNavigation)
local useCloseWithBackButton = require(VirtualEvents.Parent.AppBlox).useCloseWithBackButton

local getEventTimerStatus = require(VirtualEvents.Common.getEventTimerStatus)
local getGalleryItems = require(VirtualEvents.Common.getGalleryItems)
local fetchEventThumbnailList = require(VirtualEvents.Common.fetchEventThumbnailList)
local fetchEventThumbnail = require(VirtualEvents.Common.fetchEventThumbnail)
local useActionBarProps = require(VirtualEvents.Hooks.useActionBarProps)
local EventTimer = require(VirtualEvents.Components.EventTimer)
local EventDescription = require(VirtualEvents.Components.EventDescription)
local EventHostedBy = require(VirtualEvents.Components.EventHostedBy)
local Attendance = require(VirtualEvents.Components.Attendance)
local requests = require(VirtualEvents.requests)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local FFlagLuaAppLimitEventThumbnailToOne = require(VirtualEvents.Flags.FFlagLuaAppLimitEventThumbnailToOne)

local useMutation = ApolloClient.useMutation

local AppBlox = require(VirtualEvents.Parent.AppBlox)
local DetailsPageTemplate = AppBlox.DetailsPageTemplate
local ContentPosition = AppBlox.ContentPosition
local MediaGalleryPreview = AppBlox.MediaGalleryPreview
local calcMediaGallerySizesFromWidth = AppBlox.calcMediaGallerySizesFromWidth
local ListTable = UIBlox.App.Table.ListTable
local function fn() end

local v = {
	onClose = fn,
	onJoinEvent = fn,
	onShare = fn,
}

local function EventDetailsPage(props)
	local joined = Cryo.Dictionary.join(v, props)

	local media = props.virtualEvent.media
	local experienceDetails = props.virtualEvent.experienceDetails

	local state, setState = React.useState(0)

	local deviceType = useDeviceType()

	local items, setItems = React.useState({})
	local imageId = if items[1] then items[1].imageId else nil

	local roactService = useRoactService(RoactNetworking)

	React.useEffect(function()
		if FFlagLuaAppLimitEventThumbnailToOne then
			fetchEventThumbnail(roactService, props.virtualEvent.id):andThen(function(imageId)
				local list = {}
				if imageId then
					table.insert(list, {
						imageId = imageId,
						isYouTubeVideo = false,
					})
				end

				if #list > 0 then
					setItems(list)
					return
				end

				setItems(getGalleryItems(media))
			end, function()
				setItems(getGalleryItems(media))
			end)
		else
			fetchEventThumbnailList(roactService, props.virtualEvent.id):andThen(function(items)
				local list = {}
				if items then
					for _, item in items do
						if item.mediaId then
							table.insert(list, {
								imageId = "rbxassetid://" .. item.mediaId,
								isYouTubeVideo = false,
							})
						end
					end
				end

				if #list > 0 then
					setItems(list)
					return
				end

				setItems(getGalleryItems(media))
			end, function()
				setItems(getGalleryItems(media))
			end)
		end
	end, { props.virtualEvent.id, media })

	local mutation = useMutation(requests.UPDATE_RSVP_STATUS, {
		variables = { virtualEventId = props.virtualEvent.id },
		update = function(_, object, p)
			local virtualEvent = p.data.virtualEventRsvp.virtualEvent

			object:modify({
				id = object:identify(virtualEvent),
				fields = {
					rsvpCounters = function(_, p)
						local sign = if virtualEvent.userRsvpStatus == "going" then 1 else -1
						return Cryo.Dictionary.join(p, {
							going = p.going + sign,
						})
					end,
				},
			})
		end,
	})

	local eventTimerStatus = React.useMemo(function()
		return getEventTimerStatus(joined.virtualEvent, joined.currentTime)
	end, { joined.virtualEvent, joined.currentTime })

	local callback = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		local mediaGallerySizesFromWidth = calcMediaGallerySizesFromWidth(x, 5)
		local offset = mediaGallerySizesFromWidth.contentSize.Y.Offset
		if offset ~= state then
			setState(offset)
		end
	end, { state })

	local onRsvpChanged = React.useCallback(function()
		local rsvpStatus = joined.virtualEvent.userRsvpStatus ~= "going" and "going" or "notGoing"

		mutation[1]({
			variables = { rsvpStatus = rsvpStatus },
		}):andThen(function(p)
			if joined.onRsvpChanged then
				joined.onRsvpChanged(
					p.data.virtualEventRsvp.virtualEvent.userRsvpStatus,
					p.data.virtualEventRsvp.shouldSeeNotificationsUpsellModal
				)
			end
		end)
	end, { joined.virtualEvent })

	local ref = React.useRef(nil)
	ref.current = Responsive.usePreferredInput()

	local isDirectional = ref.current == Responsive.Input.Directional

	local mostRecentOrDefaultFocusBehavior, v2 = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior()
	local containerRef = useCloseWithBackButton(v2, props.onClose)

	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

	local state2, setState2 = React.useState(nil)

	local callback2 = React.useCallback(function(p)
		setState2(p)

		if typeof(mostRecentOrDefaultFocusBehavior) == "function" then
			mostRecentOrDefaultFocusBehavior(p)
		end
	end, { mostRecentOrDefaultFocusBehavior })

	React.useEffect(function()
		if state2 and ref.current == Responsive.Input.Directional then
			focusGuiObject(state2)
		end
	end, { state2, focusGuiObject })

	local actionBarProps = useActionBarProps(joined.virtualEvent, eventTimerStatus, {
		onClose = joined.onClose,
		onJoinEvent = joined.onJoinEvent,
		onShare = joined.onShare,
		onRsvpChanged = onRsvpChanged,
	}, callback2)

	local button = React.useMemo(function()
		return actionBarProps.button or #actionBarProps.icons > 0
	end, { actionBarProps })

	local v3 = {
		Attendance = if eventTimerStatus ~= "Elapsed"
			then {
				portraitLayoutOrder = 1,
				landscapePosition = ContentPosition.Left,
				landscapeLayoutOrder = 1,
				renderComponent = function()
					return React.createElement(Attendance, {
						virtualEvent = joined.virtualEvent,
						eventStatus = eventTimerStatus,
					})
				end,
			}
			else nil,

		MediaGallery = {
			portraitLayoutOrder = 2,
			landscapePosition = ContentPosition.Right,
			landscapeLayoutOrder = 1,
			renderComponent = function()
				return React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, state),
					BackgroundTransparency = 1,
					[React.Change.AbsoluteSize] = callback,
				}, {
					Gallery = React.createElement(MediaGalleryPreview, {
						items = items,
						numberOfThumbnails = 5,
					}),
				})
			end,
		},
		Description = {
			portraitLayoutOrder = 3,
			landscapePosition = ContentPosition.Left,
			landscapeLayoutOrder = 2,
			renderComponent = function()
				return React.createElement(EventDescription, {
					description = joined.virtualEvent.description,
					experienceName = if experienceDetails then experienceDetails.name else nil,
					experienceThumbnail = ("rbxthumb://type=GameIcon&id=%s&w=150&h=150"):format(joined.virtualEvent.universeId),
					onExperienceTileActivated = joined.onExperienceTileActivated,
				})
			end,
		},
		EventInfo = if joined.virtualEvent.host
			then {
				portraitLayoutOrder = 4,
				landscapePosition = ContentPosition.Right,
				landscapeLayoutOrder = 2,
				renderComponent = function()
					return React.createElement(ListTable, {
						cells = {
							React.createElement(EventHostedBy, {
								host = joined.virtualEvent.host,
								onActivated = joined.onHostActivated,
							}),
						},
					})
				end,
			}
			else nil,
	}

	return React.createElement(DetailsPageTemplate, {
		deviceType = deviceType,
		titleText = props.virtualEvent.eventStatus == "moderated" and "[CONTENT MODERATED]" or joined.virtualEvent.title,
		thumbnailImageUrl = imageId,
		thumbnailAspectRatio = Vector2.new(16, 9),
		renderInfoContent = function()
			return React.createElement(EventTimer, {
				virtualEvent = joined.virtualEvent,
				status = eventTimerStatus,
				currentTime = joined.currentTime,
			})
		end,
		actionBarProps = if button then actionBarProps else nil,
		componentList = if props.virtualEvent.eventStatus ~= "cancelled" and props.virtualEvent.eventStatus ~= "moderated"
			then v3
			else {},
		onClose = joined.onClose,
		disableStickyActionBar = isDirectional,
		containerRef = containerRef,
	})
end

return EventDetailsPage