local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ExpChat = script:FindFirstAncestor("ExpChat")

local parent = ExpChat.Parent
local React = require(parent.React)
local isTenFootInterface = require(parent.AppCommonLib).isTenFootInterface
local SharedFlags = require(parent.SharedFlags)

local withSignalsData = require(script.Parent.withSignalsData)
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Foundation = require(parent.Foundation)
local Image = Foundation.Image

local v = 0.6
local vector2 = Vector2.new(-1, 0)
local defineFastFlag = game:DefineFastFlag("EnableChatMicPerfBinding", false)
local FFlagExpChatMicBubbleSingleImage = require(ExpChat.Flags.FFlagExpChatMicBubbleSingleImage)

local defineFastFlag2 = game:DefineFastFlag("EnableDarkerShimmerTransparency", false)
local defineFastInt = game:DefineFastInt("ExpChatMicActivityHeartbeatIncrement", 3)
if defineFastFlag2 then
	v = 0.4
end
local GetFFlagExpChatEnableVoiceReverseNudge = require(ExpChat.Flags.GetFFlagExpChatEnableVoiceReverseNudge)
local GetFFlagExpChatUseVoiceParticipantsStore = SharedFlags.GetFFlagExpChatUseVoiceParticipantsStore

local Helpers = ExpChat.BubbleChat.Helpers
local getVoiceIndicatorAssetName = require(Helpers.getVoiceIndicatorAssetName)

local function createTweenShimmeringEffect(ref)
	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Circular, Enum.EasingDirection.Out, -1)
	local goal = { Offset = Vector2.new(1, 0) }
	local tween = TweenService:Create(ref:getValue(), tweenInfo, goal)

	return tween
end

local function ControlBubble(props)
	local state, setState
	local image
	local v2

	if FFlagExpChatMicBubbleSingleImage then
		state, setState = React.useBinding(0)
		image = props.iconAssetName or getVoiceIndicatorAssetName(props.voiceState, 1, props.iconStyle, false)
		v2 = Image
	elseif defineFastFlag then
		state, setState = React.useBinding(0)
		image = state:map(function(value)
			return props.iconAssetName or getVoiceIndicatorAssetName(props.voiceState, value, props.iconStyle, false)
		end)

		v2 = Image
	else
		state, setState = React.useState(0)
		v2 = ImageSetLabel
	end

	local ref = React.useRef(0)
	local _ref = React.useRef(nil)
	local _ref2 = React.useRef(nil)

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	React.useEffect(function()
		if ref2.current then
			local uiGradient = ref2.current:FindFirstChildWhichIsA("UIGradient", true)
			if uiGradient then
				ref3.current = uiGradient
			end
		end
	end, { ref2 })

	React.useEffect(function()
		local connection
		if props.voiceState and props.voiceState == "Talking" then
			local postSimulationConnection = RunService.PostSimulation:Connect(function()
				local current = ref.current or 0
				ref.current = (current + 1) % defineFastInt

				if ref.current == 0 then
					setState(math.random())
				end
			end)

			return function()
				if postSimulationConnection then
					postSimulationConnection:Disconnect()
					postSimulationConnection = nil
				end
			end
		elseif props.voiceState and props.voiceState == "Connecting" and ref3 then
			local tweenShimmeringEffect = createTweenShimmeringEffect(ref3)
			tweenShimmeringEffect:Play()

			return function()
				tweenShimmeringEffect:Cancel()

				if ref3 and ref3.current then
					ref3.current.Offset = vector2
				end
			end
		end
		return function()
			if connection then
				connection:Disconnect()
				connection = nil
			end
		end
	end, { props.voiceState })

	local callback

	if GetFFlagExpChatUseVoiceParticipantsStore() then
		local ref4 = React.useRef(props.voiceState)
		React.useEffect(function()
			ref4.current = props.voiceState
		end, { props.voiceState })

		callback = React.useCallback(function(p)
			if props.onActivated then
				props.onActivated(p, ref4.current)
			end
		end, { props.onActivated })
	end

	if not defineFastFlag and not FFlagExpChatMicBubbleSingleImage then
		local iconAssetName = props.iconAssetName
			or getVoiceIndicatorAssetName(props.voiceState, state, props.iconStyle, false)

		if GetFFlagExpChatEnableVoiceReverseNudge() then
			iconAssetName = props.iconAssetName
				or getVoiceIndicatorAssetName(props.voiceState, state, props.iconStyle, props.isUserToxic)
		end
		image = Images[iconAssetName]
	end

	return React.createElement("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 1),
		Interactable = if isTenFootInterface() then false else nil,
		Selectable = if isTenFootInterface() then false else nil,
		Size = props.controlBubbleSize,
		LayoutOrder = props.LayoutOrder,
		BorderSizePixel = 0,
		Transparency = 1,
		ZIndex = 2,
		[React.Event.Activated] = if GetFFlagExpChatUseVoiceParticipantsStore() then callback else props.onActivated,
		BackgroundTransparency = 1,
		ref = ref2,
	}, {
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, props.cornerRadiusOffset),
		}),
		Contents = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadiusOffset),
			}),
			Icon = React.createElement(v2, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = props.iconSize,
				BackgroundTransparency = 1,
				ImageTransparency = props.iconTransparency,
				BorderSizePixel = 0,
				Image = image,
			}, {
				ShimmerGradient = React.createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(v, v, v)),
						ColorSequenceKeypoint.new(0.5, Color3.new(0.8, 0.8, 0.8)),
						ColorSequenceKeypoint.new(1, Color3.new(v, v, v)),
					}),
					Enabled = props.voiceState == "Connecting",
					Rotation = -45,
					Offset = vector2,
				}),
				ActivityGradient = FFlagExpChatMicBubbleSingleImage and React.createElement("UIGradient", {
					Color = state:map(function(value)
						return ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(value * 0.5, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(value * 0.5 + 1e-6, Color3.new(0, 0, 0)),
							ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
						})
					end),
					Transparency = NumberSequence.new(0),
					Enabled = props.voiceState ~= "Connecting",
					Rotation = 0,
				}),
			}),
		}),
	})
end

if GetFFlagExpChatUseVoiceParticipantsStore() then
	return React.memo(withSignalsData(ControlBubble))
end
return React.memo(ControlBubble)