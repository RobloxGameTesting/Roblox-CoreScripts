local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ParticipantAvatar = require(script.Parent.ParticipantAvatar)
local RingingIndicator = require(script.Parent.RingingIndicator)

local AvatarSize = Foundation.Enums.AvatarSize
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function useAbsoluteSize()
	local ref = React.useRef(nil)
	local state, setState = React.useState(Vector2.zero)

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end
		local function update() -- 1 equivalent call inferred from this helper
			setState(current.AbsoluteSize)
		end
		update() -- inferred equivalent call
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, {})

	return ref, state
end

local function CallParticipantCard(props)
	local tokens = useTokens()
	local ref, state = useAbsoluteSize()
	local ref2, state2 = useAbsoluteSize()
	local size_2600 = tokens.Size.Size_2600
	local medium = tokens.Padding.Medium

	local udim = UDim2.fromScale(0.5, 0.5)
	local scale = 1
	if state.X > 0 and state.Y > 0 then
		local dy = state.Y - state2.Y
		local min = math.min(size_2600, state.X - 2 * medium, dy - medium)
		scale = math.max(min, 0) / size_2600
		udim = UDim2.new(0.5, 0, 0, math.min(state.Y / 2, dy - min / 2))
	end

	return React.createElement(View, {
		ref = ref,
		tag = "size-full stroke-standard stroke-default radius-large clip bg-surface-200",
		testId = props.testId,
	}, {
		Avatar = React.createElement(View, {
			Position = udim,
			Size = UDim2.fromOffset(size_2600, size_2600),
			scale = scale,
			tag = "anchor-center-center",
		}, {
			Avatar = React.createElement(ParticipantAvatar, {
				avatarSize = AvatarSize.Pictogram,
				isDimmed = props.isDimmed,
				isSpeaking = props.isSpeaking,
				ringSize = size_2600,
				userId = props.userId,
			}),
		}),
		Footer = React.createElement(View, {
			ref = ref2,
			tag = "col gap-xsmall position-bottom-left anchor-bottom-left size-full-0 auto-y padding-medium",
		}, {
			NameRow = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "row align-y-center gap-xsmall size-full-0 auto-y" },
				{
					Muted = if props.isMuted
						then React.createElement(Icon, {
							LayoutOrder = 1,
							name = IconName.MicrophoneSlash,
							size = IconSize.Small,
							testId = "friends-calling-participant-muted",
						})
						else nil,

					Name = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.name,
						tag = "shrink auto-xy text-title-medium text-no-wrap text-align-x-left text-truncate-end content-emphasis",
						testId = "friends-calling-participant-name",
					}),
				}
			),
			StatusRow = if props.statusText ~= nil
				then React.createElement(
					View,
					{ LayoutOrder = 2, tag = "row align-y-center gap-xsmall size-full-0 auto-y" },
					{
						Status = React.createElement(Text, {
							LayoutOrder = 1,
							Text = props.statusText,
							tag = "shrink auto-xy text-body-medium text-no-wrap text-align-x-left text-truncate-end content-default",
							testId = "friends-calling-participant-status",
						}),
						Animation = if props.showStatusAnimation
							then React.createElement(RingingIndicator, {
								LayoutOrder = 2,
								testId = "friends-calling-participant-activity",
							})
							else nil,
					}
				)
				else nil,
		}),
	})
end

return CallParticipantCard