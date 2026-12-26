local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local Foundation = require(VirtualEvents.Parent.Foundation)
local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local Text = require(VirtualEvents.Parent.AppCommonLib).Text
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization

local formatDate = require(VirtualEvents.Common.formatDate)
local getVirtualEventDates = require(VirtualEvents.Common.getVirtualEventDates)
local getEventCategory = require(VirtualEvents.Common.getEventCategory)
local AttendanceChip = require(VirtualEvents.Components.AttendanceChip)
local DescriptionExpander = require(VirtualEvents.Components.DescriptionExpander)

local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local useTokens = Foundation.Hooks.useTokens
local text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize

local function EventDetailsBody(props)
	local tokens = useTokens()

	local description = React.useMemo(function()
		if props.virtualEvent.description == nil then
			return nil
		end
		return Text.Trim(props.virtualEvent.description)
	end, { props.virtualEvent.description })

	local eventCategory = React.useMemo(function()
		return getEventCategory(props.virtualEvent)
	end, { props.virtualEvent })

	local virtualEventDates = React.useMemo(function()
		return getVirtualEventDates(props.virtualEvent)
	end, { props.virtualEvent })

	local localization = useLocalization({
		interested = "Feature.VirtualEvents.AttendanceBeforeEvent",
		newContent = "Feature.VirtualEvents.Label.NewContent",
		itemDrop = "Feature.VirtualEvents.Label.ItemDrop",
		newSeason = "Feature.VirtualEvents.Label.NewSeason",
		newLocation = "Feature.VirtualEvents.Label.NewLocation",
		newMap = "Feature.VirtualEvents.Label.NewMap",
		moreLevels = "Feature.VirtualEvents.Label.MoreLevels",
		newFeature = "Feature.VirtualEvents.Label.NewFeature",
		earlyAccess = "Feature.VirtualEvents.Label.EarlyAccess",
		expansion = "Feature.VirtualEvents.Label.Expansion",
		challenge = "Feature.VirtualEvents.Label.Challenge",
		quest = "Feature.VirtualEvents.Label.Quest",
		festival = "Feature.VirtualEvents.Label.Festival",
	})

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		BodyContainer = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),

			EventAttendace = React.createElement(AttendanceChip, {
				LayoutOrder = 1,
				virtualEvent = props.virtualEvent,
				eventStatus = props.eventStatus,
			}),

			EventTitle = React.createElement(text, {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				Text = props.virtualEvent.title,
				TextTruncate = Enum.TextTruncate.None,
				AutomaticSize = Enum.AutomaticSize.Y,
				RichText = true,
				textStyle = tokens.Color.Content.Emphasis,
				fontStyle = tokens.Typography.TitleLarge,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = false,
			}),

			Description = if description and description ~= ""
				then React.createElement(DescriptionExpander, {
					layoutOrder = 3,
					description = description,
					width = props.containerSize.X - 32 - 16,
					maxHeight = props.containerSize.Y * 0.3,
					isExpanded = props.isExpanded,
					setIsExpanded = props.setIsExpanded,
				})
				else nil,

			EventCategory = if eventCategory and localization[eventCategory]
				then React.createElement("Frame", {
					LayoutOrder = 4,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
				}, {
					Layout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),

					Icon = React.createElement(Icon, {
						LayoutOrder = 1,
						name = "icons/common/poi_small",
						size = IconSize.Small,
						style = tokens.Color.Content.Emphasis,
					}),

					Label = React.createElement(text, {
						LayoutOrder = 2,
						Text = localization[eventCategory],
						TextTruncate = Enum.TextTruncate.None,
						textStyle = tokens.Color.Content.Emphasis,
						fontStyle = tokens.Typography.BodyLarge,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = false,
					}),
				})
				else nil,

			EventTime = if props.eventStatus == "Upcoming"
				then React.createElement("Frame", {
					LayoutOrder = 5,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
				}, {
					Layout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),

					Icon = React.createElement(Icon, {
						LayoutOrder = 1,
						name = "icons/actions/calendar_small",
						size = IconSize.Small,
						style = tokens.Color.Content.Emphasis,
					}),

					Label = React.createElement(text, {
						LayoutOrder = 2,
						Text = formatDate(virtualEventDates.startDate, true),
						TextTruncate = Enum.TextTruncate.None,
						textStyle = tokens.Color.Content.Emphasis,
						fontStyle = tokens.Typography.BodyLarge,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = false,
					}),
				})
				else nil,
		}),
	})
end

return EventDetailsBody