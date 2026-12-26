local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local GraphQLServer = require(VirtualEvents.Parent.GraphQLServer)
local React = require(VirtualEvents.Parent.React)
local useLocalization = require(VirtualEvents.Parent.Localization).Hooks.useLocalization
local VirtualEventsState = require(VirtualEvents.Parent.VirtualEventsState)

local function useCTAProps(p, kind, flag: boolean, data)
	local localization = useLocalization({
		notifyMe = "Feature.VirtualEvents.NotifyMe",
		unfollowEvent = "Feature.VirtualEvents.UnfollowEvent",
		join = "Feature.VirtualEvents.Join",
		goHome = "Feature.VirtualEvents.GoHome",
	})

	local button = React.useMemo(function()
		if p.eventStatus ~= "cancelled" and p.eventStatus ~= "moderated" then
			if kind == "Upcoming" or kind == "UpcomingImminent" then
				if p.userRsvpStatus == "going" then
					return {
						text = localization.unfollowEvent,
						icon = nil,
						variant = "Standard",
						onActivated = data.onRsvpChanged,
					}
				end
				return {
					text = localization.notifyMe,
					icon = nil,
					variant = flag and "Emphasis" or "Standard",
					onActivated = data.onRsvpChanged,
				}
			elseif kind == "Ongoing" or kind == "ElapsedImminent" then
				return {
					text = localization.join,
					icon = nil,
					variant = "Emphasis",
					onActivated = data.onJoinEvent,
				}
			end
			return nil
		end

		return {
			text = localization.goHome,
			icon = nil,
			variant = "Standard",
			onActivated = data.onClose,
		}
	end, { p, kind, data })

	local icon = React.useMemo(function()
		if p.eventStatus ~= "cancelled" and p.eventStatus ~= "moderated" and kind ~= "Elapsed" then
			return {
				text = nil,
				icon = "icons/actions/shareArrowOff",
				variant = "Standard",
				onActivated = data.onShare,
			}
		end
		return nil
	end, { p, kind, data })

	local result = React.useMemo(function()
		return {
			button = button,
			icon = icon,
		}
	end, { button, icon })

	return result
end

return useCTAProps