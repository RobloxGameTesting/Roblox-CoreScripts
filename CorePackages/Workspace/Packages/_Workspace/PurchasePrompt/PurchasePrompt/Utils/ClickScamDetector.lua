local UserInputService = game:GetService("UserInputService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Cryo = PurchasePromptDeps.Cryo

local ClickScamDetector = {}
ClickScamDetector.__index = ClickScamDetector

function ClickScamDetector.new(options)
	options = Cryo.Dictionary.join(
		{
			clickSpeedThreshold = 3,
			clickTimeWindow = 1,
			initialDelay = 1,
			buttonInput = nil,
		},
		options or {}
	)

	local self = {
		_inputConnection = nil,
		_clickCount = 0,

		_startTime = tick(),
		_options = options,
	}

	setmetatable(self, ClickScamDetector)

	self._inputConnection = UserInputService.InputBegan:Connect(function(input)
		self:_onInput(input)
	end)

	return self
end

function ClickScamDetector:_onInput(input)
	local userInputType = input.UserInputType

	local flag = self._options.buttonInput ~= nil and input.KeyCode == self._options.buttonInput

	local isMouseButton1 = userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch

	if flag or isMouseButton1 then
		self._clickCount += 1

		delay(self._options.clickTimeWindow, function()
			self._clickCount -= 1
		end)
	end
end

function ClickScamDetector:isClickValid(): boolean
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
		return false
	end

	if tick() - self._startTime < self._options.initialDelay then
		return false
	end

	return self._clickCount / self._options.clickTimeWindow < self._options.clickSpeedThreshold
end

function ClickScamDetector:destroy()
	self._inputConnection:Disconnect()
end

return ClickScamDetector