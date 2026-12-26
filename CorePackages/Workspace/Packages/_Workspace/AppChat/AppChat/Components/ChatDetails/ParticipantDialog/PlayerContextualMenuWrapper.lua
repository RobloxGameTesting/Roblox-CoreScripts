local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Component = require(parent.PlayerContextualMenu).Component
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local UIBlox = require(parent.UIBlox)
local Responsive = require(parent.Responsive)
local memo = React.memo

local Images = UIBlox.App.ImageSet.Images
local Interactable = UIBlox.Core.Control.Interactable

local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local result = require(AppChat.Logger):new(script.Name)
local types = require(AppChat.types)
local useGetFriendshipStatus = require(parent.FriendsHydrationReact).useGetFriendshipStatus
local FFlagSkipBlockModal = SharedFlags.FFlagSkipBlockModal

local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

function PlayerContextualMenuWrapper(props)
	local breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)

	local getPresenceByUserId = useGetPresenceByUserId(props.participantId)

	local subjectPresence
	if getPresenceByUserId then
		subjectPresence = {
			locationString = getPresenceByUserId.lastLocation,
			locationPlaceId = if getPresenceByUserId.placeId ~= "" then getPresenceByUserId.placeId else nil,
			locationRootPlaceId = if getPresenceByUserId.rootPlaceId ~= "" then getPresenceByUserId.rootPlaceId else nil,
			locationUniverseId = if getPresenceByUserId.universeId ~= "" then getPresenceByUserId.universeId else nil,
			status = getPresenceByUserId.userPresenceType,
		}
	end

	local robloxFriendshipStatus = useGetFriendshipStatus(props.participantId)

	local isInExperience = useIsInExperience()
	local enableExperienceCTAs = not isInExperience
	return React.createElement(Interactable, {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		onStateChanged = function() end,
		Selectable = false,
		[React.Event.Activated] = props.onDismiss,
	}, {
		PCM = React.createElement(Component, {
			enableExperienceCTAs = enableExperienceCTAs,
			subjectPresence = subjectPresence,
			subjectUserId = props.participantId,

			robloxFriendshipStatus = robloxFriendshipStatus,
			closeCentralOverlayThunk = function() end,
			onReportActivated = props.openReportUser and function()
				result:info(
					"User activated reportUser | userId: {}, conversationId: {}",
					props.participantId,
					props.conversationId
				)
				props.openReportUser(props.participantId, props.conversationId)
			end,

			onBlockActivated = props.openBlockingModal and function()
				props.openBlockingModal(props.participantId, props.conversationId)
			end,

			skipBlockModal = FFlagSkipBlockModal,
			additionalButtons = if props.showRemoveUserButton
				then {
					{
						icon = Images["icons/actions/leave"],
						text = props.removeFromGroupText,
						onActivated = function()
							props.openRemoveUserDialog(props.participantId, props.conversationId)
						end,
					},
				}
				else nil,

			width = UDim.new(0, if breakpointXOrSmaller then 300 else 400),
		}),
	})
end

return memo(PlayerContextualMenuWrapper)