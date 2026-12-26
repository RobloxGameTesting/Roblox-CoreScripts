local CorePackages = game:GetService("CorePackages")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local UIBlox = require(CorePackages.Packages.UIBlox)
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local logger = require(RobloxGui.Modules.VoiceChat.Logger)(script.Name)

local Roact = require(CorePackages.Packages.Roact)
local ReactIs = require(CorePackages.Packages.ReactIs)

local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)

local Constants = require(RobloxGui.Modules.VoiceChat.Constants)
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local VoiceIndicator = Roact.PureComponent:extend("VoiceIndicator")

VoiceIndicator.validateProps = t.strictInterface({
	onClicked = t.optional(t.callback),
	userId = t.string,
	hideOnError = t.optional(t.boolean),
	size = t.optional(t.UDim2),
	iconStyle = t.optional(
		t.union(t.literal("MicDark"), t.literal("MicLight"), t.literal("SpeakerDark"), t.literal("SpeakerLight"))
	),
	iconTransparency = t.optional(t.union(t.number, t.table)),

	voiceState = t.string,
})

VoiceIndicator.defaultProps = {}

function VoiceIndicator:getIcon(p)
	return "rbxasset://textures/ui/VoiceChat/" .. p .. ".png"
end

function VoiceIndicator:init()
	self.level, self.updateLevel = Roact.createBinding(0)
	self.voiceState, self.updateVoiceState = Roact.createBinding(self.props.voiceState)

	self.renderStepName = HttpService:GenerateGUID()
	RunService:BindToRenderStep(self.renderStepName, 1, function()
		self.updateLevel(math.random())
	end)

	self.levelIcon = Roact.joinBindings({ self.voiceState, self.level }):map(function(list)
		local item = list[1]
		local item2 = list[2]

		if item == Constants.VOICE_STATE.MUTED or item == Constants.VOICE_STATE.LOCAL_MUTED then
			return default:GetIcon("Muted", self.props.iconStyle)
		elseif item == Constants.VOICE_STATE.CONNECTING then
			return default:GetIcon("Connecting", self.props.iconStyle)
		elseif item == Constants.VOICE_STATE.INACTIVE then
			return default:GetIcon("Unmuted0", self.props.iconStyle)
		elseif item == Constants.VOICE_STATE.TALKING then
			local v = math.floor(item2 * 5 + 0.5) * 20
			return default:GetIcon("Unmuted" .. tostring(v), self.props.iconStyle)
		end
		return default:GetIcon("Error", self.props.iconStyle)
	end)
end

function VoiceIndicator:renderWithSelectionCursor(callback)
	local flag = self.props.voiceState == Constants.VOICE_STATE.ERROR
		or self.props.voiceState == Constants.VOICE_STATE.HIDDEN
	if self.props.hideOnError and (not self.props.voiceState or flag) then
		return nil
	end

	local imageTransparency = if self.props.voiceState == Constants.VOICE_STATE.LOCAL_MUTED then 0.5 else 0

	if self.props.iconTransparency then
		local imageTransparency2 = imageTransparency
		if ReactIs.isBinding(self.props.iconTransparency) then
			imageTransparency = self.props.iconTransparency:map(function(value)
				return 1 - (1 - value) * (1 - imageTransparency2)
			end)
		else
			imageTransparency = 1 - (1 - self.props.iconTransparency) * (1 - imageTransparency2)
		end
	end

	return Roact.createElement("ImageButton", {
		Size = self.props.size or UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = self.levelIcon,
		ImageTransparency = imageTransparency,
		SelectionImageObject = callback(CursorKind.RoundedRectNoInset),
		[Roact.Event.Activated] = self.props.onClicked,
	})
end

function VoiceIndicator:render()
	return withSelectionCursorProvider(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function VoiceIndicator:didUpdate(p, _)
	logger:trace(
		"Voice state updated to {} for ...{}",
		self.props.voiceState,
		string.sub(tostring(self.props.userId), -4)
	)
	if p.voiceState ~= self.props.voiceState then
		self.updateVoiceState(self.props.voiceState)
	end
end

function VoiceIndicator:willUnmount()
	pcall(function()
		RunService:UnbindFromRenderStep(self.renderStepName)
	end)
end

local function mapStateToProps(props, p)
	return { voiceState = props.voiceState[p.userId] }
end

return RoactRodux.connect(mapStateToProps)(VoiceIndicator)