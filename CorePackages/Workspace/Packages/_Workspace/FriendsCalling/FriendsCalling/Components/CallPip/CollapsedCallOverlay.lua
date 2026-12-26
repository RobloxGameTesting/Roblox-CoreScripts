local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local CallParticipantCard = require(FriendsCalling.Components.CallParticipant.CallParticipantCard)
local ParticipantAvatar = require(FriendsCalling.Components.CallParticipant.ParticipantAvatar)
local RingingIndicator = require(FriendsCalling.Components.CallParticipant.RingingIndicator)
local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local passInputThrough = require(FriendsCalling.Utils.passInputThrough)

local FriendsCallingParticipantStatus = Enum.FriendsCallingParticipantStatus
local AvatarSize = Foundation.Enums.AvatarSize
local IconName = Foundation.Enums.IconName
local IconButton = Foundation.IconButton
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View

local function CollapsedCallOverlay(props)
	local participant = props.participant
	local v = if participant ~= nil then participant.showStatusAnimation else props.isRinging
	local selfParticipant = props.selfParticipant
	local isMuted = selfParticipant ~= nil and selfParticipant.status == FriendsCallingParticipantStatus.Muted
	local flag = props.callVolume == 0
	return React.createElement(
		View,
		{
			ref = props.onDragInputTarget,
			tag = "col align-x-center align-y-center gap-small size-full padding-medium stroke-standard stroke-default radius-large clip bg-surface-200",
			testId = "friends-calling-pip-drag-target",
		},
		{
			Avatar = React.createElement(View, {
				LayoutOrder = 1,
				ref = passInputThrough,
				Size = UDim2.fromOffset(70, 70),
			}, {
				Content = if v then React.createElement(
						View,
						{ tag = "row align-y-center gap-xsmall auto-xy position-center-center anchor-center-center" },
						{
							Status = React.createElement(Text, {
								LayoutOrder = 1,
								Text = if participant ~= nil then participant.statusText or "" else "Ringing",
								tag = "auto-xy text-body-medium text-align-x-center content-default",
								testId = "friends-calling-pip-ringing",
							}),
							Animation = React.createElement(RingingIndicator, {
								LayoutOrder = 2,
								testId = "friends-calling-participant-activity",
							}),
						}
					)
					elseif participant ~= nil then React.createElement(ParticipantAvatar, {
						avatarSize = AvatarSize.XLarge,
						isDimmed = participant.isDimmed,
						isSpeaking = participant.isSpeaking,
						ringSize = 70,
						userId = participant.userId,
					})
					else nil,
			}),

			Actions = if v
				then nil
				else React.createElement(
					View,
					{
						LayoutOrder = 2,
						tag = "row align-x-center align-y-center gap-xsmall auto-xy padding-xsmall radius-circle bg-over-media-300",
					},
					{
						Speaker = React.createElement(IconButton, {
							LayoutOrder = 1,
							icon = if flag then IconName.HeadphonesSlash else IconName.Headphones,
							isCircular = true,
							onActivated = function()
								props.onToggleConversationAudio(not flag)
							end,
							size = InputSize.Medium,
							testId = "friends-calling-pip-speaker",
						}),
						Microphone = React.createElement(IconButton, {
							LayoutOrder = 2,
							icon = if isMuted then IconName.MicrophoneSlash else IconName.Microphone,
							isCircular = true,
							onActivated = function()
								props.onToggleMicrophone(not isMuted)
							end,
							size = InputSize.Medium,
							testId = "friends-calling-pip-microphone",
						}),
					}
				),
		}
	)
end

return CollapsedCallOverlay