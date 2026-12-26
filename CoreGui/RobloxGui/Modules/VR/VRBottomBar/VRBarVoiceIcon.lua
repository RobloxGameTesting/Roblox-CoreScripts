local CorePackages = game:GetService("CorePackages")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)

local useVoiceState = require(RobloxGui.Modules.VoiceChat.Hooks.useVoiceState)
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local udim = UDim2.fromOffset(36, 36)

local function useJoinBinding(p) -- 1 equivalent call inferred from this helper
	return React.useMemo(function()
		return Roact.joinBindings(p)
	end, {})
end

local function mapLevelToIcon(iconStyle) -- 1 equivalent call inferred from this helper
	return function(list)
		local item = list[1]
		local item2 = list[2]
		if item == Constants.VOICE_STATE.MUTED or item == Constants.VOICE_STATE.LOCAL_MUTED then
			return default:GetIcon("Muted", iconStyle)
		elseif item == Constants.VOICE_STATE.CONNECTING then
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

local function GenerateGUID(): string
	return HttpService:GenerateGUID()
end

local function VRBarVoiceIcon(data)
	local voiceState = useVoiceState(data.userId, data.disable or false)
	local state, setState = React.useBinding(0)
	local state2, setState2 = React.useBinding(voiceState)
	local joinBinding = useJoinBinding({ state2, state }) -- inferred equivalent call
	local current = React.useRef(GenerateGUID()).current or ""
	setState2(voiceState)

	local flag = voiceState == Constants.VOICE_STATE.TALKING

	React.useEffect(function()
		if flag then
			RunService:BindToRenderStep(current, 1, function()
				setState(math.random())
			end)
		end
		return function()
			if flag then
				RunService:UnbindFromRenderStep(current)
			end
		end
	end, { flag })

	local image = React.useMemo(function()
		return joinBinding:map(mapLevelToIcon(data.iconStyle)) -- inferred equivalent call
	end, { data.iconStyle })

	return Roact.createElement("ImageLabel", {
		BackgroundTransparency = data.BackgroundTransparency or 1,
		Image = image,
		ImageColor3 = data.ImageColor3,
		ImageTransparency = data.ImageTransparency,
		Position = data.Position,
		Size = data.Size or udim,
		[Roact.Children] = data[Roact.Children],
	})
end

return VRBarVoiceIcon