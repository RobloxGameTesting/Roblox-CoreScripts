local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local Settings = Modules:WaitForChild("Settings")
local AvatarContextMenu = Modules:WaitForChild("AvatarContextMenu")
local playerCarousel
local bindableEvent = Instance.new("BindableEvent")

require(AvatarContextMenu:WaitForChild("ContextMenuUtil"))
require(Settings:WaitForChild("Utility"))

local class = {}
class.__index = class

function class:CreateContextMenuHolder(_)
	local avatarContextMenu = Instance.new("Frame")
	avatarContextMenu.Name = "AvatarContextMenu"
	avatarContextMenu.Position = UDim2.new(0, 0, 0, 0)
	avatarContextMenu.Size = UDim2.new(1, 0, 1, 0)
	avatarContextMenu.BackgroundTransparency = 1
	avatarContextMenu.Parent = RobloxGui
	avatarContextMenu.AutoLocalize = false
	return avatarContextMenu
end

function class:CreateLeaveMenuButton(parent, data)
	local function closeMenu()
		self.CloseMenuFunc()
	end
	local closeMenuButton = Instance.new("ImageButton")
	closeMenuButton.Name = "CloseMenuButton"
	closeMenuButton.BackgroundTransparency = 1
	closeMenuButton.AnchorPoint = Vector2.new(1, 0)
	closeMenuButton.Position = UDim2.new(1, -10, 0, 10)
	closeMenuButton.Size = UDim2.new(0.05, 0, 0.1, 0)
	closeMenuButton.Image = data.LeaveMenuImage
	closeMenuButton.Selectable = false
	closeMenuButton.Activated:Connect(closeMenu)

	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectType = Enum.AspectType.FitWithinMaxSize
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = closeMenuButton

	closeMenuButton.Parent = parent

	return closeMenuButton
end

local function listenToViewportChange(callback) -- 1 equivalent call inferred from this helper
	if callback == nil then return end

	local viewportSizeChangedConnection

	local function updateCamera() -- 1 equivalent call inferred from this helper
		local currentCamera = workspace.CurrentCamera
		if viewportSizeChangedConnection then
			viewportSizeChangedConnection:Disconnect()
		end
		viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(callback)
		callback()
	end

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateCamera)
	updateCamera() -- inferred equivalent call
end

function class:CreateMenuFrame(props)
	local contextMenuHolder = self:CreateContextMenuHolder()

	local menu = Instance.new("ImageButton")
	menu.Name = "Menu"
	menu.AnchorPoint = props.AnchorPoint
	menu.Size = props.Size
	menu.Position = props.OnScreenPosition
	menu.BackgroundTransparency = props.BackgroundTransparency
	menu.BackgroundColor3 = props.BackgroundColor
	menu.Image = props.BackgroundImage
	menu.ScaleType = props.BackgroundImageScaleType
	menu.SliceCenter = props.BackgroundImageSliceCenter
	menu.AutoButtonColor = false
	menu.BorderSizePixel = 0
	menu.Selectable = false
	menu.Visible = false
	menu.Active = true
	menu.ClipsDescendants = true
	menu.Modal = true

	GuiService:AddSelectionParent("AvatarContextMenuGroup", menu)

	local menuAspectRatio = Instance.new("UIAspectRatioConstraint")
	menuAspectRatio.AspectType = Enum.AspectType.ScaleWithParentSize
	menuAspectRatio.DominantAxis = Enum.DominantAxis.Height
	menuAspectRatio.Name = "MenuAspectRatio"
	menuAspectRatio.AspectRatio = props.AspectRatio
	menuAspectRatio.Parent = menu

	local function updateAspectRatioForViewport() -- 1 equivalent call inferred from this helper
		local viewportSize = workspace.CurrentCamera.ViewportSize
		if viewportSize.x < viewportSize.y then
			menuAspectRatio.DominantAxis = Enum.DominantAxis.Width
		else
			menuAspectRatio.DominantAxis = Enum.DominantAxis.Height
		end
	end

	if updateAspectRatioForViewport ~= nil then
		local connection = listenToViewportChange(nil) -- inferred equivalent call
		local function updateCamera()
			local currentCamera = workspace.CurrentCamera
			if connection then
				connection:Disconnect()
			end
			connection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAspectRatioForViewport)
			updateAspectRatioForViewport()
		end

		workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateCamera)
		local currentCamera = workspace.CurrentCamera
		if connection then
			connection:Disconnect()
		end
		connection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateAspectRatioForViewport)
		updateAspectRatioForViewport() -- inferred equivalent call
	end

	local menuSizeConstraint = Instance.new("UISizeConstraint")
	menuSizeConstraint.Name = "MenuSizeConstraint"
	menuSizeConstraint.MaxSize = props.MaxSize
	menuSizeConstraint.MinSize = props.MinSize
	menuSizeConstraint.Parent = menu

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, 0, 1, 0)
	content.BackgroundTransparency = 1
	content.Parent = menu

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = content

	local contextActionList = Instance.new("ScrollingFrame")
	contextActionList.Name = "ContextActionList"
	contextActionList.AnchorPoint = Vector2.new(0.5, 1)
	contextActionList.BackgroundColor3 = props.ButtonFrameColor
	contextActionList.BackgroundTransparency = props.ButtonFrameTransparency
	contextActionList.BorderSizePixel = 0
	contextActionList.LayoutOrder = 2
	contextActionList.Size = UDim2.new(1, -12, 0.54, 0)
	contextActionList.CanvasSize = UDim2.new(0, 0, 0, 208)
	contextActionList.ScrollBarThickness = 4
	contextActionList.Selectable = false
	contextActionList.Parent = content

	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout2.VerticalAlignment = Enum.VerticalAlignment.Top

	uiListLayout2:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		contextActionList.CanvasSize = UDim2.new(0, 0, 0, uiListLayout2.AbsoluteContentSize.Y)
	end)

	uiListLayout2.Parent = contextActionList

	local nameTag = Instance.new("TextButton")
	nameTag.Name = "NameTag"
	nameTag.AnchorPoint = Vector2.new(0.5, 1)
	nameTag.BackgroundColor3 = props.NameTagColor
	nameTag.AutoButtonColor = false
	nameTag.BorderSizePixel = 0
	nameTag.LayoutOrder = 1
	nameTag.Size = UDim2.new(1, -12, 0.16, 0)
	nameTag.Font = props.Font
	nameTag.TextColor3 = props.TextColor
	nameTag.TextSize = 24 * props.TextScale
	nameTag.Text = ""
	nameTag.TextXAlignment = Enum.TextXAlignment.Center
	nameTag.TextYAlignment = Enum.TextYAlignment.Center
	nameTag.Selectable = false
	nameTag.Parent = content

	local underline = Instance.new("Frame")
	underline.Name = "Underline"
	underline.BackgroundColor3 = props.NameUnderlineColor
	underline.AnchorPoint = Vector2.new(0, 1)
	underline.BorderSizePixel = 0
	underline.Position = UDim2.new(0, 0, 1, 0)
	underline.Size = UDim2.new(1, 0, 0, 2)
	underline.Parent = nameTag

	self:CreateLeaveMenuButton(menu, props)

	menu.Parent = contextMenuHolder
	self.ContextMenuFrame = menu

	return menu
end

function class:UpdateGuiTheme(props)
	self.ContextMenuFrame.Size = props.Size
	self.ContextMenuFrame.AnchorPoint = props.AnchorPoint

	self.ContextMenuFrame.BackgroundTransparency = props.BackgroundTransparency
	self.ContextMenuFrame.BackgroundColor3 = props.BackgroundColor
	self.ContextMenuFrame.Image = props.BackgroundImage
	self.ContextMenuFrame.ScaleType = props.BackgroundImageScaleType
	self.ContextMenuFrame.SliceCenter = props.BackgroundImageSliceCenter

	self.ContextMenuFrame.CloseMenuButton.Image = props.LeaveMenuImage

	self.ContextMenuFrame.MenuSizeConstraint.MaxSize = props.MaxSize
	self.ContextMenuFrame.MenuSizeConstraint.MinSize = props.MinSize

	self.ContextMenuFrame.MenuAspectRatio.AspectRatio = props.AspectRatio

	local content = self.ContextMenuFrame.Content
	content.ContextActionList.BackgroundColor3 = props.ButtonFrameColor
	content.ContextActionList.BackgroundTransparency = props.ButtonFrameTransparency

	content.NameTag.BackgroundColor3 = props.NameTagColor
	content.NameTag.Font = props.Font
	content.NameTag.TextColor3 = props.TextColor
	content.NameTag.TextSize = 24 * props.TextScale

	content.NameTag.Underline.BackgroundColor3 = props.NameUnderlineColor

	if playerCarousel then
		playerCarousel:UpdateGuiTheme(props)
	end
end

function class:BuildPlayerCarousel(list, p)
	if not playerCarousel then
		local PlayerCarousel = require(AvatarContextMenu.PlayerCarousel)
		playerCarousel = PlayerCarousel.new(p)
		playerCarousel.rbxGui.Parent = self.ContextMenuFrame.Content
	end

	playerCarousel:ClearPlayerEntries()

	if self.PlayerChangedConnection then
		self.PlayerChangedConnection:Disconnect()
	end
	self.PlayerChangedConnection = playerCarousel.PlayerChanged:Connect(function(p)
		if p then
			self.ContextMenuFrame.Content.NameTag.Text = p.Name
		else
			self.ContextMenuFrame.Content.NameTag.Text = ""
		end
		bindableEvent:Fire(p)
	end)

	for i = 1, #list do
		playerCarousel:CreatePlayerEntry(list[i][1], list[i][2])
	end
	playerCarousel:FadeTowardsEdges()
	playerCarousel:AddCarouselDivider()
end

function class:RemovePlayerEntry(player)
	if not playerCarousel then return end

	playerCarousel:RemovePlayerEntry(player)
end

function class:GetBottomScreenPaddingConstant(): number
	return 0.02
end

function class:SetCloseMenuFunc(closeMenuFunc)
	self.CloseMenuFunc = closeMenuFunc
end

function class:SwitchToPlayerEntry(player, p)
	if not playerCarousel then return end
	playerCarousel:SwitchToPlayerEntry(player, p)
end

function class:OffsetPlayerEntry(player)
	if not playerCarousel then return end
	playerCarousel:OffsetPlayerEntry(player)
end

function class:GetSelectedPlayer()
	if not playerCarousel then return nil end
	return playerCarousel:GetSelectedPlayer()
end

function class.new()
	local self = setmetatable({}, class)

	self.CloseMenuFunc = nil

	self.ContextMenuFrame = nil
	self.LastSetPlayerIcon = nil

	self.PlayerChangedConnection = nil

	self.SelectedPlayerChanged = bindableEvent.Event

	return self
end

return class.new()