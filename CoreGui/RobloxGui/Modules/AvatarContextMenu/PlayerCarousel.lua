local PlayerCarousel = {}
PlayerCarousel.__index = PlayerCarousel

local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local color = Color3.fromRGB(0, 162, 255)
local black = Color3.fromRGB(0, 0, 0)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local AvatarContextMenu = Modules:WaitForChild("AvatarContextMenu")
local selectedPlayer
local uiPageLayout
local playerChanged
local valuesByKey = {}
local imageButtons = {}

local function getSortedCarouselButtons()
	local dict = {}
	local guiObjects = {}
	for i, guiObject in ipairs(selectedPlayer:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Name ~= "_CarouselDivider" then
			table.insert(guiObjects, guiObject)
			dict[guiObject] = i
		end
	end
	table.sort(guiObjects, function(a, b): boolean
		if a.LayoutOrder == b.LayoutOrder then
			return dict[a] < dict[b]
		end
		return a.LayoutOrder < b.LayoutOrder
	end)
	return guiObjects
end

local function CreateMenuCarousel(p)
	local playerCarousel = Instance.new("Frame")
	playerCarousel.Name = "PlayerCarousel"
	playerCarousel.AnchorPoint = Vector2.new(0.5, 0.5)
	playerCarousel.BackgroundTransparency = 1
	playerCarousel.Position = UDim2.new(0.5, 0, 0.5, 0)
	playerCarousel.Size = UDim2.new(1, 0, 0.28, 0)
	playerCarousel.ClipsDescendants = true

	local innerFrame = Instance.new("Frame")
	innerFrame.Name = "InnerFrame"
	innerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	innerFrame.BackgroundTransparency = 1
	innerFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	innerFrame.Size = UDim2.new(0.8, 0, 1, 0)
	innerFrame.ClipsDescendants = true
	innerFrame.Active = true
	innerFrame.Parent = playerCarousel

	selectedPlayer = Instance.new("Frame")
	selectedPlayer.Name = "SelectedPlayer"
	selectedPlayer.AnchorPoint = Vector2.new(0.5, 0.5)
	selectedPlayer.BackgroundTransparency = 1
	selectedPlayer.Position = UDim2.new(0.5, 0, 0.5, 0)
	selectedPlayer.Size = UDim2.new(0, 100, 1, -10)
	selectedPlayer.Parent = innerFrame

	uiPageLayout = Instance.new("UIPageLayout")
	uiPageLayout.EasingDirection = Enum.EasingDirection.Out
	uiPageLayout.EasingStyle = Enum.EasingStyle.Quad
	uiPageLayout.Padding = UDim.new(0, 5)
	uiPageLayout.TweenTime = 0.25
	uiPageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiPageLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiPageLayout.TouchInputEnabled = false
	uiPageLayout.Circular = true
	uiPageLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = selectedPlayer

	playerChanged = Instance.new("BindableEvent")
	playerChanged.Name = "PlayerChanged"

	local currentPage
	uiPageLayout:GetPropertyChangedSignal("CurrentPage"):Connect(function()
		if uiPageLayout.CurrentPage then
			if uiPageLayout.CurrentPage.Name == "_CarouselDivider" then
				local sortedCarouselButtons = getSortedCarouselButtons()
				if currentPage == sortedCarouselButtons[1] then
					uiPageLayout:Previous()
				else
					uiPageLayout:Next()
				end
			else
				uiPageLayout.CurrentPage.BackgroundColor3 = black
				currentPage = uiPageLayout.CurrentPage
			end
		end
		if GuiService.SelectedCoreObject and GuiService.SelectedCoreObject.Parent == uiPageLayout.Parent then
			GuiService.SelectedCoreObject.BackgroundColor3 = color
		end
		GuiService.SelectedCoreObject = uiPageLayout.CurrentPage
		if uiPageLayout.CurrentPage then
			playerChanged:Fire(valuesByKey[uiPageLayout.CurrentPage])
		end
	end)
	uiPageLayout.Parent = selectedPlayer

	local nextButton = Instance.new("ImageButton")
	nextButton.Name = "NextButton"
	nextButton.Image = p.ScrollRightImage
	nextButton.BackgroundTransparency = 1
	nextButton.AnchorPoint = Vector2.new(1, 0.5)
	nextButton.Position = UDim2.new(1, -5, 0.5, 0)
	nextButton.Size = UDim2.new(0.3, 0, 0.3, 0)
	nextButton.Selectable = false
	nextButton.Parent = playerCarousel

	local uiAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint2.DominantAxis = Enum.DominantAxis.Width
	uiAspectRatioConstraint2.Parent = nextButton

	local prevButton = nextButton:Clone()
	prevButton.Name = "PrevButton"
	if p.ScrollLeftImage ~= "" then
		prevButton.Image = p.ScrollLeftImage
	else
		prevButton.Rotation = 180
	end
	prevButton.AnchorPoint = Vector2.new(0, 0.5)
	prevButton.Position = UDim2.new(0, 5, 0.5, 0)
	prevButton.Selectable = false
	prevButton.Parent = playerCarousel

	local function moveChangePage(flag) -- 2 equivalent calls inferred from this helper
		if flag then
			uiPageLayout:Next()
		else
			uiPageLayout:Previous()
		end
	end

	nextButton.MouseButton1Click:Connect(function()
		moveChangePage(true) -- inferred equivalent call
	end)
	prevButton.MouseButton1Click:Connect(function()
		moveChangePage(false) -- inferred equivalent call
	end)

	local function checkButtonVisibility() -- 1 equivalent call inferred from this helper
		local isTouch = UserInputService:GetLastInputType() == Enum.UserInputType.Touch
		prevButton.Visible = not isTouch and #selectedPlayer:GetChildren() > 3
		nextButton.Visible = not isTouch and #selectedPlayer:GetChildren() > 3
	end
	checkButtonVisibility() -- inferred equivalent call
	UserInputService.LastInputTypeChanged:Connect(checkButtonVisibility)

	return playerCarousel
end

function PlayerCarousel:UpdateGuiTheme(p)
	self.rbxGui.NextButton.Image = p.ScrollRightImage

	if p.ScrollLeftImage ~= "" then
		self.rbxGui.PrevButton.Image = p.ScrollLeftImage
	else
		self.rbxGui.PrevButton.Image = p.ScrollRightImage
		self.rbxGui.PrevButton.Rotation = 180
	end
end

function PlayerCarousel:FadeTowardsEdges()
	if not uiPageLayout.CurrentPage then
		return
	end

	local sortedCarouselButtons = getSortedCarouselButtons()
	local foundIndex = 0
	for i, sortedCarouselButton in ipairs(sortedCarouselButtons) do
		if sortedCarouselButton == uiPageLayout.CurrentPage then
			foundIndex = i
			break
		end
	end

	for i, sortedCarouselButton in ipairs(sortedCarouselButtons) do
		local remainder = (foundIndex - i) % #sortedCarouselButtons
		local remainder2 = (i - foundIndex) % #sortedCarouselButtons
		local minRemainder = math.min(remainder, remainder2)
		if minRemainder >= 2 then
			sortedCarouselButton.ImageTransparency = 0.7
		elseif minRemainder == 1 then
			sortedCarouselButton.ImageTransparency = 0.4
		else
			sortedCarouselButton.ImageTransparency = 0
		end
	end
end

function PlayerCarousel:AddCarouselDivider()
	local carouselDivider = selectedPlayer:FindFirstChild("_CarouselDivider")
	if carouselDivider then
		carouselDivider:Destroy()
	end

	local v = #selectedPlayer:GetChildren() - 1
	if v < 5 then
		return
	end

	local carouselDivider2 = Instance.new("Frame")
	carouselDivider2.Name = "_CarouselDivider"
	carouselDivider2.Size = UDim2.new(1, 0, 1, 0)
	carouselDivider2.BackgroundTransparency = 1
	carouselDivider2.Parent = selectedPlayer
	carouselDivider2.LayoutOrder = 1_000_000

	local line = Instance.new("Frame")
	line.Name = "line"
	line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	line.BorderSizePixel = 0
	line.Position = UDim2.new(0.25, 0, 0, -3)
	line.Size = UDim2.new(0, 2, 1, 6)
	line.Parent = carouselDivider2

	local lineClone = line:Clone()
	lineClone.Position = UDim2.new(0.5, 0, 0, -3)
	lineClone.Parent = carouselDivider2

	local lineClone2 = line:Clone()
	lineClone2.Position = UDim2.new(0.75, 0, 0, -3)
	lineClone2.Parent = carouselDivider2
end

function PlayerCarousel:RemovePlayerEntry(key)
	local imageButton = imageButtons[key]

	if imageButton then
		imageButtons[key] = nil
		valuesByKey[imageButton] = nil

		imageButton:Destroy()
		if uiPageLayout then
			uiPageLayout:ApplyLayout()
		end
		self:FadeTowardsEdges()
	end
end

function PlayerCarousel:ClearPlayerEntries()
	for instance in pairs(valuesByKey) do
		instance:Destroy()
	end

	valuesByKey = {}
	imageButtons = {}
end

function PlayerCarousel:CreatePlayerEntry(key, layoutOrder)
	local imageButton = imageButtons[key]
	if imageButton then
		imageButton.LayoutOrder = layoutOrder
		return
	end

	local imageButton2 = Instance.new("ImageButton")
	imageButton2.Name = key.Name
	imageButton2.BorderSizePixel = 0
	imageButton2.LayoutOrder = layoutOrder
	imageButton2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	imageButton2.BackgroundTransparency = 0
	imageButton2.Size = UDim2.new(1, 0, 1, 0)

	imageButton2.SelectionLost:connect(function() imageButton2.BackgroundColor3 = black end)
	imageButton2.SelectionGained:connect(function() imageButton2.BackgroundColor3 = color end)

	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true)

	local tween = TweenService:Create(imageButton2, tweenInfo, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
	tween:Play()

	valuesByKey[imageButton2] = key
	imageButtons[key] = imageButton2

	imageButton2.MouseButton1Click:Connect(function()
		uiPageLayout:JumpTo(imageButton2)
	end)

	imageButton2.Parent = selectedPlayer

	spawn(function()
		local ContextMenuUtil = require(AvatarContextMenu:WaitForChild("ContextMenuUtil"))
		imageButton2.Image = ContextMenuUtil:GetHeadshotForPlayer(key)
		tween:Cancel()
		tween = nil
		if imageButton2 == GuiService.SelectedCoreObject then
			imageButton2.BackgroundColor3 = color
		else
			imageButton2.BackgroundColor3 = black
		end
	end)
end

function PlayerCarousel:SwitchToPlayerEntry(key, flag)
	if not key then return end

	local imageButton = imageButtons[key]
	if not imageButton then
		self:CreatePlayerEntry(key, 0)
		imageButton = imageButtons[key]
	end

	if flag then
		uiPageLayout.TweenTime = 0
	end
	uiPageLayout:JumpTo(imageButton)
	spawn(function()
		uiPageLayout.TweenTime = 0.25
	end)
end

function PlayerCarousel:OffsetPlayerEntry(p: number)
	if p == 0 then return end

	if p > 0 then
		uiPageLayout:Next()
	else
		uiPageLayout:Previous()
	end
end

function PlayerCarousel:GetSelectedPlayer()
	return valuesByKey[uiPageLayout.CurrentPage]
end

function PlayerCarousel.new(p)
	local self = setmetatable({}, PlayerCarousel)

	self.rbxGui = CreateMenuCarousel(p)
	self.PlayerChanged = playerChanged.Event

	playerChanged.Event:Connect(function()
		self:FadeTowardsEdges()
	end)

	return self
end

return PlayerCarousel