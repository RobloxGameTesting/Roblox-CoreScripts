local CreateLoadingOverlay = {}

function CreateLoadingOverlay.createLoadingOverlay(self)
	self.LoadingOverlay = Instance.new("Frame")
	self.LoadingOverlay.Name = "LoadingOverlay"
	self.LoadingOverlay.BackgroundColor3 = self.defaultBackgroundColor3
	self.LoadingOverlay.BackgroundTransparency = self.defaultBackgroundTransparency
	self.LoadingOverlay.AnchorPoint = Vector2.new(0.5, 0.5)
	self.LoadingOverlay.Position = UDim2.new(0.5, 0, 0.5, 0)
	self.LoadingOverlay.BorderSizePixel = 0
	self.LoadingOverlay.Size = UDim2.new(0.5, 0, 0.5, 0)
	self.LoadingOverlay.Visible = false
	self.LoadingOverlay.Parent = self.screenGui

	self.LoadingLabel = Instance.new("TextLabel")
	self.LoadingLabel.Name = "LoadingLabel"
	self.LoadingLabel.Font = Enum.Font.SourceSans
	self.LoadingLabel.TextXAlignment = Enum.TextXAlignment.Center
	self.LoadingLabel.TextYAlignment = Enum.TextYAlignment.Center
	self.LoadingLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	self.LoadingLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	self.LoadingLabel.Size = UDim2.new(1, 0, 1, 0)
	self.LoadingLabel.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.LoadingLabel.BackgroundTransparency = 1
	self.LoadingLabel.Text = "Loading"
	self.LoadingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	self.LoadingLabel.TextScaled = true
	self.LoadingLabel.Parent = self.LoadingOverlay
end

return CreateLoadingOverlay