local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local Players = game:GetService("Players")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local React = require(VirtualEvents.Parent.React)
local AttendanceCount = require(VirtualEvents.Components.AttendanceCount)
local FacePile = require(VirtualEvents.Components.FacePile)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local function Attendance(props)
	local experienceDetails = props.virtualEvent.experienceDetails
	local rsvpCounters = props.virtualEvent.rsvpCounters

	local userIds = React.useMemo(function()
		local userIds = {}
		if props.virtualEvent.rsvps then
			for _, rsvp in props.virtualEvent.rsvps do
				if rsvp.rsvpStatus == "going" then
					table.insert(userIds, tostring(rsvp.userId))
				end
			end
		end
		return userIds
	end, { props.virtualEvent })

	if
		props.eventStatus == "Ongoing" and experienceDetails and experienceDetails.playing == 0
		or props.eventStatus ~= "Ongoing" and rsvpCounters and rsvpCounters.going == 0
	then
		return nil
	end

	return React.createElement("Folder", nil, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),

		AttendanceCount = React.createElement(AttendanceCount, {
			layoutOrder = 1,
			eventStatus = props.eventStatus,
			interested = if rsvpCounters and rsvpCounters.going then rsvpCounters.going else 0,
			attending = if experienceDetails and experienceDetails.playing then experienceDetails.playing else 0,
		}),

		FacePile = React.createElement(FacePile, {
			layoutOrder = 2,
			userIds = userIds,
			desiredFirstUserId = if Players.LocalPlayer then tostring(Players.LocalPlayer.UserId) else nil,
		}),
	})
end

return Attendance