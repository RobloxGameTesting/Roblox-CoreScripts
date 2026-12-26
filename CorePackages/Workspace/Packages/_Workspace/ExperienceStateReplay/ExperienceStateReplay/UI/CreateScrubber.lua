local parent = script.Parent
local SecondsToTimeStr = require(parent.SecondsToTimeStr)

local CreateScrubber = {}

function CreateScrubber.createScrubber(self)
	self.ScrubberLoadProgress = Instance.new("Frame")
	self.ScrubberLoadProgress.Name = "ScrubberLoadProgress"
	self.ScrubberLoadProgress.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
	self.ScrubberLoadProgress.BackgroundTransparency = 0.5
	self.ScrubberLoadProgress.BorderSizePixel = 0
	self.ScrubberLoadProgress.AnchorPoint = Vector2.new(0, 0)
	self.ScrubberLoadProgress.Position = UDim2.new(0, 0, 0, 0)
	self.ScrubberLoadProgress.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.ScrubberLoadProgress.Size = UDim2.new(0, 0, 1, 0)
	self.ScrubberLoadProgress.Parent = self.ScrubberControlBar

	self.ScrubberPlayProgress = Instance.new("Frame")
	self.ScrubberPlayProgress.Name = "ScrubberPlayProgress"
	self.ScrubberPlayProgress.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	self.ScrubberPlayProgress.BorderSizePixel = 0
	self.ScrubberPlayProgress.AnchorPoint = Vector2.new(0, 0)
	self.ScrubberPlayProgress.Position = UDim2.new(0, 0, 0, 0)
	self.ScrubberPlayProgress.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.ScrubberPlayProgress.Size = UDim2.new(0, 0, 1, 0)
	self.ScrubberPlayProgress.Parent = self.ScrubberLoadProgress

	self.ScrubberButton = Instance.new("TextButton")
	self.ScrubberButton.Name = "ScrubberButton"
	self.ScrubberButton.Text = ""
	self.ScrubberButton.BackgroundTransparency = 1
	self.ScrubberButton.BorderSizePixel = 0
	self.ScrubberButton.AnchorPoint = Vector2.new(0, 0)
	self.ScrubberButton.Position = UDim2.new(0, 0, 0, 0)
	self.ScrubberButton.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.ScrubberButton.Size = UDim2.new(1, 0, 1, 0)
	self.ScrubberButton.Parent = self.ScrubberControlBar

	self.ScrubberTimeLabel = Instance.new("TextLabel")
	self.ScrubberTimeLabel.Name = "ScrubberTimeLabel"
	self.ScrubberTimeLabel.Font = Enum.Font.SourceSans
	self.ScrubberTimeLabel.TextXAlignment = Enum.TextXAlignment.Center
	self.ScrubberTimeLabel.TextYAlignment = Enum.TextYAlignment.Center
	self.ScrubberTimeLabel.Size = UDim2.new(0.15, 0, 1.3, 0)
	self.ScrubberTimeLabel.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.ScrubberTimeLabel.AnchorPoint = Vector2.new(0.5, 1)
	self.ScrubberTimeLabel.Position = UDim2.new(0, 0, 0, 0)
	self.ScrubberTimeLabel.BorderSizePixel = 0
	self.ScrubberTimeLabel.BackgroundColor3 = self.defaultBackgroundColor3
	self.ScrubberTimeLabel.BackgroundTransparency = self.defaultBackgroundTransparency
	self.ScrubberTimeLabel.Text = SecondsToTimeStr.convertSecondsToTimeStr(0)
	self.ScrubberTimeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	self.ScrubberTimeLabel.TextScaled = true
	self.ScrubberTimeLabel.Parent = self.ScrubberControlBar
	self.ScrubberTimeLabel.Visible = false

	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingBottom = UDim.new(0.05, 0)
	uiPadding.Parent = self.ScrubberTimeLabel

	local scrubberControlBar = self.ScrubberControlBar
	if not scrubberControlBar then
		warn("No ScrubberControlBar found")
		return
	end

	local function fn(x: number)
		local scrubberTimeLabel = self.ScrubberTimeLabel
		if not scrubberTimeLabel then
			warn("No ScrubberTimeLabel found")
			return
		end
		scrubberTimeLabel.Position = UDim2.new(0, x - scrubberControlBar.AbsolutePosition.X, 0, 0)
		local x2 = scrubberControlBar.AbsolutePosition.X
		local x3 = x2 + scrubberControlBar.AbsoluteSize.X
		local ratio = (x - x2) / (x3 - x2)
		local product = ratio * self.overallLengthSeconds

		self.ScrubberTimeLabel.Text = SecondsToTimeStr.convertSecondsToTimeStr(product)
		if ratio > 0.75 then
			self.ScrubberTimeLabel.AnchorPoint = Vector2.new(1, 1)
		else
			self.ScrubberTimeLabel.AnchorPoint = Vector2.new(0.5, 1)
		end
	end

	scrubberControlBar.MouseEnter:Connect(function(x: number)
		self.ScrubberTimeLabel.Visible = true
		fn(x)
	end)
	scrubberControlBar.MouseMoved:Connect(function(x: number)
		fn(x)
	end)
	scrubberControlBar.MouseLeave:Connect(function()
		self.ScrubberTimeLabel.Visible = false
	end)
end

return CreateScrubber