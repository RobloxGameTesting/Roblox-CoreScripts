local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local formatDate = require(VirtualEvents.Common.formatDate)
local getVirtualEventDates = require(VirtualEvents.Common.getVirtualEventDates)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useStyle = UIBlox.Core.Style.useStyle

local result = utf8.char(8226)

local function EventTimer(props)
	local style = useStyle()
	local localization = useLocalization({ cancelled = "Feature.VirtualEvents.EventCancelledText" })
	local isCancelled = props.virtualEvent.eventStatus == "cancelled"

	local virtualEventDates = React.useMemo(function()
		return getVirtualEventDates(props.virtualEvent)
	end, { props.virtualEvent })

	return React.createElement(StyledTextLabel, {
		text = if isCancelled
			then localization.cancelled
			else ("%s %s %s"):format(
				formatDate(virtualEventDates.startDate),
				result,
				formatDate(virtualEventDates.endDate)
			),
		automaticSize = Enum.AutomaticSize.XY,
		fontStyle = style.Font.CaptionHeader,
		colorStyle = if isCancelled then style.Theme.Alert else style.Theme.TextMuted,
	})
end

return EventTimer