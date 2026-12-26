local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local Players = game:GetService("Players")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local Foundation = require(VirtualEvents.Parent.Foundation)
local React = require(VirtualEvents.Parent.React)
local EventSocialProof = require(VirtualEvents.Components.EventSocialProof)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local formatNumberWithShortUnits = require(VirtualEvents.Common.formatNumberWithShortUnits)
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function AttendanceChip(props)
	local tokens = useTokens()
	local localization = useLocalization({
		interested = "Feature.VirtualEvents.AttendanceBeforeEvent",
		attendingNow = "Feature.VirtualEvents.AttendanceDuringEvent",
	})

	local experienceDetails = props.virtualEvent.experienceDetails
	local rsvpCounters = props.virtualEvent.rsvpCounters
	local isOngoing = props.eventStatus == "Ongoing"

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
		isOngoing and experienceDetails and experienceDetails.playing == 0
		or not isOngoing and rsvpCounters and rsvpCounters.going == 0
	then
		return nil
	end

	local going = if rsvpCounters and rsvpCounters.going then rsvpCounters.going else 0
	local playing = if experienceDetails and experienceDetails.playing then experienceDetails.playing else 0

	return React.createElement(View, {
		backgroundStyle = tokens.Inverse.Surface.Surface_300,
		tag = {
			["row gap-xsmall size-0-700 auto-x align-y-center align-x-center clip radius-circle"] = true,
		},
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 12),
		}),

		EventSocialProof = React.createElement(EventSocialProof, {
			userIds = userIds,
			desiredFirstUserId = if Players.LocalPlayer then tostring(Players.LocalPlayer.UserId) else nil,
		}),

		AttendanceCount = React.createElement(Text, {
			Text = ("%s %s"):format(
				formatNumberWithShortUnits(if isOngoing then playing else going),
				if isOngoing then localization.attendingNow else localization.interested
			),
			textStyle = tokens.Inverse.Content.Emphasis,
			fontStyle = tokens.Typography.TitleSmall,
			tag = "auto-x size-0-full shrink text-caption-large text-truncate-end",
		}),
	})
end

return AttendanceChip