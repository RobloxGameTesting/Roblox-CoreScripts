local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")

local DragBar = require(VrSpatialUi.DragBar)
local Constants = require(VrSpatialUi.Constants)
local CoreGui = game:GetService("CoreGui")

return function(data)
	local part = Instance.new("Part")
	if data.dragBarPartSize then
		part.Size = Vector3.new(data.dragBarPartSize.X, data.dragBarPartSize.Y, 0.00001)
	else
		part.Size = Vector3.new(0.6, 0.12, 0.00001)
	end

	part.Name = data.name .. "_DragBar"
	part.Color = Color3.new(1, 1, 1)
	part.Parent = workspace.CurrentCamera
	part.Anchored = true
	part.CanTouch = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.Glass
	part.Transparency = 1

	local dragDetector = Instance.new("DragDetector")
	dragDetector.Enabled = true
	dragDetector.Parent = part
	dragDetector.DragStyle = Enum.DragDetectorDragStyle.BestForDevice

	local dragBarSurfaceGui = Instance.new("SurfaceGui")
	dragBarSurfaceGui.Parent = CoreGui
	dragBarSurfaceGui.Name = "dragBar_SurfaceGui"
	dragBarSurfaceGui.Enabled = true
	dragBarSurfaceGui.CanvasSize = Vector2.new(part.Size.X, part.Size.Y) * Constants.VR_PANEL_RESOLUTION_MULTIPLIER
	dragBarSurfaceGui.AlwaysOnTop = true
	dragBarSurfaceGui.Shape = Enum.SurfaceGuiShape.Flat
	dragBarSurfaceGui.HorizontalCurvature = 0
	dragBarSurfaceGui.Active = true
	dragBarSurfaceGui.Adornee = part
	dragBarSurfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	dragBarSurfaceGui.LightInfluence = 0
	dragBarSurfaceGui.ZOffset = 0
	dragBarSurfaceGui.Face = Enum.NormalId.Back

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Image = "rbxasset://textures/ui/InGameMenu/DragBar_Bright.png"
	imageLabel.Parent = dragBarSurfaceGui
	imageLabel.BackgroundTransparency = 1
	imageLabel.BackgroundColor3 = Color3.new(1, 1, 1)
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	imageLabel.Size = UDim2.new(0.5, 0, 0.25, 0)
	imageLabel.ImageColor3 = Color3.new(1, 1, 1)

	dragDetector.RunLocally = true
	if data.dragFunction then
		dragDetector.DragContinue:Connect(data.dragFunction)
	end
	if data.dragStartFunction then
		dragDetector.DragStart:Connect(data.dragStartFunction)
	end
	if data.dragEndFunction then
		dragDetector.DragEnd:Connect(data.dragEndFunction)
	end
	local dragBar = DragBar.new(part, imageLabel)
	return dragBar
end