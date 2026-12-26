local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)

local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local VoiceChat = require(CorePackages.Workspace.Packages.VoiceChat)

local useParticipant = CrossExperienceVoice.Hooks.useParticipant
local useIsVoiceConnected = CrossExperienceVoice.Hooks.useIsVoiceConnected
local useIsActiveParticipant = CrossExperienceVoice.Hooks.useIsActiveParticipant
local useIsParticipantMuted = CrossExperienceVoice.Hooks.useIsParticipantMuted

local parent = script.Parent.Parent.Parent
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local Flags = require(parent.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local defineFastInt = game:DefineFastInt("PartyMicVoiceIndicatorFrameBuffer", 3)

local function getLoadingIndicatorIcon(
	participant,
	flag: boolean,
	isVoiceConnected: boolean,
	current: boolean?,
	state: number?
)
	if not isVoiceConnected or not participant or flag then
		return VoiceChat.Utils.GetIcon("Muted", "MicLight")
	end
	if current then
		return VoiceChat.Utils.GetIcon("Unmuted", "MicLight", state)
	end
	return VoiceChat.Utils.GetIcon("Unmuted0", "MicLight")
end

function PartyMicIcon(props)
	local userId = Players and Players.LocalPlayer and Players.LocalPlayer.UserId or -1
	local isVoiceConnected = useIsVoiceConnected()
	local participant = useParticipant(userId)
	local current = useIsActiveParticipant(userId)
	local ref = React.useRef(current)
	local flag = useIsParticipantMuted(userId) == true
	local ref2 = React.useRef(0)
	local state, setState = React.useState(0)
	local name = React.useMemo(function()
		return HttpService:GenerateGUID()
	end, {})

	local ICON_SIZE
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		ICON_SIZE = UnibarStyle.use().ICON_SIZE
	else
		ICON_SIZE = 36
	end

	React.useEffect(function()
		if participant then
			props.isLocalPlayerMutedSignal:fire(participant.isMuted)
		end
	end, { participant })

	React.useEffect(function()
		props.isVoiceConnectedSignal:fire(isVoiceConnected)
	end, { isVoiceConnected })

	local callback = React.useCallback(function()
		if ref.current then
			if ref2.current > defineFastInt then
				setState(math.random())
				ref2.current = 0
			else
				ref2.current += 1
			end
		end
	end, {})

	React.useEffect(function()
		ref.current = current
	end, { current })

	React.useEffect(function()
		RunService:BindToRenderStep(name, 1, callback)

		return function()
			RunService:UnbindFromRenderStep(name)
		end
	end, {})

	local loadingIndicatorIcon = React.useMemo(function()
		return getLoadingIndicatorIcon(participant, flag, isVoiceConnected, current, state)
	end, { participant, flag, isVoiceConnected, current, state })

	return React.createElement("Frame", {
		Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Icon = React.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE),
			BackgroundTransparency = 1,
			Image = loadingIndicatorIcon,
		}, {
			React.createElement("UICorner", {
				Name = "Corner",
				CornerRadius = UDim.new(1, 0),
			}),
		}),
	})
end

return PartyMicIcon