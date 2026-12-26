local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local Panel3D = require(CorePackages.Workspace.Packages.VrCommon).Panel3D

local _ = Color3.new(0.2, 0.2, 0.2)

local Size36 = Enum.FontSize.Size36

local _ = Color3.new(1, 1, 1)

local cframe = CFrame.new(0, 0, -7) * CFrame.Angles(0, math.pi, 0)

local _imageLabel = Create("ImageLabel")({
	Name = "EmptySelectionImage",
	Image = "",
	BackgroundTransparency = 1,
	ImageTransparency = 1,
})

local dialog = Panel3D.Get("Dialog")
dialog:SetType(Panel3D.Type.Fixed)
dialog.localCF = cframe
dialog:SetCanFade(true)

local currentRy = 0
local values = {}
local flag = false
local v = 0

local function positionDialogPanel(ry) -- 1 equivalent call inferred from this helper
	currentRy = ry
	local userCFrame = UserInputService:GetUserCFrame(Enum.UserCFrame.Head)
	local p = userCFrame.p
	dialog.localCF = CFrame.new(p) * CFrame.Angles(0, ry, 0) * cframe
end

function dialog:CalculateTransparency(): number
	local userCFrame = UserInputService:GetUserCFrame(Enum.UserCFrame.Head)
	local vector = userCFrame.lookVector * Vector3.new(1, 0, 1)
	local v2 = math.asin(userCFrame.lookVector.Y)
	local vector3 = Vector3.new(math.cos(v + currentRy + math.pi / 2), 0, -math.sin(v + currentRy + math.pi / 2))

	if math.abs(v2) > math.rad(44) then
		flag = true
	end

	local angle = math.acos(vector:Dot(vector3))

	return math.min(math.max(0, (angle - math.rad(37.5)) / 0.11344640137963136), 1)
end

local function updatePanelPosition()
	local userCFrame = UserInputService:GetUserCFrame(Enum.UserCFrame.Head)
	local vector = userCFrame.lookVector * Vector3.new(1, 0, 1)
	local remainder = (math.atan2(-vector.Z, vector.X) - math.pi / 2) % (2 * math.pi)
	local ry = v + math.floor(remainder / (math.pi / 2) + 0.5) * (math.pi / 2)

	if flag then
		flag = false
		v = remainder
	end
	positionDialogPanel(ry) -- inferred equivalent call
end

function dialogPanelRenderUpdate()
	if dialog.transparency == 1 or flag then
		updatePanelPosition()
	end

	local remaining = 1 - dialog.transparency
	for guiObject, value in pairs(values) do
		local remaining2 = 1 - value * remaining
		if guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") then
			guiObject.TextTransparency = remaining2
		elseif guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
			guiObject.ImageTransparency = remaining2
		elseif guiObject:IsA("Frame") then
			guiObject.BackgroundTransparency = remaining2
		end
	end
end

local list = {}

local descendantAddedConnection
local v2
local function updatePanel()
	local item = list[1]
	if v2 and v2.content then
		v2.content.Parent = nil
	end
	if not item or not item.content then
		dialog:SetVisible(false)
		values = {}
		if descendantAddedConnection then
			descendantAddedConnection:disconnect()
			descendantAddedConnection = nil
		end
	else
		item.content.Parent = dialog:GetGUI()
		v2 = item

		local absoluteSize = item.content.AbsoluteSize
		dialog:ResizePixels(absoluteSize.X, absoluteSize.Y, 100)

		flag = true
		updatePanelPosition()
		dialog:SetVisible(true)

		values = {}
		local function search(guiObject)
			if guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
				values[guiObject] = 1 - guiObject.ImageTransparency
			elseif guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") then
				values[guiObject] = 1 - guiObject.TextTransparency
			elseif guiObject:IsA("Frame") then
				values[guiObject] = 1 - guiObject.BackgroundTransparency
			end
			for _, child in pairs(guiObject:GetChildren()) do
				search(child)
			end
		end
		search(dialog:GetGUI())
		if descendantAddedConnection then
			descendantAddedConnection:disconnect()
			descendantAddedConnection = nil
		end
		descendantAddedConnection = dialog:GetGUI().DescendantAdded:connect(function(descendant)
			search(descendant)
		end)
	end
end

local Dialog = {}
Dialog.__index = Dialog
function Dialog.new(content)
	local self = setmetatable({}, Dialog)
	self.content = content
	return self
end

function Dialog:SetContent(content)
	if not content and self.content then
		self.content.Parent = nil
	end
	self.content = content
end

local flag2 = false
function Dialog.Show(p, flag)
	if not flag2 then
		flag2 = true
		RunService:BindToRenderStep("DialogPanel", Enum.RenderPriority.First.Value, dialogPanelRenderUpdate)
	end
	if flag then
		table.insert(list, 1, p)
	else
		table.insert(list, p)
	end
	updatePanel()
end

function Dialog.Close(value)
	for index, item in pairs(list) do
		if item == value then
			table.remove(list, index)
			break
		end
	end
	if flag2 and #list == 0 then
		flag2 = false
		RunService:UnbindFromRenderStep("DialogPanel")
	end
	updatePanel()
end

return Dialog