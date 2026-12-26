local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Avatar = Foundation.Avatar
local AvatarSize = Foundation.Enums.AvatarSize
local View = Foundation.View

local function ParticipantAvatar(props)
	return React.createElement(View, {
		Size = UDim2.fromOffset(props.ringSize, props.ringSize),
		tag = "position-center-center anchor-center-center",
	}, {
		SpeakingRing = if props.isSpeaking
			then React.createElement(View, {
				Size = UDim2.fromOffset(props.ringSize, props.ringSize),
				tag = "position-center-center anchor-center-center stroke-thick stroke-system-success radius-circle",
				testId = "friends-calling-participant-speaking",
			})
			else nil,

		Avatar = React.createElement(View, {
			GroupTransparency = if props.isDimmed then 0.7 else nil,
			tag = "position-center-center anchor-center-center auto-xy",
			testId = "friends-calling-participant-avatar",
		}, {
			Headshot = React.createElement(Avatar, {
				size = props.avatarSize,
				userId = props.userId,
			}),
		}),
	})
end

return ParticipantAvatar