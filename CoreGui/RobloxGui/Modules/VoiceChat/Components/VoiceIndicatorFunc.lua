local CorePackages = game:GetService("CorePackages")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local ReactIs = require(CorePackages.Packages.ReactIs)

local UIBlox = require(CorePackages.Packages.UIBlox)
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local useVoiceState = require(RobloxGui.Modules.VoiceChat.Hooks.useVoiceState)
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local defineFastInt = game:DefineFastInt("MicTalkingUpdateFrequency", 3)

local udim = UDim2.fromOffset(28, 28)

local function useJoinBinding(state, state2) -- 1 equivalent call inferred from this helper
	return React.useMemo(function()
		return Roact.joinBindings({ state, state2 })
	end, { state, state2 })
end

local function mapLevelToIcon(iconStyle, showConnectingShimmer) -- 1 equivalent call inferred from this helper
	return function(list)
		local item = list[1]
		local item2 = list[2]
		if item == Constants.VOICE_STATE.MUTED or item == Constants.VOICE_STATE.LOCAL_MUTED then
			return default:GetIcon("Muted", iconStyle)
		elseif item == Constants.VOICE_STATE.CONNECTING or item == Constants.VOICE_STATE.HIDDEN then
			if showConnectingShimmer and iconStyle == "MicLight" then
				return default:GetIcon("Connecting", "MicDark")
			end
			return default:GetIcon("Connecting", iconStyle)
		elseif item == Constants.VOICE_STATE.INACTIVE then
			return default:GetIcon("Unmuted0", iconStyle)
		elseif item == Constants.VOICE_STATE.TALKING then
			local v = math.floor(0.5 + 5 * item2) * 20
			return default:GetIcon("Unmuted" .. tostring(v), iconStyle)
		end
		return default:GetIcon("Error", iconStyle)
	end
end

local voiceStateSet = {
	[Constants.VOICE_STATE.ERROR] = true,
	[Constants.VOICE_STATE.HIDDEN] = true,
}

local function GenerateGUID(): string
	return HttpService:GenerateGUID()
end

local function createTweenShimmeringEffect(ref)
	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Circular, Enum.EasingDirection.Out, -1)
	local goal = { Offset = Vector2.new(1, 0) }
	local tween = TweenService:Create(ref:getValue(), tweenInfo, goal)

	return tween
end

local function VoiceIndicator(props)
	local voiceState = useVoiceState(props.userId, props.disable or false)
	local state, setState = React.useBinding(0)
	local selectable = props.selectable == nil or props.selectable
	local state2, setState2 = React.useBinding(voiceState)
	local joinBinding = useJoinBinding(state2, state) -- inferred equivalent call
	local current = React.useRef(GenerateGUID()).current or ""
	setState2(voiceState)

	local enabled = voiceState == Constants.VOICE_STATE.CONNECTING
	local showConnectingShimmer = props.showConnectingShimmer == true
	local ref = React.useRef(nil)

	React.useEffect(function()
		if showConnectingShimmer and enabled and ref.current then
			local tweenShimmeringEffect = createTweenShimmeringEffect(ref)
			tweenShimmeringEffect:Play()

			return function()
				tweenShimmeringEffect:Cancel()
			end
		end
		return function() end
	end, { enabled, showConnectingShimmer })

	local ref2 = React.useRef(false)
	ref2.current = voiceState == Constants.VOICE_STATE.TALKING

	React.useEffect(function()
		local count = 0

		RunService:BindToRenderStep(current, 1, function()
			if not ref2.current then
				return
			end

			count += 1
			if count >= defineFastInt then
				count = 0
				setState(math.random())
			end
		end)

		return function()
			RunService:UnbindFromRenderStep(current)
		end
	end, { current })

	local visible = not (props.hideOnError and (not voiceState or voiceStateSet[voiceState]))
	local imageTransparency = if voiceState == Constants.VOICE_STATE.LOCAL_MUTED then 0.5 else 0

	if props.iconTransparency then
		local imageTransparency2 = imageTransparency
		if ReactIs.isBinding(props.iconTransparency) then
			imageTransparency = props.iconTransparency:map(function(value)
				return 1 - (1 - value) * (1 - imageTransparency2)
			end)
		else
			imageTransparency = 1 - (1 - props.iconTransparency) * (1 - imageTransparency2)
		end
	end

	local image = React.useMemo(function()
		return joinBinding:map(mapLevelToIcon(props.iconStyle, showConnectingShimmer)) -- inferred equivalent call
	end, { props.iconStyle, showConnectingShimmer })

	local selectionImageObject = useSelectionCursor(CursorKind.RoundedRectNoInset)

	return Roact.createElement("ImageButton", {
		Size = props.size or udim,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = image,
		ImageTransparency = imageTransparency,
		Selectable = selectable,
		SelectionImageObject = selectionImageObject,
		Visible = visible,
		[Roact.Event.Activated] = props.onClicked,
	}, {
		ShimmerGradient = if showConnectingShimmer
			then Roact.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0.6, 0.6, 0.6)),
					ColorSequenceKeypoint.new(0.5, Color3.new(0.8, 0.8, 0.8)),
					ColorSequenceKeypoint.new(1, Color3.new(0.6, 0.6, 0.6)),
				}),
				Enabled = enabled,
				Rotation = -45,
				Offset = Vector2.new(-1, 0),
				[Roact.Ref] = ref,
			})
			else nil,
	})
end

return VoiceIndicator