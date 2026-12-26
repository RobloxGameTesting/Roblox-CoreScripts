local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local Foundation = require(VirtualEvents.Parent.Foundation)
local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local useScreenSize = require(VirtualEvents.Parent.RobloxAppHooks).useScreenSize

local EventDetailsBody = require(VirtualEvents.Components.EventDetailsBody)
local EventActionBar = require(VirtualEvents.Components.EventActionBar)

local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local constants = require(VirtualEvents.constants)

local useTokens = Foundation.Hooks.useTokens

local function EventDetailsContainer(props)
	local tokens = useTokens()
	local screenSize = useScreenSize()
	local experienceDetails = props.virtualEvent.experienceDetails
	local isExpanded, setIsExpanded = React.useState(false)
	local state, setState = React.useState(0.99)

	local ref = React.useRef(0)

	local callback = React.useCallback(function()
		if not ref.current or not props.bottomHeight then
			return
		end
		if props.bottomHeight > 0 and props.bottomHeight < ref.current then
			setState(1 - props.bottomHeight / ref.current)
		end
	end, { props.bottomHeight })

	local callback2 = React.useCallback(function(guiObject)
		if ref.current and ref.current ~= guiObject.AbsoluteSize.Y then
			ref.current = guiObject.AbsoluteSize.Y
			callback()
		end
	end, { callback })

	React.useEffect(function()
		callback()
	end, { props.bottomHeight, callback })

	return React.createElement("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		[React.Event.TouchTap] = function()
			setIsExpanded(false)
		end,
		[React.Event.Activated] = function()
			setIsExpanded(false)
		end,
	}, {
		Scrim = React.createElement("Frame", {
			ZIndex = 1,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = if isExpanded then tokens.Color.Extended.Black.Black_50.Transparency else 1,
			BackgroundColor3 = tokens.Color.Extended.Black.Black_50.Color3,
			BorderSizePixel = 0,
		}),

		EventsWithGradientContainer = React.createElement("Frame", {
			ZIndex = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = tokens.Color.Extended.White.White_100.Transparency,
			BackgroundColor3 = tokens.Color.Extended.White.White_100.Color3,
			BorderSizePixel = 0,
			[React.Change.AbsoluteSize] = callback2,
		}, {
			Gradient = React.createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, tokens.Color.Surface.Surface_100.Color3),
					ColorSequenceKeypoint.new(1, tokens.Color.Surface.Surface_100.Color3),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(state, 0),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}),

			ContentContainer = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				[React.Change.AbsoluteSize] = callback2,
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 80),
					PaddingLeft = UDim.new(0, 20),
					PaddingRight = UDim.new(0, 20),
					PaddingBottom = UDim.new(0, 20),
				}),

				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 16),
				}),

				EventDetailsBody = React.createElement(EventDetailsBody, {
					virtualEvent = props.virtualEvent,
					eventStatus = props.eventStatus,
					containerSize = Vector2.new(
						(props.isWideMode and constants.CONTAINER_WIDTH or screenSize.X) - 40,
						screenSize.Y
					),
					isExpanded = isExpanded,
					setIsExpanded = setIsExpanded,
				}),

				Divider = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = tokens.Color.Common.Shimmer.Color3,
					BackgroundTransparency = tokens.Color.Common.Shimmer.Transparency,
					BorderSizePixel = 0,
				}),

				EventActionBar = React.createElement(EventActionBar, {
					universeId = props.virtualEvent.universeId,
					experienceName = if experienceDetails then experienceDetails.name else "",
					onExperienceTileActivated = props.onExperienceTileActivated,
					ctaProps = props.ctaProps,
				}),
			}),
		}),
	})
end

return EventDetailsContainer