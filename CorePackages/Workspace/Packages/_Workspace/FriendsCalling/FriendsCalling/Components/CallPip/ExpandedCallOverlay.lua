local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local CallParticipantCard = require(FriendsCalling.Components.CallParticipant.CallParticipantCard)
local GetFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore)
local passInputThrough = require(FriendsCalling.Utils.passInputThrough)

local FFlagFriendsCallingIncludeNameRingingState = require(FriendsCalling.Flags.FFlagFriendsCallingIncludeNameRingingState)

local FriendsCallingParticipantStatus = Enum.FriendsCallingParticipantStatus
local HeaderBar = Foundation.HeaderBar
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function useElapsedText(connectedAt: number?)
	local state, setState = React.useState(nil)
	React.useEffect(function()
		if connectedAt == nil then
			setState(nil)
			return
		end
		local flag = true
		local function tick()
			if not flag then
				return
			end
			local elapsed = math.max(0, math.floor(os.clock() - connectedAt))
			setState(string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60))
			task.delay(1, tick)
		end
		tick()
		return function()
			flag = false
		end
	end, { connectedAt })
	return state
end

local function ExpandedCallOverlay(props)
	local participant = props.participants[1]
	local v = props.isRinging and not FFlagFriendsCallingIncludeNameRingingState
	local tokens = useTokens()
	local selfParticipant = props.selfParticipant
	local isMuted = selfParticipant ~= nil and selfParticipant.status == FriendsCallingParticipantStatus.Muted
	local flag = props.callVolume == 0
	local text = useElapsedText(props.connectedAt)
	local state, ref = React.useState(nil)
	local state2, ref2 = React.useState(nil)
	local position, setPosition = React.useBinding(UDim2.fromScale(0, 0))
	React.useLayoutEffect(function()
		if state == nil or state2 == nil then
			return
		end
		local state3 = state
		local state4 = state2
		local function sync() -- 1 equivalent call inferred from this helper
			local vector = state4.AbsolutePosition - state3.AbsolutePosition + state4.AbsoluteSize / 2
			setPosition(UDim2.fromOffset(vector.X, vector.Y))
		end
		sync() -- inferred equivalent call
		local absolutePositionChangedConnection = state2:GetPropertyChangedSignal("AbsolutePosition"):Connect(sync)
		local absoluteSizeChangedConnection = state2:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
		return function()
			absolutePositionChangedConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { state, state2 })
	return React.createElement(View, {
		ref = ref,
		tag = {
			["size-full bg-surface-100"] = true,
			["stroke-standard stroke-default radius-large clip"] = props.hasRoundedCorners,
		},
	}, {
		Stack = React.createElement(View, {
			padding = { top = UDim.new(0, props.topPadding) },
			ref = props.onDragInputTarget,
			tag = "col align-x-center size-full",
			testId = "friends-calling-pip-drag-target",
		}, {
			Header = React.createElement(View, {
				LayoutOrder = 1,
				ref = passInputThrough,
				tag = "size-full-0 auto-y",
			}, {
				Bar = React.createElement(
					HeaderBar.Root,
					{ hasBackground = false, testId = "friends-calling-pip-header" },
					{
						Leading = React.createElement(HeaderBar.Leading, nil, {
							Spacer = React.createElement(View, {
								ref = ref2,
								tag = "size-1000-1000",
							}),
						}),
						Content = React.createElement(HeaderBar.Content, nil, {
							Titles = React.createElement(
								View,
								{ tag = "col align-x-center auto-xy" },
								{
									Title = React.createElement(Text, {
										LayoutOrder = 1,
										Text = if participant ~= nil then participant.name else v and "Ringing" or "",
										tag = "auto-xy text-title-large content-emphasis",
										testId = "friends-calling-pip-title",
									}),
									Timer = if text ~= nil
										then React.createElement(Text, {
											LayoutOrder = 2,
											Text = text,
											tag = "auto-xy text-body-medium content-default",
											testId = "friends-calling-pip-timer",
										})
										else nil,
								}
							),
						}),

						Trailing = React.createElement(HeaderBar.Trailing, nil, {
							Spacer = React.createElement(View, { tag = "size-1000-1000" }),
						}),
					}
				),
			}),

			Body = React.createElement(View, {
				LayoutOrder = 2,
				ref = passInputThrough,
				tag = "fill size-full-0 padding-x-xlarge padding-bottom-xxlarge",
			}, {
				PlayerCard = if participant ~= nil
					then React.createElement(CallParticipantCard, {
						userId = participant.userId,
						name = participant.name,
						statusText = participant.statusText,
						isMuted = participant.isMuted,
						isSpeaking = participant.isSpeaking,
						isDimmed = participant.isDimmed,
						showStatusAnimation = participant.showStatusAnimation,
						testId = "friends-calling-pip-player-card",
					})
					else nil,
			}),

			Actions = React.createElement(
				View,
				{ LayoutOrder = 3, tag = "auto-xy padding-x-xlarge padding-bottom-xlarge" },
				{
					Pill = React.createElement(
						View,
						{ tag = "row align-y-center gap-medium auto-xy padding-medium radius-circle bg-over-media-0" },
						{
							Message = if props.onOpenChat
								then React.createElement(IconButton, {
									LayoutOrder = 1,
									icon = IconName.SpeechBubbleAlignCenter,
									isCircular = true,
									onActivated = props.onOpenChat,
									size = InputSize.Large,
									testId = "friends-calling-pip-message",
								})
								else nil,

							Speaker = React.createElement(IconButton, {
								LayoutOrder = 2,
								icon = if flag then IconName.HeadphonesSlash else IconName.Headphones,
								isCircular = true,
								onActivated = function()
									props.onToggleConversationAudio(not flag)
								end,
								size = InputSize.Large,
								testId = "friends-calling-pip-speaker",
							}),
							Microphone = React.createElement(IconButton, {
								LayoutOrder = 3,
								icon = if isMuted then IconName.MicrophoneSlash else IconName.Microphone,
								isCircular = true,
								onActivated = function()
									props.onToggleMicrophone(not isMuted)
								end,
								size = InputSize.Large,
								testId = "friends-calling-pip-microphone",
							}),
							EndCall = React.createElement(View, {
								LayoutOrder = 4,
								onActivated = props.onEndCall,
								tag = "align-x-center align-y-center size-1200-1200 radius-circle bg-system-alert",
								testId = "friends-calling-pip-end-call",
							}, {
								Icon = React.createElement(Icon, {
									name = IconName.X,
									ref = passInputThrough,
									size = IconSize.Medium,
									style = tokens.Color.Extended.White.White_100,
								}),
							}),
						}
					),
				}
			),
		}),

		Collapse = React.createElement(IconButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			ZIndex = 2,
			icon = IconName.TwoArrowsToCenter,
			onActivated = props.onCollapse,
		}),
	})
end

return ExpandedCallOverlay