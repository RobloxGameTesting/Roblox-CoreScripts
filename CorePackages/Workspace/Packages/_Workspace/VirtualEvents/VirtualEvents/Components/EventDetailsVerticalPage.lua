local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local ApolloClient = require(VirtualEvents.Parent.ApolloClient)
local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local FocusNavigationUtils = require(VirtualEvents.Parent.FocusNavigationUtils)
local useRoactService = require(VirtualEvents.Parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(VirtualEvents.Parent.RoactServiceTags).RoactNetworking
local formFactor = require(VirtualEvents.Parent.FormFactor).Enums.FormFactor
local useSelector = require(VirtualEvents.Parent.RoactUtils).Hooks.RoactRodux.useSelector

local getEventTimerStatus = require(VirtualEvents.Common.getEventTimerStatus)
local findFirstImageInMedia = require(VirtualEvents.Common.findFirstImageInMedia)
local fetchEventThumbnail = require(VirtualEvents.Common.fetchEventThumbnail)
local EventDetailsContainer = require(VirtualEvents.Components.EventDetailsContainer)
local useCTAProps = require(VirtualEvents.Hooks.useCTAProps)
local useAnimation = require(VirtualEvents.Hooks.useAnimation)

local requests = require(VirtualEvents.requests)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local constants = require(VirtualEvents.constants)

local useMutation = ApolloClient.useMutation

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local UtilityActionIcon = UIBlox.App.Button.UtilityActionIcon
local LoadableImage = UIBlox.App.Loading.LoadableImage
local withStyle = UIBlox.Core.Style.withStyle

local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local iconsnavigationclose_small = Images["icons/navigation/close_small"]

local function fn() end

local v = {
	onClose = fn,
	onJoinEvent = fn,
	onShare = fn,
}

local function EventDetailsVerticalPage(data)
	local joined = Cryo.Dictionary.join(v, data)

	local roactService = useRoactService(RoactNetworking)

	local wide = useSelector(function(p)
		return p.FormFactor
	end)
	local isWideMode = wide == formFactor.WIDE

	local media = data.virtualEvent.media

	local state, setState = React.useState(0)
	local bottomHeight, setBottomHeight = React.useState(0)
	local image, setImage = React.useState(nil)
	local firstImageInMedia = if media then findFirstImageInMedia(media) else nil

	React.useEffect(function()
		local flag = true
		fetchEventThumbnail(roactService, data.virtualEvent.id, firstImageInMedia):andThen(function(p)
			if flag then
				setImage(p)
			end
		end)
		return function()
			flag = false
		end
	end, { data.virtualEvent.id, firstImageInMedia })

	local callback = React.useCallback(function(guiObject)
		local min = math.min(constants.HORIZONTAL_ASPECT_RATIO * guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y)
		if min ~= state then
			setState(min)
		end
		local y = guiObject.AbsoluteSize.Y - min + 40
		if y ~= bottomHeight then
			setBottomHeight(y)
		end
	end, { state, bottomHeight })

	local mutation = useMutation(requests.UPDATE_RSVP_STATUS, {
		variables = { virtualEventId = data.virtualEvent.id },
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

	local ctaProps = useCTAProps(joined.virtualEvent, eventTimerStatus, data.notifyMeUseEmphasisVariant, {
		onClose = joined.onClose,
		onJoinEvent = joined.onJoinEvent,
		onRsvpChanged = onRsvpChanged,
		onShare = joined.onShare,
	})

	local startOffset, setStartOffset = React.useState(constants.CONTAINER_WIDTH)
	useAnimation({
		startOffset = startOffset,
		endOffset = 0,
		duration = 0.1,
		easingStyle = "linear",
		setAnimationOffset = setStartOffset,
	})

	return withStyle(function(p)
		local eventDetailsVerticalPage = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			CloseButtonContainer = React.createElement("Frame", {
				ZIndex = 3,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(48, 48),
				Position = if isWideMode then UDim2.new(1, -64, 0, 16) else UDim2.fromOffset(16, 16),
			}, {
				CloseButton = React.createElement(UtilityActionIcon, {
					ZIndex = 1,
					onActivated = data.onClose,
					onMedia = true,
				}),
				CloseIcon = React.createElement(ImageSetLabel, {
					ZIndex = 2,
					Size = UDim2.fromOffset(24, 24),
					Image = iconsnavigationclose_small,
					ImageColor3 = p.Theme.IconEmphasis.Color,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(12, 12),
				}),
			}),

			MediaContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				[React.Change.AbsoluteSize] = callback,
				ZIndex = 1,
			}, {
				Thumbnail = React.createElement(LoadableImage, {
					Position = UDim2.fromScale(0, 0),
					Size = UDim2.new(1, 0, 0, state),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Crop,
					Image = image,
					useShimmerAnimationWhileLoading = true,
					showFailedStateWhenLoadingFailed = true,
				}),
			}),

			EventContainer = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, {
				EventDetailsContainer = React.createElement(EventDetailsContainer, {
					virtualEvent = data.virtualEvent,
					eventStatus = eventTimerStatus,
					isWideMode = isWideMode,
					ctaProps = ctaProps,
					bottomHeight = bottomHeight,
					onExperienceTileActivated = data.onExperienceTileActivated,
				}),
			}),
		})

		return React.createElement("ImageButton", {
			ZIndex = 4,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			Active = true,
			AutoButtonColor = false,
			[React.Event.Activated] = data.onClose,
		}, {
			EventDetailsWindow = React.createElement(FocusNavigableSurfaceWrapper, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
				isIsolated = true,
				frameProps = {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, startOffset, 0, 0),
					Size = if isWideMode then UDim2.new(0, constants.CONTAINER_WIDTH, 1, 0) else UDim2.fromScale(1, 1),
					BackgroundTransparency = p.Theme.BackgroundDefault.Transparency,
					BackgroundColor3 = p.Theme.BackgroundDefault.Color,
					BorderSizePixel = 0,
				},
			}, {
				EventDetailsWrapper = React.createElement("ScrollingFrame", {
					ScrollingDirection = Enum.ScrollingDirection.Y,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromScale(0, 0),
					ScrollBarThickness = 0,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					Selectable = false,
				}, { EventDetailsVerticalPage = eventDetailsVerticalPage }),
			}),
		})
	end)
end

return EventDetailsVerticalPage