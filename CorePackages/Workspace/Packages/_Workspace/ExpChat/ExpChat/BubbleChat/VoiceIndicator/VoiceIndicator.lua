local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local UIBlox = require(parent.UIBlox)
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local BubbleChat = script:FindFirstAncestor("BubbleChat")
local getVoiceIndicatorIcon = require(BubbleChat.Helpers.getVoiceIndicatorIcon)

local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagExpChatUseVoiceParticipantsStore = SharedFlags.GetFFlagExpChatUseVoiceParticipantsStore

local VoiceIndicator = Roact.PureComponent:extend("VoiceIndicator")

VoiceIndicator.defaultProps = {}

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

		return getVoiceIndicatorIcon(self.props.getIcon, item, item2, self.props.iconStyle)
	end)

	function self.onClicked()
		if self.props.onClicked and self.props.userId then
			self.props.onClicked(self.props.userId)
		end
	end
end

function VoiceIndicator:renderWithSelectionCursor(callback)
	local isError = self.props.voiceState == "Error" or self.props.voiceState == "Hidden"
	if self.props.hideOnError and (not self.props.voiceState or isError) then
		return nil
	end

	local imageTransparency = if self.props.voiceState == "LOCAL_MUTED" then 0.5 else 0

	if self.props.iconTransparency then
		local imageTransparency2 = imageTransparency
		if type(self.props.iconTransparency) ~= "number" then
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
		[Roact.Event.Activated] = self.onClicked,
	})
end

function VoiceIndicator:render()
	return withSelectionCursorProvider(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function VoiceIndicator:didUpdate(p, _)
	result:trace(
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
	return { voiceState = props.Voice.participants[p.userId] }
end

if GetFFlagExpChatUseVoiceParticipantsStore() then
	return VoiceIndicator
end
return RoactRodux.connect(mapStateToProps)(VoiceIndicator)