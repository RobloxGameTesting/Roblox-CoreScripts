local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local FriendsCommon = require(parent.FriendsCommon)
local React = require(parent.React)
local SocialCommon = require(parent.SocialCommon)

local FFlagShareSheetDesktopReadiness = require(ShareSheet.Flags.FFlagShareSheetDesktopReadiness)
local ShareSheetItemView = require(script.Parent.ShareSheetItemView)

local useGetPresenceByUserId = FriendsCommon.Hooks.useGetPresenceByUserId
local convertToFoundationPresenceEnum = SocialCommon.Utils.convertToFoundationPresenceEnum

local function ShareSheetItemContainer(props)
	local getPresenceByUserId = useGetPresenceByUserId(props.primaryUserId)
	local userPresence
	if getPresenceByUserId and getPresenceByUserId.userPresenceType then
		userPresence = convertToFoundationPresenceEnum(getPresenceByUserId.userPresenceType)
	else
		userPresence = Foundation.Enums.UserPresence.None
	end

	return React.createElement(ShareSheetItemView, {
		icon = props.icon,
		isSelected = props.isSelected,
		primaryUserId = props.primaryUserId,
		secondUserId = props.secondUserId,
		label = props.label,
		onActivated = props.onActivated,
		shouldAnimate = props.shouldAnimate,
		userPresence = userPresence,
		width = if FFlagShareSheetDesktopReadiness then props.width else nil,
		LayoutOrder = props.LayoutOrder,
	})
end

return ShareSheetItemContainer