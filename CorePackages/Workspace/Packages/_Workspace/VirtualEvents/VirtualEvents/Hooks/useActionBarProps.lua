local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local getEventCtaButtonState = require(VirtualEvents.Common.getEventCtaButtonState)
local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local React = require(VirtualEvents.Parent.React)
local UIBlox = require(VirtualEvents.Parent.UIBlox)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)
local GamePlayButton = require(VirtualEvents.Parent.GamePlayButton)
local usePlayButtonState = GamePlayButton.usePlayButtonState
local RoactNetworking = require(VirtualEvents.Parent.RoactServiceTags).RoactNetworking
local useRoactService = require(VirtualEvents.Parent.RobloxAppHooks).useRoactService

local Images = UIBlox.App.ImageSet.Images
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local function useActionBarProps(data, kind, data2, buttonRef)
	local localization = useLocalization({
		notifyMe = "Feature.VirtualEvents.NotifyMe",
		unfollowEvent = "Feature.VirtualEvents.UnfollowEvent",
		joinEvent = "Feature.VirtualEvents.JoinEvent",
		goHome = "Feature.VirtualEvents.GoHome",
	})

	local roactService = useRoactService(RoactNetworking)
	local playButtonState = usePlayButtonState(roactService, tostring(data.universeId))
	local eventCtaButtonState = getEventCtaButtonState(playButtonState)
	local isJoinEventDisabled = eventCtaButtonState.isJoinEventDisabled
	local isRsvpDisabled = eventCtaButtonState.isRsvpDisabled

	local button = React.useMemo(
		function()
			if data.eventStatus ~= "cancelled" and data.eventStatus ~= "moderated" then
				if kind == "Upcoming" or kind == "UpcomingImminent" then
					if data.userRsvpStatus == "going" then
						return {
							props = {
								buttonType = ButtonType.Secondary,
								text = localization.unfollowEvent,
								icon = Images["icons/actions/favoriteOn"],
								onActivated = data2.onRsvpChanged,
								buttonRef = buttonRef,
								isDisabled = isRsvpDisabled,
							},
						}
					end
					return {
						props = {
							buttonType = ButtonType.PrimarySystem,
							text = localization.notifyMe,
							icon = Images["icons/actions/favoriteOff"],
							onActivated = data2.onRsvpChanged,
							buttonRef = buttonRef,
							isDisabled = isRsvpDisabled,
						},
					}
				elseif kind == "Ongoing" or kind == "ElapsedImminent" then
					return {
						props = {
							buttonType = ButtonType.PrimaryContextual,
							text = localization.joinEvent,
							onActivated = data2.onJoinEvent,
							buttonRef = buttonRef,
							isDisabled = isJoinEventDisabled,
						},
					}
				end
				return nil
			end

			return {
				props = {
					buttonType = ButtonType.Secondary,
					text = localization.goHome,
					onActivated = data2.onClose,
					buttonRef = buttonRef,
				},
			}
		end,
		{
			data,
			kind,
			data2,
			buttonRef,
			isRsvpDisabled,
			isJoinEventDisabled,
		}
	)

	local result = React.useMemo(function()
		if data.eventStatus ~= "cancelled" and data.eventStatus ~= "moderated" and kind ~= "Elapsed" then
			return {
				props = {
					anchorPoint = Vector2.new(0.5, 0.5),
					position = UDim2.fromScale(0.5, 0.5),
					icon = Images["icons/actions/share"],
					userInteractionEnabled = true,
					onActivated = data2.onShare,
				},
			}
		end
		return nil
	end, { data, kind, data2 })

	local result2 = React.useMemo(function()
		return {
			button = button,
			icons = { result },
		}
	end, { button, result })

	return result2
end

return useActionBarProps