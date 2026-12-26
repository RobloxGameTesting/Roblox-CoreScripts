local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Utility = require(RobloxGui.Modules.Settings.Utility)
local Panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local _cframe = CFrame.Angles(math.rad(-5), 0, 0) * CFrame.new(0, 4, 0) * CFrame.Angles(math.rad(-15), 0, 0)

local color = Color3.new(78 / 255, 84 / 255, 96 / 255)
local color2 = Color3.new(82 / 255, 101 / 255, 141 / 255)
local color3 = Color3.new(20 / 255, 20 / 255, 20 / 255)

local color4 = Color3.new(0.2, 0.2, 0.2)

local imageLabel = Create("ImageLabel")({
	BackgroundTransparency = 1,
	Image = "",
})

local white = Color3.new(1, 1, 1)

local NotificationHub = {}
NotificationHub.ModuleName = "Notifications"
NotificationHub.KeepVRTopbarOpen = true
NotificationHub.VRIsExclusive = true
NotificationHub.VRClosesNonExclusive = true
function NotificationHub.UnreadCountChanged(...) end
NotificationHub.SetVisible = nil
VRHub:RegisterModule(NotificationHub)

local notifications = Panel3D.Get("Notifications")

local notificationDetails = Panel3D.Get("NotificationDetails")

local function IsDeveloperGroupEnabled(): boolean -- 2 equivalent calls inferred from this helper
	return false
end

local class = {}

local list = {}
local v = { __index = class }
function class.new(panel, parent, text)
	local self = {}
	table.insert(list, self)
	self.zeroCF = panel.localCF
	self.zOffset = 0
	self.isPopping = false
	self.isAnimating = false
	self.tweener = nil
	self.panel = panel
	self.SetPopOut = nil
	function self.panel.OnMouseEnter()
		for _, item in pairs(list) do
			if item ~= self then
				item:SetPopOut(false)
			end
		end
		self:SetPopOut(true)
	end

	self.titlebar = Create("ImageLabel")({
		Parent = parent,
		Name = "TitlebarBackground",

		Position = UDim2.new(0, -1, 0, -1),
		Size = UDim2.new(1, 2, 0, 74),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png",

		ImageColor3 = color,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 10, 10),
	})
	self.titleText = Create("TextLabel")({
		Parent = self.titlebar,
		Name = "TitleText",

		Position = UDim2.new(0, 1, 0, 1),
		Size = UDim2.new(1, -2, 1, -2),

		Text = text,
		TextColor3 = white,
		Font = Enum.Font.SourceSans,
		FontSize = Enum.FontSize.Size36,
		BackgroundTransparency = 1,
	})

	self.content = Create("ImageLabel")({
		Parent = parent,
		Name = "ContentFrame",

		Position = UDim2.new(0, -1, 0, 74),
		Size = UDim2.new(1, 2, 1, -76),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png",

		ImageColor3 = color3,
		ImageTransparency = 0.5,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 10, 10),
	})

	return setmetatable(self, v)
end

function class:SetTitle(text)
	self.titleText.Text = text
end

function class:AddCloseButton(onMouseButton1Click)
	self.closeButton = Create("ImageButton")({
		Parent = self.titlebar,
		Name = "CloseButton",

		Position = UDim2.new(0, 22, 0, 22),
		Size = UDim2.new(0, 32, 0, 32),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/Keyboard/close_button_icon.png",

		SelectionImageObject = Create("ImageButton")({
			Name = "CloseButtonHover",
			Position = UDim2.new(0, -11, 0, -11),
			Size = UDim2.new(1, 22, 1, 22),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/Keyboard/close_button_selection.png",
		}),
	})
	self.closeButton.MouseButton1Click:connect(onMouseButton1Click)
end

function class:TweenZOffsetTo(p, p2, easeInOutQuad, fn)
	if self.tweener and not self.tweener:IsFinished() then
		self.tweener:Cancel()
	end
	self.tweener = Utility:TweenProperty(self, "zOffset", self.zOffset, p, p2, easeInOutQuad, fn)
end

function class:AnimateOut(callback)
	self.isAnimating = true
	self:TweenZOffsetTo(-100, 0.25, Utility:GetEaseInOutQuad(), function()
		if callback then callback() end
		self.isAnimating = false
	end)
end

function class:AnimateIn(callback)
	self.zOffset = -100
	self:OnUpdate(0)
	self.isAnimating = true
	self:TweenZOffsetTo(0, 0.25, Utility:GetEaseInOutQuad(), function()
		if callback then callback() end
		self.isAnimating = false
	end)
end

function class:SetPopOut(popOut)
	if self.isAnimating then
		return
	end

	if popOut then
		self.isPopping = true
		self:TweenZOffsetTo(0.25, 0.25, Utility:GetEaseInOutQuad(), function()
			self.isPopping = false
		end)
	else
		self.isPopping = true
		self:TweenZOffsetTo(0, 0.25, Utility:GetEaseInOutQuad(), function()
			self.isPopping = false
		end)
	end
end

function class:OnUpdate(_)
	self.panel.localCF = self.zeroCF * CFrame.new(0, 0, self.zOffset)
	self.panel.needsLocalPositionUpdate = self.isAnimating or self.isPopping

	if self.isPopping then
		local alpha = math.max(0, math.min(1, self.zOffset / 0.25))
		self.titlebar.ImageColor3 = color:lerp(color2, alpha)
	end
end

notifications:SetType(Panel3D.Type.Standard)
notifications:SetVisible(false)
notifications:SetCanFade(false)
notifications:ResizeStuds(2.277333324, 3.5, 150)
local textButton = Create("TextButton")({
	Parent = notifications:GetGUI(),
	Name = "NotificationsListFrame",

	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(1, -4, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	Selectable = true,

	SelectionImageObject = imageLabel,
})
local object = class.new(notifications, textButton, "Notifications")
object:AddCloseButton(function()
	NotificationHub:SetVisible(false)
end)
function notifications:OnUpdate(p)
	object:OnUpdate(p)
end

notificationDetails:SetType(Panel3D.Type.Standard)
notificationDetails:SetVisible(false)
notificationDetails:SetCanFade(false)
notificationDetails:ResizeStuds(3.4159999859999997, 3.5, 150)
local textButton2 = Create("TextButton")({
	Parent = notificationDetails:GetGUI(),
	Name = "NotificationsDetailFrame",

	Position = UDim2.new(0, 0, 0, 0),
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	Selectable = true,

	SelectionImageObject = imageLabel,
})
local object2
object2 = class.new(notificationDetails, textButton2, "Friend Requests")
function notificationDetails:OnUpdate(p)
	object2:OnUpdate(p)
end

local dict = {}
local list2 = {}
local function groupSort(a, b): boolean
	return a.order < b.order
end
local currentState

local function layoutNotificationsGroups()
	local yOffset = 20
	for _, item in ipairs(list2) do
		if not (#item.notifications > 0) then
			continue
		end
		local yOffset2 = (math.min(3, #item.notifications) - 1) * 20 + 80

		item.frame.Position = UDim2.new(0.07500000000000001, 0, 0, yOffset)
		item.frame.Size = UDim2.new(0.85, -40, 0, yOffset2)
		yOffset = yOffset + yOffset2 + 20

		if not item.notificationsDirty then
			continue
		end
		item.notificationsDirty = false

		local sum = 0
		local sum2 = 0

		local len = #item.notifications
		if len > 0 then
			local clamped = math.max(1, len - 3 + 1)
			for i = 1, len do
				local notification = item.notifications[i]
				if i >= clamped then
					notification.frame.Visible = true
					notification.frame.Position = UDim2.new(0, sum, 0, sum)
					sum += 20

					notifications:SetSubpanelDepth(notification.frame, sum2)
					sum2 += 0.25
				else
					notification.frame.Visible = false
				end
			end

			if currentState == item then
				local clamped2 = math.max(1, len - 2 + 1)
				local yScale = 0

				for i = 1, len do
					local notification = item.notifications[i]
					if i >= clamped2 then
						notification.detailsFrame.Visible = true
						notification.detailsFrame.Position = UDim2.new(0, 20, yScale, 20)
						notification.detailsFrame.Size = UDim2.new(1, -40, 0.5, -40)

						yScale += 0.5
					else
						notification.detailsFrame.Visible = false
					end
				end
			end
		end
	end
end

local class2 = {}

local v2 = { __index = class2 }
function class2.new(key, title, order)
	local self = setmetatable({}, v2)

	self.key = key
	self.title = title
	self.order = order
	self.notifications = {}
	self.notificationsDirty = false
	self.frame = Create("Frame")({
		Parent = object.content,
		Name = "NotificationGroup",
		BackgroundTransparency = 1,
	})
	self.detailsFrame = Create("Frame")({
		Parent = nil,
		BackgroundTransparency = 1,

		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
	})

	dict[key] = self
	table.insert(list2, self)

	return self
end

function class2:Deactivate()
	self.detailsFrame.Parent = nil
	for _, child in pairs(self.detailsFrame:GetChildren()) do
		notificationDetails:RemoveSubpanel(child)
	end
end

function class2:SwitchTo()
	object2:SetTitle(self.title)
	for _, v in pairs(dict) do
		if v ~= self then
			v:Deactivate()
		end
	end
	self.detailsFrame.Parent = object2.content

	currentState = self
	self.notificationsDirty = true
end

function class2:BringNotificationToFront(notification)
	if currentState ~= self then
		self:SwitchTo()
	end

	if #self.notifications ~= 0 and notification == self.notifications[#self.notifications] then
		layoutNotificationsGroups()
		return
	end

	for index, notification2 in ipairs(self.notifications) do
		if notification2 == notification then
			table.remove(self.notifications, index)
			break
		end
	end

	table.insert(self.notifications, notification)
	self.notificationsDirty = true
	layoutNotificationsGroups()
end

function class2:RemoveNotification(p)
	for index, notification in ipairs(self.notifications) do
		if notification == p then
			table.remove(self.notifications, index)
			notifications:RemoveSubpanel(p.frame)
			notificationDetails:RemoveSubpanel(p.detailsFrame)
			p.detailsFrame:Destroy()
			p.frame:Destroy()

			self.notificationsDirty = true
			layoutNotificationsGroups()
			return
		end
	end
end

function class2:GetTopNotification()
	local len = #self.notifications
	if len <= 0 then
		return nil
	end
	return self.notifications[len]
end

class2.new("Friends", "Friends", 1)
class2.new("BadgeAwards", "Badges", 2)
class2.new("PlayerPoints", "Points", 3)
if IsDeveloperGroupEnabled() then -- inferred equivalent call
	class2.new("Developer", "Other", 4)
end
table.sort(list2, groupSort)

local function doCallback(instance, ...)
	if not instance then
		return
	end

	if type(instance) == "function" then
		instance(...)
		return
	end
	if instance:IsA("BindableEvent") then
		instance:Fire(...)
		return
	end
	if instance:IsA("BindableFunction") then
		instance:Invoke(...)
	end
end

local class3 = {}

local v3 = { __index = class3 }
function class3.new(group, data)
	local self = setmetatable({}, v3)
	self.group = group
	self.frame = Create("ImageButton")({
		Parent = group.frame,
		Size = UDim2.new(1, 0, 0, 80),

		SelectionImageObject = imageLabel,
		BackgroundTransparency = 1,
	})

	self.frame.MouseButton1Click:connect(function()
		self:OnClicked()
	end)
	self.background = Create("ImageLabel")({
		Parent = self.frame,
		Position = UDim2.new(0, -1, 0, -1),
		Size = UDim2.new(1, 2, 1, 2),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/vr/rectBackgroundWhite.png",

		ImageColor3 = color4,
		ImageTransparency = 0.1,

		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 10, 10),
	})
	self.imageBackground = Create("ImageLabel")({
		Parent = self.frame,
		Position = UDim2.new(0, 5, 0, 5),
		Size = UDim2.new(0, 70, 0, 70),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/VR/circleWhite.png",

		ImageColor3 = data.imgBackgroundColor or Color3.new(1, 1, 1),
	})
	self.image = Create("ImageLabel")({
		Parent = self.imageBackground,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,

		Image = data.Image,
	})

	local text = data.Text
	if data.Title and data.Text then
		text = ("%s\n%s"):format(data.Title, data.Text)
	end
	self.text = Create("TextLabel")({
		Parent = self.frame,

		Position = UDim2.new(0, 80, 0, 0),
		Size = UDim2.new(1, -80, 1, 0),
		BackgroundTransparency = 1,

		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
		TextWrapped = true,
		Font = Enum.Font.SourceSans,
		FontSize = Enum.FontSize.Size18,
		TextColor3 = white,
	})

	self.detailsFrame = Create("Frame")({
		Parent = group.detailsFrame,
		BackgroundTransparency = 1,
	})
	self.detailsFrame.MouseEnter:connect(function()
		notificationDetails:SetSubpanelDepth(self.detailsFrame, 0.25)
	end)
	self.detailsFrame.MouseLeave:connect(function()
		notificationDetails:SetSubpanelDepth(self.detailsFrame, 0)
	end)
	self.detailsBackground = Create("ImageLabel")({
		Parent = self.detailsFrame,
		Position = UDim2.new(0, -1, 0, -1),
		Size = UDim2.new(1, 2, 1, 2),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png",

		ImageColor3 = Color3.new(0.2, 0.2, 0.2),
		ImageTransparency = 0.1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 10, 10),
	})

	self.detailsIconBackground = Create("ImageLabel")({
		Parent = self.detailsFrame,
		Position = UDim2.new(0, 20, 0, 10),
		Size = UDim2.new(0, 80, 0, 80),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/VR/circleWhite.png",

		ImageColor3 = data.imgBackgroundColor or Color3.new(1, 1, 1),
	})
	self.detailsIcon = Create("ImageLabel")({
		Parent = self.detailsIconBackground,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,

		Image = data.Image,
	})

	local detailText = data.DetailText or data.Title
	self.detailsText = Create("TextLabel")({
		Parent = self.detailsFrame,
		Position = UDim2.new(0, 110, 0, 10),
		Size = UDim2.new(1, -120, 0, 90),
		BackgroundTransparency = 1,

		Text = detailText,
		TextWrapped = true,
		TextColor3 = white,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.SourceSansBold,
		FontSize = Enum.FontSize.Size36,
	})

	local function createButton(xScale, xScale2, text)
		local imageButton = Create("ImageButton")({
			Parent = self.detailsFrame,
			Position = UDim2.new(xScale, 0, 0.55, 0),
			Size = UDim2.new(xScale2, 0, 0.29, 0),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/Settings/MenuBarAssets/MenuButton.png",

			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 6, 46, 44),

			SelectionImageObject = imageLabel,
		})
		local textLabel = Create("TextLabel")({
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, -6),
			BackgroundTransparency = 1,

			Text = text,
			TextColor3 = white,
			Font = Enum.Font.SourceSansBold,
			FontSize = Enum.FontSize.Size24,
		})
		textLabel.Parent = imageButton

		imageButton.SelectionGained:connect(function()
			imageButton.Image = "rbxasset://textures/ui/Settings/MenuBarAssets/MenuButtonSelected.png"
		end)
		imageButton.SelectionLost:connect(function()
			imageButton.Image = "rbxasset://textures/ui/Settings/MenuBarAssets/MenuButton.png"
		end)
		return imageButton, textLabel
	end

	if data.Button1Text and data.Button2Text then
		self.detailsButton1, self.detailsButton1Text = createButton(0.07, 0.415, data.Button1Text)
		self.detailsButton2, self.detailsButton2Text = createButton(0.511, 0.415, data.Button2Text)

		self.detailsButton1.MouseButton1Click:connect(function()
			doCallback(data.Callback, data.Button1Text)
			self:Dismiss()
		end)
		self.detailsButton2.MouseButton1Click:connect(function()
			doCallback(data.Callback, data.Button2Text)
			self:Dismiss()
		end)
	elseif not data.button2Text then
		local button1Text = data.Button1Text or "Dismiss"
		self.detailsButton1, self.detailsButton1Text = createButton(0.07, 0.86, button1Text)
		self.detailsButton1.MouseButton1Click:connect(function()
			doCallback(data.Callback, data.Button1Text)
			self:Dismiss()
		end)
	end

	table.insert(group.notifications, self)
	group.notificationsDirty = true
	layoutNotificationsGroups()

	return self
end

function class3:OnClicked()
	self.group:SwitchTo()
	layoutNotificationsGroups()
end

function class3:Dismiss()
	self.group:RemoveNotification(self)
end

local list3 = {}
local lastVisible = false
local count = 0

local SendNotificationInfo = RobloxGui:WaitForChild("SendNotificationInfo")
SendNotificationInfo.Event:connect(function(data)
	local v = data.GroupName and dict[data.GroupName]
	if not v then
		if IsDeveloperGroupEnabled() then -- inferred equivalent call
			v = dict.Developer
		else
			return
		end
	end

	class3.new(v, data)

	if not lastVisible then
		count += 1
		NotificationHub.UnreadCountChanged(count)
	end
end)

local function onMenuCloseShortcut(_, userInputState, _)
	if userInputState == Enum.UserInputState.Begin then
		NotificationHub:SetVisible(false)
	end
end

NotificationHub.VisibilityStateChanged = Create("BindableEvent")({ Name = "VisibilityStateChanged" })

function NotificationHub:GetNumberOfPendingNotifications()
	return #list3
end

function NotificationHub:IsVisible()
	return lastVisible
end

function NotificationHub:SetVisible(visible)
	if lastVisible == visible then
		return
	end
	lastVisible = visible

	local topbar3D = Panel3D.Get("Topbar3D")
	topbar3D:SetCanFade(not visible)
	if visible then
		count = 0
		NotificationHub.UnreadCountChanged(count)

		notifications.localCF = CFrame.new(-1.7079999929999998, 0, 0)
		object.zeroCF = notifications.localCF

		object:AnimateIn(nil)

		notificationDetails.localCF = CFrame.new(1.138666662, 0, 0)
		object2.zeroCF = notificationDetails.localCF

		object2:AnimateIn(nil)

		notifications:SetVisible(true)
		notificationDetails:SetVisible(true)

		ContextActionService:BindCoreAction(
			"NotificationsMenuCloseShortcut",
			onMenuCloseShortcut,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.ButtonStart
		)

		VRHub:FireModuleOpened(NotificationHub.ModuleName)
	else
		spawn(function()
			object:AnimateOut(function()
				notifications:SetVisible(false)
			end)
			object2:AnimateOut(function()
				notificationDetails:SetVisible(false)
			end)
		end)

		ContextActionService:UnbindCoreAction("NotificationsMenuCloseShortcut")

		VRHub:FireModuleClosed(NotificationHub.ModuleName)
	end

	NotificationHub.VisibilityStateChanged:Fire(visible)
end

VRHub.ModuleOpened.Event:connect(function(p, _, _, _)
	if p ~= NotificationHub.ModuleName then
		NotificationHub:SetVisible(false)
	end
end)

return NotificationHub