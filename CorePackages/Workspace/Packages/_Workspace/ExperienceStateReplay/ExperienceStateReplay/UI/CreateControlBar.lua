local CreateControlBar = {}

function CreateControlBar.createControlBar(self)
	self.ControlBarContainer = Instance.new("Frame")
	self.ControlBarContainer.Name = "ControlBarContainer"
	self.ControlBarContainer.BackgroundTransparency = 1
	self.ControlBarContainer.BorderSizePixel = 0
	self.ControlBarContainer.AnchorPoint = Vector2.new(0, 1)
	self.ControlBarContainerVisiblePosition = UDim2.new(0, 0, 1, 0)
	self.ControlBarContainerNonVisiblePosition = UDim2.new(0, 0, 1.2, 0)
	self.ControlBarContainer.Position = self.ControlBarContainerVisiblePosition
	self.maxControlBarHeight = 45
	self.ControlBarContainer.Size = UDim2.new(1, 0, 0, self.maxControlBarHeight)
	self.ControlBarContainer.Parent = self.screenGui

	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 30
	uiAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
	uiAspectRatioConstraint.Parent = self.ControlBarContainer

	self.defaultBackgroundColor3 = Color3.fromRGB(20, 20, 20)
	self.defaultBackgroundTransparency = 0.15
	self.defaultButtonsTimeControlBarXSize = 0.275
	self.defaultHelpBarXSize = 0.025
	self.defaultScrubberControlBarXSize = 1 - self.defaultButtonsTimeControlBarXSize - self.defaultHelpBarXSize

	self.ButtonsTimeControlBar = Instance.new("Frame")
	self.ButtonsTimeControlBar.Name = "ButtonsTimeControlBar"
	self.ButtonsTimeControlBar.BackgroundColor3 = self.defaultBackgroundColor3
	self.ButtonsTimeControlBar.BackgroundTransparency = self.defaultBackgroundTransparency
	self.ButtonsTimeControlBar.BorderSizePixel = 0
	self.ButtonsTimeControlBar.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.ButtonsTimeControlBar.Size = UDim2.new(self.defaultButtonsTimeControlBarXSize, 0, 1, 0)
	self.ButtonsTimeControlBar.Parent = self.ControlBarContainer

	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0.02, 0)
	uiPadding.Parent = self.ButtonsTimeControlBar

	self.ScrubberControlBar = Instance.new("Frame")
	self.ScrubberControlBar.Name = "ScrubberControlBar"
	self.ScrubberControlBar.BackgroundColor3 = Color3.fromRGB(53, 53, 53)
	self.ScrubberControlBar.BackgroundTransparency = 0.5
	self.ScrubberControlBar.BorderSizePixel = 0
	self.ScrubberControlBar.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.ScrubberControlBar.Size = UDim2.new(self.defaultScrubberControlBarXSize, 0, 1, 0)
	self.ScrubberControlBar.Parent = self.ControlBarContainer

	local uiFlexItem = Instance.new("UIFlexItem")
	uiFlexItem.FlexMode = Enum.UIFlexMode.Fill
	uiFlexItem.Parent = self.ScrubberControlBar

	self.HelpBar = Instance.new("Frame")
	self.HelpBar.Name = "HelpBar"
	self.HelpBar.BackgroundColor3 = self.defaultBackgroundColor3
	self.HelpBar.BackgroundTransparency = self.defaultBackgroundTransparency
	self.HelpBar.BorderSizePixel = 0
	self.HelpBar.SizeConstraint = Enum.SizeConstraint.RelativeXY
	self.HelpBar.Size = UDim2.new(self.defaultHelpBarXSize, 0, 1, 0)
	self.HelpBar.Parent = self.ControlBarContainer

	self.maxViewportScalingWidth = self.maxControlBarHeight * uiAspectRatioConstraint.AspectRatio

	local function setupControlBarScaling()
		self.firstThresholdCheck = true
		self.lastCheckAboveThreshold = false
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			warn("No current camera found in workspace")
			return
		end
		currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			local x = currentCamera.ViewportSize.X
			if x > self.maxViewportScalingWidth then
				if not self.firstBoundaryCheck and self.lastCheckAboveThreshold then
					return
				end
				self.lastCheckAboveThreshold = true

				uiAspectRatioConstraint.Parent = nil

				local offset = self.ButtonsTimeControlBar.AbsoluteSize.X * uiPadding.PaddingLeft.Scale
					+ uiPadding.PaddingLeft.Offset
				uiPadding.PaddingLeft = UDim.new(0, offset)

				self.ButtonsTimeControlBar.Size = UDim2.new(0, self.ButtonsTimeControlBar.AbsoluteSize.X, 1, 0)
				self.HelpBar.Size = UDim2.new(0, self.HelpBar.AbsoluteSize.X, 1, 0)
			else
				if not self.firstBoundaryCheck and not self.lastCheckAboveThreshold then
					return
				end
				self.lastCheckAboveThreshold = false

				uiAspectRatioConstraint.Parent = self.ControlBarContainer
				uiPadding.PaddingLeft = UDim.new(0.02, 0)

				self.ButtonsTimeControlBar.Size = UDim2.new(self.defaultButtonsTimeControlBarXSize, 0, 1, 0)
				self.HelpBar.Size = UDim2.new(self.defaultHelpBarXSize, 0, 1, 0)
			end
			self.firstBoundaryCheck = false
		end)
	end
	setupControlBarScaling()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(setupControlBarScaling)

	function self.createUIListLayout(parent, offset: number)
		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.Padding = UDim.new(0, offset)
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Parent = parent
		return uiListLayout
	end
	self.createUIListLayout(self.ControlBarContainer, 0)
	self.createUIListLayout(self.ButtonsTimeControlBar, 7.5)
end

return CreateControlBar