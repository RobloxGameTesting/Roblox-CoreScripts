local Backpack = script:FindFirstAncestor("Backpack")
local parent = Backpack.Parent

local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui.Modules
local Signals = require(parent.Signals)
local InExperienceTopBar = require(parent.InExperienceTopBar)
local CoreScriptsCommon = require(parent.CoreScriptsCommon)
local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal

local InExperienceAppChatModal = require(parent.AppChat.InExperienceAppChatModal)
local FFlagMountCoreGuiBackpack = require(Modules.Flags.FFlagMountCoreGuiBackpack)
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local InExperienceUIVRIXP = require(parent.SharedExperimentDefinition).InExperienceUIVRIXP

local FFlagTopBarSignalizeSetCores = InExperienceTopBar.Flags.FFlagTopBarSignalizeSetCores

local RobloxTranslator = require(parent.RobloxTranslator)
local Responsive = require(parent.Responsive)
local FFlagBackpackResponsiveUnits = require(parent.SharedFlags).FFlagBackpackResponsiveUnits
local System = require(parent.System)
local defineFastFlag = game:DefineFastFlag("EnableHotbarHide", false)
local FFlagStudioDeviceSimVRSwitchFixes = require(parent.SharedFlags).FFlagStudioDeviceSimVRSwitchFixes

local BackpackScript = {}
BackpackScript.OpenClose = nil
BackpackScript.IsHotbarVisible = false
BackpackScript.IsOpen = false
BackpackScript.StateChanged = Instance.new("BindableEvent")

BackpackScript.ModuleName = "Backpack"
BackpackScript.KeepVRTopbarOpen = true
BackpackScript.VRIsExclusive = true
BackpackScript.VRClosesNonExclusive = true

local v = 60
local size = Enum.FontSize.Size14

local backgroundTransparency = 0.5 * UserGameSettings.PreferredTransparency
local color = Color3.new(31 / 255, 31 / 255, 31 / 255)

local color2 = Color3.new(49 / 255, 49 / 255, 49 / 255)
local color3 = Color3.new(90 / 255, 142 / 255, 233 / 255)

local backgroundTransparency2 = 0.5 * UserGameSettings.PreferredTransparency
local white = Color3.new(1, 1, 1)

local _ = UDim2.new(0, 14, 0, 9)
local backquote = Enum.KeyCode.Backquote.Value

local color4 = Color3.new(0, 162 / 255, 1)

local text = "   Search"

local color5 = Color3.new(0.37, 0.37, 0.37)

local backgroundTransparency3 = 0.15 * UserGameSettings.PreferredTransparency

local zero = Enum.KeyCode.Zero.Value
local backspace = Enum.KeyCode.Backspace.Value

local set = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
	[Enum.UserInputType.Gamepad5] = true,
	[Enum.UserInputType.Gamepad6] = true,
	[Enum.UserInputType.Gamepad7] = true,
	[Enum.UserInputType.Gamepad8] = true,
}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local VRService = game:GetService("VRService")
local GamepadService = game:GetService("GamepadService")
RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local FFlagResponsiveUnitsDeprecateTenFoot = require(parent.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot
local v2 = require(RobloxGui.Modules.TenFootInterface):IsEnabled() and not FFlagResponsiveUnitsDeprecateTenFoot
local Create = require(parent.AppCommonLib).Create
local GameTranslator = require(Modules.GameTranslator)

pcall(function()
	text = RobloxTranslator:FormatByKey("InGame.UnknownNamespace.BACKPACK_SEARCH")
end)

local v3 = true

if v2 then
	v = 100
	size = Enum.FontSize.Size24
end

local flag = false

local v4
if FFlagBackpackResponsiveUnits then
	v4 = Responsive.GetInputModeStore().getPreferredInputType() == Responsive.Input.Touch
		and GuiService:GetScreenResolution().X < 1024
else
	v4 = UserInputService.TouchEnabled and GuiService:GetScreenResolution().X < 1024
end

local localPlayer = Players.LocalPlayer

local gui
local gui2
local gui3
local vrRoundButton
local gui4
local gui5
local gui6
local gui7
local uiGridLayout
local vrRoundButton2
local vrRoundButton3

local currentCharacter
local currentChild
local backpack

local slotsByIndex = {}
local v5
local dict = {}
local functions = {}
local frameSet = {}
local count = 0
local v6
local childAdded = false
local currentVisible = false
local textBoxFocused = false
local flag2 = false
local list = {}
local connections = {}
local connections2 = {}
local flag3 = false
local lastTime = 0
local count2: any = if v4 then 3 else 10
local v7 = if v4 then 2 else 4
local currentSlot
local callback

BackpackScript.BackpackEmpty = Create("BindableEvent")({ Name = "BackpackEmpty" })

BackpackScript.BackpackItemAdded = Create("BindableEvent")({ Name = "BackpackAdded" })

BackpackScript.BackpackItemRemoved = Create("BindableEvent")({ Name = "BackpackRemoved" })

local function NewGui(className, name)
	local instance = Instance.new(className)
	instance.Name = name
	instance.BackgroundColor3 = Color3.new(0, 0, 0)
	instance.BackgroundTransparency = 1
	instance.BorderColor3 = Color3.new(0, 0, 0)
	instance.BorderSizePixel = 0
	instance.Size = UDim2.new(1, 0, 1, 0)
	if className:match("Text") then
		instance.TextColor3 = Color3.new(1, 1, 1)
		instance.Text = ""
		instance.Font = Enum.Font.SourceSans
		instance.FontSize = size
		instance.TextWrapped = true
		if className == "TextButton" then
			instance.Font = Enum.Font.SourceSansBold
			instance.BorderSizePixel = 1
		end
	end
	return instance
end

local function FindLowestEmpty() -- 2 equivalent calls inferred from this helper
	for i = 1, count2 do
		local slot = slotsByIndex[i]
		if not slot.Tool then
			return slot
		end
	end
	return nil
end

local function isInventoryEmpty(): boolean -- 2 equivalent calls inferred from this helper
	for i = count2 + 1, #slotsByIndex do
		local slot = slotsByIndex[i]
		if slot and slot.Tool then
			return false
		end
	end
	return true
end

BackpackScript.IsInventoryEmpty = isInventoryEmpty

local function UseGazeSelection(): boolean -- 1 equivalent call inferred from this helper
	return false
end

local function AdjustHotbarFrames(count3)
	if not gui4 then
		return
	end
	local visible = gui4.Visible
	local count4 = visible and count2 or count
	local count5 = 0
	local isHotbarVisible = if defineFastFlag then count4 >= 1 and not count3 else count4 >= 1

	for i = 1, count2 do
		local slot = slotsByIndex[i]
		local v = if defineFastFlag then slot.Tool and not count3 else slot.Tool
		if v or visible then
			count5 += 1
			slot:Readjust(count5, count4)
			slot.Frame.Visible = true
		else
			slot.Frame.Visible = false
		end
	end

	if gui3 then
		gui3.Visible = not visible and (isHotbarVisible or not isInventoryEmpty()) -- inferred equivalent call
		gui3.Position = UDim2.new(0.5, -15, 1, if isHotbarVisible then -110 else -50)
	end
	BackpackScript.IsHotbarVisible = isHotbarVisible
end

local function UpdateScrollingFrameCanvasSize()
	if not gui6 or not gui7 then
		return
	end
	local rounded = math.floor(gui6.AbsoluteSize.X / (v + 5))
	local rounded2 = math.ceil((#gui7:GetChildren() - 1) / rounded)
	local yOffset = rounded2 * (v + 5) + 5
	gui6.CanvasSize = UDim2.new(0, 0, 0, yOffset)
end

local function AdjustInventoryFrames()
	for i = count2 + 1, #slotsByIndex do
		local slot = slotsByIndex[i]
		slot.Frame.LayoutOrder = slot.Index
		slot.Frame.Visible = slot.Tool ~= nil
	end
	UpdateScrollingFrameCanvasSize()
end

local function UpdateBackpackLayout()
	if not gui2 or not gui4 then
		return
	end
	gui2.Size = UDim2.new(
		0,
		5 + count2 * (v + 5),
		0,
		v + 5 + 5
	)
	gui2.Position = UDim2.new(0.5, -gui2.Size.X.Offset / 2, 1, -gui2.Size.Y.Offset)
	gui4.Size = UDim2.new(
		0,
		gui2.Size.X.Offset,
		0,
		gui2.Size.Y.Offset * v7 + 40
	)
	gui4.Position = UDim2.new(
		0.5,
		-gui4.Size.X.Offset / 2,
		1,
		gui2.Position.Y.Offset - gui4.Size.Y.Offset
	)

	if gui6 then
		gui6.Size = UDim2.new(1, gui6.ScrollBarThickness + 1, 1, -40)
		gui6.Position = UDim2.new(0, 0, 0, 40)
	end
	AdjustHotbarFrames()
	AdjustInventoryFrames()
end

local function Clamp(p: number, y, y2): number -- 2 equivalent calls inferred from this helper
	return math.min(y, math.max(p, y2))
end

local function CheckBounds(gui, x, y): boolean -- 2 equivalent calls inferred from this helper
	local absolutePosition = gui.AbsolutePosition
	local absoluteSize = gui.AbsoluteSize
	return x > absolutePosition.X
		and x <= absolutePosition.X + absoluteSize.X
		and y > absolutePosition.Y
		and y <= absolutePosition.Y + absoluteSize.Y
end

local function GetOffset(frame, vector2) -- 1 equivalent call inferred from this helper
	local position = frame.AbsolutePosition + frame.AbsoluteSize / 2
	return (position - vector2).magnitude
end

local function DisableActiveHopper() -- 2 equivalent calls inferred from this helper
	v6:ToggleSelect()
	dict[v6]:UpdateEquipView()
	v6 = nil
end

local function UnequipAllTools() -- 9 equivalent calls inferred from this helper
	if currentChild then
		currentChild:UnequipTools()
		if v6 then
			DisableActiveHopper() -- inferred equivalent call
		end
	end
end

local function EquipNewTool(hopperBin) -- 1 equivalent call inferred from this helper
	UnequipAllTools() -- inferred equivalent call
	if hopperBin:IsA("HopperBin") then
		hopperBin:ToggleSelect()
		dict[hopperBin]:UpdateEquipView()
		v6 = hopperBin
	else
		hopperBin.Parent = currentCharacter
	end
end

local function IsEquipped(hopperBin) -- 5 equivalent calls inferred from this helper
	return hopperBin and (hopperBin:IsA("HopperBin") and hopperBin.Active or hopperBin.Parent == currentCharacter)
end

local function MakeSlot(parent, index)
	index = index or #slotsByIndex + 1

	local slot = {}
	slot.Tool = nil
	slot.Index = index
	slot.Frame = nil

	local frame
	local gui
	local gui8
	local gui9
	local changedConnection
	local gui10

	local gui11
	local gui12

	local function UpdateSlotFading() -- 2 equivalent calls inferred from this helper
		frame.SelectionImageObject = nil
		frame.BackgroundTransparency = if frame.Draggable then 0 else backgroundTransparency2
		frame.BackgroundColor3 = frame.Draggable and color2 or color
	end

	function slot:Readjust(count, count3)
		local halfOffset = gui2.Size.X.Offset / 2
		local v8 = v + 5
		local v9 = count3 / 2 + 0.5
		local difference = count - v9
		frame.Position = UDim2.new(0, halfOffset - v / 2 + v8 * difference, 0, 5)
	end

	function slot:Fill(tool)
		if not tool then
			return self:Clear()
		end

		self.Tool = tool

		local function assignToolData()
			local textureId = tool.TextureId
			gui8.Image = textureId

			if textureId ~= "" then
				gui9.Visible = false
			else
				gui9.Visible = true
			end

			GameTranslator:TranslateAndRegister(gui9, tool, tool.Name)

			if gui11 and tool:IsA("Tool") then
				GameTranslator:TranslateAndRegister(gui11, tool, tool.ToolTip)
				local xOffset = gui11.TextBounds.X + 6
				gui11.Size = UDim2.new(0, xOffset, 0, 16)
				gui11.Position = UDim2.new(0.5, -xOffset / 2, 0, -25)
			end
		end
		assignToolData()

		if changedConnection then
			changedConnection:disconnect()
			changedConnection = nil
		end

		changedConnection = tool.Changed:connect(function(kind)
			if kind == "TextureId" or kind == "Name" or kind == "ToolTip" then
				assignToolData()
			end
		end)

		local flag4 = self.Index <= count2
		local visible = gui4.Visible

		if not flag4 or visible then
			frame.Draggable = true
		end

		self:UpdateEquipView()

		if flag4 then
			count += 1

			if currentVisible and count >= 1 and not flag then
				flag = true
				ContextActionService:BindAction(
					"RBXHotbarEquip",
					callback,
					false,
					Enum.KeyCode.ButtonL1,
					Enum.KeyCode.ButtonR1
				)
			end
		end

		dict[tool] = self
		v5 = FindLowestEmpty() -- inferred equivalent call
	end

	function slot:Clear()
		if not self.Tool then
			return
		end

		if changedConnection then
			changedConnection:disconnect()
			changedConnection = nil
		end

		gui8.Image = ""
		gui9.Text = ""
		if gui11 then
			gui11.Text = ""
			gui11.Visible = false
		end
		frame.Draggable = false

		self:UpdateEquipView(true)

		if self.Index <= count2 then
			count -= 1
			if count < 1 then
				flag = false
				ContextActionService:UnbindAction("RBXHotbarEquip")
			end
		end

		dict[self.Tool] = nil
		self.Tool = nil
		v5 = FindLowestEmpty() -- inferred equivalent call
	end

	function slot:UpdateEquipView(flag)
		if not flag and IsEquipped(self.Tool) then -- inferred equivalent call
			currentSlot = slot
			if not gui10 then
				gui10 = NewGui("Frame", "Equipped")
				gui10.ZIndex = frame.ZIndex

				local list = {
					{ 0.1, 1, 0, 0 },
					{ 0.8, 0.1, 0.1, 0 },
					{ 0.1, 1, 0.9, 0 },
					{ 0.8, 0.1, 0.1, 0.9 },
				}
				for _, item in pairs(list) do
					local gui = NewGui("Frame", "Edge")
					gui.BackgroundTransparency = 0
					gui.BackgroundColor3 = color3
					gui.Size = UDim2.new(item[1], 0, item[2], 0)
					gui.Position = UDim2.new(item[3], 0, item[4], 0)
					gui.ZIndex = gui10.ZIndex
					gui.Parent = gui10
				end
			end
			gui10.Parent = frame
		elseif gui10 then
			gui10.Parent = nil
		end
		UpdateSlotFading() -- inferred equivalent call
	end

	function slot:IsEquipped()
		return IsEquipped(self.Tool) -- inferred equivalent call
	end

	function slot:Delete()
		frameSet[frame] = nil
		frame:Destroy()
		table.remove(slotsByIndex, self.Index)
		local len = #slotsByIndex

		for i = self.Index, len do
			slotsByIndex[i]:SlideBack()
		end

		UpdateScrollingFrameCanvasSize()
	end

	function slot:Swap(object)
		local tool, tool2 = self.Tool, object.Tool
		self:Clear()
		if tool2 then
			object:Clear()
			self:Fill(tool2)
		end
		if tool then
			object:Fill(tool)
		else
			object:Clear()
		end
	end

	function slot:SlideBack()
		self.Index -= 1
		frame.Name = self.Index
		frame.LayoutOrder = self.Index
	end

	function slot:TurnNumber(visible)
		if gui12 then
			gui12.Visible = visible
		end
	end

	function slot:SetClickability(clickability)
		if self.Tool then
			frame.Draggable = not clickability
			UpdateSlotFading() -- inferred equivalent call
		end
	end

	function slot:CheckTerms(items)
		local sum = 0
		local function checkEm(text, p) -- 2 equivalent calls inferred from this helper
			local _, count = text:lower():gsub(p, "")
			sum += count
		end
		local tool = self.Tool
		if tool then
			for k in pairs(items) do
				checkEm(gui9.Text, k) -- inferred equivalent call
				if tool:IsA("Tool") then
					checkEm(gui11 and gui11.Text or "", k) -- inferred equivalent call
				end
			end
		end

		return sum
	end

	function slot:Select(flag)
		if flag then
			return
		end

		local tool = slot.Tool
		if tool then
			if IsEquipped(tool) then -- inferred equivalent call
				UnequipAllTools() -- inferred equivalent call
			elseif tool.Parent == backpack then
				EquipNewTool(tool) -- inferred equivalent call
			end
		end
	end

	frame = NewGui("TextButton", index)
	frame.BackgroundColor3 = color
	frame.BorderColor3 = white
	frame.Text = ""
	frame.AutoButtonColor = false
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(0, v, 0, v)
	frame.Active = true
	frame.Draggable = false
	frame.BackgroundTransparency = backgroundTransparency2
	frame.MouseButton1Click:connect(function()
		changeSlot(slot)
	end)
	slot.Frame = frame

	local gui13 = NewGui("Frame", "SelectionObjectClipper")
	gui13.Visible = false
	gui13.Parent = frame

	local gui14 = NewGui("ImageLabel", "Selector")
	gui14.Size = UDim2.new(1, 0, 1, 0)
	gui14.Image = "rbxasset://textures/ui/Keyboard/key_selection_9slice.png"
	gui14.ScaleType = Enum.ScaleType.Slice
	gui14.SliceCenter = Rect.new(12, 12, 52, 52)
	gui14.Parent = gui13

	gui8 = NewGui("ImageLabel", "Icon")
	gui8.Size = UDim2.new(0.8, 0, 0.8, 0)
	gui8.Position = UDim2.new(0.1, 0, 0.1, 0)
	gui8.Parent = frame

	gui9 = NewGui("TextLabel", "ToolName")
	gui9.Size = UDim2.new(1, -2, 1, -2)
	gui9.Position = UDim2.new(0, 1, 0, 1)
	gui9.Parent = frame

	slot.Frame.LayoutOrder = slot.Index

	if index <= count2 then
		gui11 = NewGui("TextLabel", "ToolTip")
		gui11.TextWrapped = false
		gui11.TextYAlignment = Enum.TextYAlignment.Top
		gui11.BackgroundColor3 = Color3.new(0.4, 0.4, 0.4)
		gui11.BackgroundTransparency = 0
		gui11.Visible = false
		gui11.Parent = frame
		frame.MouseEnter:connect(function()
			if gui11.Text ~= "" then
				gui11.Visible = true
			end
		end)
		frame.MouseLeave:connect(function()
			gui11.Visible = false
		end)

		function slot:MoveToInventory()
			if slot.Index <= count2 then
				local tool = slot.Tool
				self:Clear()
				local slot2 = MakeSlot(gui7)
				slot2:Fill(tool)
				if IsEquipped(tool) then -- inferred equivalent call
					UnequipAllTools() -- inferred equivalent call
				end

				if flag2 then
					slot2.Frame.Visible = false
					slot2.Parent = gui4
				end
			end
		end

		if index < 10 or index == count2 then
			local text = index < 10 and index or 0
			gui12 = NewGui("TextLabel", "Number")
			gui12.Text = text
			gui12.Size = UDim2.new(0.15, 0, 0.15, 0)
			gui12.Visible = false
			gui12.Parent = frame

			functions[zero + text] = function(p)
				slot:Select(p)
			end
		end
	end

	local position = frame.Position
	local lastTime = 0
	local frameParent

	frame.DragBegin:connect(function(p)
		frameSet[frame] = true
		position = p

		frame.BorderSizePixel = 2

		frame.ZIndex = 2
		gui8.ZIndex = 2
		gui9.ZIndex = 2
		frame.Parent.ZIndex = 2
		if gui12 then
			gui12.ZIndex = 2
		end
		if gui10 then
			gui10.ZIndex = 2
			for _, child in pairs(gui10:GetChildren()) do
				child.ZIndex = 2
			end
		end

		frameParent = frame.Parent
		if frameParent == gui7 then
			local _absolutePosition = frame.AbsolutePosition
			local udim = UDim2.new(
				0,
				frame.AbsolutePosition.X - gui4.AbsolutePosition.X,
				0,
				frame.AbsolutePosition.Y - gui4.AbsolutePosition.Y
			)
			frame.Parent = gui4
			frame.Position = udim

			gui = NewGui("Frame", "FakeSlot")
			gui.LayoutOrder = frame.LayoutOrder
			gui.Size = frame.Size
			gui.BackgroundTransparency = 1
			gui.Parent = gui7
		end
	end)

	frame.DragStopped:connect(function(x, y)
		if gui then
			gui:Destroy()
		end

		local lastTime2 = tick()
		frame.Position = position
		frame.Parent = frameParent

		frame.BorderSizePixel = 0

		frame.ZIndex = 1
		gui8.ZIndex = 1
		gui9.ZIndex = 1
		frameParent.ZIndex = 1
		if gui12 then
			gui12.ZIndex = 1
		end
		if gui10 then
			gui10.ZIndex = 1
			for _, child in pairs(gui10:GetChildren()) do
				child.ZIndex = 1
			end
		end

		frameSet[frame] = nil

		if not slot.Tool then
			return
		end

		if CheckBounds(gui4, x, y) then -- inferred equivalent call
			if slot.Index <= count2 then
				slot:MoveToInventory()
			end

			if slot.Index > count2 and lastTime2 - lastTime < 0.5 then
				if v5 then
					local tool = slot.Tool
					slot:Clear()
					v5:Fill(tool)
					slot:Delete()
				end
				lastTime2 = 0
			end
		elseif CheckBounds(gui2, x, y) then -- inferred equivalent call
			local v = { math.huge, nil }
			for i = 1, count2 do
				local slot2 = slotsByIndex[i]
				local offset = GetOffset(slot2.Frame, Vector2.new(x, y)) -- inferred equivalent call
				if offset < v[1] then
					v = { offset, slot2 }
				end
			end
			local object = v[2]
			if object ~= slot then
				slot:Swap(object)
				if slot.Index > count2 then
					local tool = slot.Tool
					if tool then
						if IsEquipped(tool) then -- inferred equivalent call
							UnequipAllTools() -- inferred equivalent call
						end

						if flag2 then
							slot.Frame.Visible = false
							slot.Frame.Parent = gui4
						end
					else
						slot:Delete()
					end
				end
			end
		elseif slot.Index <= count2 then
			slot:MoveToInventory()
		end

		lastTime = lastTime2
	end)

	frame.Parent = parent
	slotsByIndex[index] = slot

	if index > count2 then
		UpdateScrollingFrameCanvasSize()

		if gui6 and gui4.Visible and not flag2 then
			local y = gui6.CanvasSize.Y.Offset - gui6.AbsoluteSize.Y
			gui6.CanvasPosition = Vector2.new(0, math.max(0, y))
		end
	end

	return slot
end

local function SetNumberOfHotbarSlots(limit)
	if count2 ~= limit then
		local start = count2

		if start > limit then
			for i = start, limit + 1, -1 do
				local slot = slotsByIndex[i]
				if slot then
					slot:MoveToInventory()
					slot:Delete()
				end
			end

			for i = start, limit + 1, -1 do
				local slot = slotsByIndex[i]
				if not slot.Tool then
					slot:Delete()
				end
			end
		else
			for i = start, limit do
				count2 = i
				if slotsByIndex[i] then
					local _ = slotsByIndex[i]
					local tool = slotsByIndex[i].Tool

					local slot = MakeSlot(gui2, i)

					if tool then
						slot:Fill(tool)
					elseif not v5 then
						v5 = slot
					end
				else
					local slot = MakeSlot(gui2, i)

					slot.Frame.Visible = false

					if not v5 then
						v5 = slot
					end
				end
			end
		end
		count2 = limit
		count = 0
		for i = 1, count2 do
			if slotsByIndex[i] and slotsByIndex[i].Tool then
				count += 1
			end
		end

		UpdateBackpackLayout()
	end
end

local function OnChildAdded(child)
	if not gui then
		return
	end
	if not child:IsA("Tool") and not child:IsA("HopperBin") then
		if child:IsA("Humanoid") and child.Parent == currentCharacter then
			currentChild = child
		end
		return
	end

	if child.Parent == currentCharacter then
		lastTime = tick()
	end

	if v6 and child.Parent == currentCharacter then
		DisableActiveHopper() -- inferred equivalent call
	end

	if not childAdded and child.Parent == currentCharacter and not dict[child] then
		local starterGear = localPlayer:FindFirstChild("StarterGear")
		if starterGear and starterGear:FindFirstChild(child.Name) then
			childAdded = true
			for i = (v5 or MakeSlot(gui7)).Index, 1, -1 do
				local slot = slotsByIndex[i]
				local v = i - 1
				if v > 0 then
					local slot2 = slotsByIndex[v]
					slot2:Swap(slot)
				else
					slot:Fill(child)
				end
			end

			for _, tool in pairs(currentCharacter:GetChildren()) do
				if tool:IsA("Tool") and tool ~= child then
					tool.Parent = backpack
				end
			end
			AdjustHotbarFrames()
			return
		end
	end

	local entry = dict[child]
	if entry then
		entry:UpdateEquipView()
	else
		local v = v5 or MakeSlot(gui7)
		v:Fill(child)
		if v.Index <= count2 and not gui4.Visible then
			AdjustHotbarFrames()
		end
		if child:IsA("HopperBin") and child.Active then
			UnequipAllTools() -- inferred equivalent call
			v6 = child
		end
	end

	BackpackScript.BackpackItemAdded:Fire()
end

local function OnChildRemoved(child)
	if not gui then
		return
	end
	if not child:IsA("Tool") and not child:IsA("HopperBin") then
		return
	end

	lastTime = tick()

	local parent = child.Parent
	if parent == currentCharacter or parent == backpack then
		return
	end

	local entry = dict[child]
	if entry then
		entry:Clear()
		if entry.Index > count2 then
			entry:Delete()
		elseif not gui4.Visible then
			AdjustHotbarFrames()
		end
	end

	if child == v6 then
		v6 = nil
	end

	BackpackScript.BackpackItemRemoved:Fire()
	if isInventoryEmpty() then -- inferred equivalent call
		BackpackScript.BackpackEmpty:Fire()
	end
end

local function OnCharacterAdded(character)
	for i = #slotsByIndex, 1, -1 do
		local slot = slotsByIndex[i]
		if slot.Tool then
			slot:Clear()
		end
		if i > count2 then
			slot:Delete()
		end
	end
	v6 = nil

	for _, connection in pairs(connections) do
		connection:disconnect()
	end
	connections = {}

	currentCharacter = character
	table.insert(connections, character.ChildRemoved:connect(OnChildRemoved))
	table.insert(connections, character.ChildAdded:connect(OnChildAdded))
	for _, child in pairs(character:GetChildren()) do
		OnChildAdded(child)
	end

	backpack = localPlayer:WaitForChild("Backpack")
	table.insert(connections, backpack.ChildRemoved:connect(OnChildRemoved))
	table.insert(connections, backpack.ChildAdded:connect(OnChildAdded))
	for _, child in pairs(backpack:GetChildren()) do
		OnChildAdded(child)
	end

	AdjustHotbarFrames()
end

local function OnInputBegan(input, gameProcessed)
	if
		input.UserInputType == Enum.UserInputType.Keyboard
		and not textBoxFocused
		and (currentVisible or input.KeyCode.Value == backspace)
	then
		local fn = functions[input.KeyCode.Value]
		if fn then
			fn(gameProcessed)
		end
	end

	local userInputType = input.UserInputType
	if
		not gameProcessed
		and (userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch)
		and gui4
		and gui4.Visible
	then
		BackpackScript.OpenClose()
	end
end

local function OnUISChanged(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "KeyboardEnabled" or kind == "VREnabled" then
		local v = UserInputService.KeyboardEnabled and not VRService.VREnabled
		for i = 1, count2 do
			slotsByIndex[i]:TurnNumber(v)
		end
	end
end

local currentInput
local lastTime2

local function callback2() end
local vector2 = Vector2.new(0, 0)

function unbindAllGamepadEquipActions()
	ContextActionService:UnbindAction("RBXBackpackHasGamepadFocus")
	ContextActionService:UnbindAction("RBXCloseInventory")
end

local function setHotbarVisibility(visible, hotbarVisibility)
	for i = 1, count2 do
		local slot = slotsByIndex[i]
		if slot and slot.Frame and (hotbarVisibility or slot.Tool) then
			slot.Frame.Visible = visible
		end
	end
end

local function getInputDirection(input)
	local v = 1
	if input.UserInputState == Enum.UserInputState.End then
		v = -1
	end

	if input.KeyCode == Enum.KeyCode.Thumbstick1 then
		local magnitude = input.Position.magnitude

		if magnitude > 0.98 then
			local vector2_2 = Vector2.new(input.Position.x / magnitude, -input.Position.y / magnitude)
			vector2 = vector2_2
		else
			vector2 = Vector2.new(0, 0)
		end
	elseif input.KeyCode == Enum.KeyCode.DPadLeft then
		vector2 = Vector2.new(vector2.x - v * 1, vector2.y)
	elseif input.KeyCode == Enum.KeyCode.DPadRight then
		vector2 = Vector2.new(vector2.x + v * 1, vector2.y)
	elseif input.KeyCode == Enum.KeyCode.DPadUp then
		vector2 = Vector2.new(vector2.x, vector2.y - v * 1)
	elseif input.KeyCode == Enum.KeyCode.DPadDown then
		vector2 = Vector2.new(vector2.x, vector2.y + v * 1)
	else
		vector2 = Vector2.new(0, 0)
	end

	return vector2
end

local function _(_, _, data)
	local inputDirection = getInputDirection(data)

	if inputDirection == Vector2.new(0, 0) then
		return
	end

	local v = math.atan2(inputDirection.y, inputDirection.x) - math.rad(-90)
	if v < 0 then
		v += 2 * math.pi
	end

	local v8 = v / math.rad(45) + 1
	local v9 = math.floor(v8 + 0.5)
	if count2 < v9 then
		v9 = 1
	end

	if v9 > 0 then
		local slot = slotsByIndex[v9]
		if slot and slot.Tool and not slot:IsEquipped() then
			slot:Select()
		end
	else
		UnequipAllTools() -- inferred equivalent call
	end
end

callback = function(_, userInputState, input)
	if userInputState ~= Enum.UserInputState.Begin then
		return
	end

	if
		currentInput
		and (
			currentInput.KeyCode == Enum.KeyCode.ButtonR1 and input.KeyCode == Enum.KeyCode.ButtonL1
			or currentInput.KeyCode == Enum.KeyCode.ButtonL1 and input.KeyCode == Enum.KeyCode.ButtonR1
		)
		and tick() - lastTime2 <= 0.06
	then
		UnequipAllTools() -- inferred equivalent call
		currentInput = input
		lastTime2 = tick()
		return
	end

	currentInput = input
	lastTime2 = tick()

	delay(0.06, function()
		if currentInput ~= input then
			return
		end

		local sign = if input.KeyCode == Enum.KeyCode.ButtonL1 then -1 else 1

		for i = 1, count2 do
			local slot = slotsByIndex[i]
			if not slot then
				return
			end
			if slot:IsEquipped() then
				local v = sign + i
				local flag = false
				if count2 < v then
					v = 1
					flag = true
				elseif v < 1 then
					v = count2
					flag = true
				end

				local previousValue = v
				while not slotsByIndex[v].Tool do
					v += sign
					if v == previousValue then
						return
					end

					if count2 < v then
						v = 1
						flag = true
					elseif v < 1 then
						v = count2
						flag = true
					end
				end

				if flag then
					UnequipAllTools() -- inferred equivalent call
					currentSlot = nil
				else
					slotsByIndex[v]:Select()
				end
				return
			end
		end

		if currentSlot and currentSlot.Tool then
			currentSlot:Select()
			return
		end

		local start = sign == -1 and count2 or 1
		local count = if sign == -1 then 1 else count2
		for i = start, count, sign do
			if slotsByIndex[i].Tool then
				slotsByIndex[i]:Select()
				return
			end
		end
	end)
end

function getGamepadSwapSlot()
	for i = 1, #slotsByIndex do
		if slotsByIndex[i].Frame.BorderSizePixel > 0 then
			return slotsByIndex[i]
		end
	end
end

function changeSlot(slot)
	local gamepadCursorEnabled = GamepadService.GamepadCursorEnabled

	if slot.Frame == GuiService.SelectedCoreObject and not gamepadCursorEnabled then
		local gamepadSwapSlot = getGamepadSwapSlot()

		if gamepadSwapSlot then
			gamepadSwapSlot.Frame.BorderSizePixel = 0
			if gamepadSwapSlot ~= slot then
				slot:Swap(gamepadSwapSlot)
				if gui5 and gui5.SelectionImageObject then
					gui5.SelectionImageObject.Visible = false
				end

				if slot.Index > count2 and not slot.Tool then
					if GuiService.SelectedCoreObject == slot.Frame then
						GuiService.SelectedCoreObject = gamepadSwapSlot.Frame
					end
					slot:Delete()
				end

				if gamepadSwapSlot.Index > count2 and not gamepadSwapSlot.Tool then
					if GuiService.SelectedCoreObject == gamepadSwapSlot.Frame then
						GuiService.SelectedCoreObject = slot.Frame
					end
					gamepadSwapSlot:Delete()
				end
			end
		else
			local size = slot.Frame.Size
			local position = slot.Frame.Position
			slot.Frame:TweenSizeAndPositionInternal(
				size + UDim2.new(0, 10, 0, 10),
				position - UDim2.new(0, 5, 0, 5),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quad,
				0.1,
				true,
				function()
					slot.Frame:TweenSizeAndPositionInternal(
						size,
						position,
						Enum.EasingDirection.In,
						Enum.EasingStyle.Quad,
						0.1,
						true
					)
				end
			)
			slot.Frame.BorderSizePixel = 3
			if gui5 and gui5.SelectionImageObject then
				gui5.SelectionImageObject.Visible = true
			end
		end
	else
		slot:Select()
		if gui5 and gui5.SelectionImageObject then
			gui5.SelectionImageObject.Visible = false
		end
	end
end

function enableGamepadInventoryControl()
	local function callback3(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return
		end

		local gamepadSwapSlot = getGamepadSwapSlot()
		if gamepadSwapSlot then
			local gamepadSwapSlot2 = getGamepadSwapSlot()
			if gamepadSwapSlot2 then
				gamepadSwapSlot2.Frame.BorderSizePixel = 0
			end
			return
		end
		if gui4 and gui4.Visible then
			BackpackScript.OpenClose()
		end
	end

	ContextActionService:BindAction("RBXBackpackHasGamepadFocus", callback2, false, Enum.UserInputType.Gamepad1)
	ContextActionService:BindAction(
		"RBXCloseInventory",
		callback3,
		false,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.ButtonStart
	)

	if not UseGazeSelection() and gui2 then -- inferred equivalent call
		GuiService.SelectedCoreObject = gui2:FindFirstChild("1")
	end
end

function disableGamepadInventoryControl()
	unbindAllGamepadEquipActions()

	for i = 1, count2 do
		local slot = slotsByIndex[i]
		if slot and slot.Frame then
			slot.Frame.BorderSizePixel = 0
		end
	end

	if gui and GuiService.SelectedCoreObject and GuiService.SelectedCoreObject:IsDescendantOf(gui) then
		GuiService.SelectedCoreObject = nil
	end
end

local function bindBackpackHotbarAction() -- 2 equivalent calls inferred from this helper
	if currentVisible and not flag then
		flag = true
		ContextActionService:BindAction(
			"RBXHotbarEquip",
			callback,
			false,
			Enum.KeyCode.ButtonL1,
			Enum.KeyCode.ButtonR1
		)
	end
end

local function unbindBackpackHotbarAction() -- 1 equivalent call inferred from this helper
	disableGamepadInventoryControl()
	flag = false
	ContextActionService:UnbindAction("RBXHotbarEquip")
end

function gamepadDisconnected()
	if not VRService.VREnabled then
		flag3 = false
		disableGamepadInventoryControl()
	end
end

function gamepadConnected()
	if not VRService.VREnabled then
		flag3 = true
		if gui then
			if FFlagStudioDeviceSimVRSwitchFixes then
				GuiService:RemoveSelectionGroup("RBXBackpackSelection")
			end
			GuiService:AddSelectionParent("RBXBackpackSelection", gui)
		end

		if count >= 1 then
			bindBackpackHotbarAction() -- inferred equivalent call
		end

		if gui4 and gui4.Visible then
			enableGamepadInventoryControl()
		end
	end
end

local function setBackpackEnabled(visible)
	visible = visible and v3
	currentVisible = visible
	if gui then
		if FFlagMountCoreGuiBackpack then
			if visible then
				gui.Parent = RobloxGui
			else
				gui.Parent = nil
			end
		else
			gui.Visible = visible
		end
	end

	for _, item in pairs(list) do
		if visible then
			GuiService:AddKey(item)
		else
			GuiService:RemoveKey(item)
		end
	end

	if visible then
		if count >= 1 then
			bindBackpackHotbarAction() -- inferred equivalent call
		end
	else
		unbindBackpackHotbarAction() -- inferred equivalent call
	end
end

local function MakeVRRoundButton(name, image)
	local gui = NewGui("ImageButton", name)
	gui.Size = UDim2.new(0, 40, 0, 40)
	gui.Image = "rbxasset://textures/ui/Keyboard/close_button_background.png"

	local gui8 = NewGui("ImageLabel", "Icon")
	gui8.Size = UDim2.new(0.5, 0, 0.5, 0)
	gui8.Position = UDim2.new(0.25, 0, 0.25, 0)
	gui8.Image = image
	gui8.Parent = gui

	local selectionImageObject = NewGui("ImageLabel", "Selection")
	selectionImageObject.Size = UDim2.new(0.9, 0, 0.9, 0)
	selectionImageObject.Position = UDim2.new(0.05, 0, 0.05, 0)
	selectionImageObject.Image = "rbxasset://textures/ui/Keyboard/close_button_selection.png"
	gui.SelectionImageObject = selectionImageObject

	return gui, gui8, selectionImageObject
end

function BackpackScript.createGui()
	gui = NewGui("Frame", "Backpack")
	if FFlagMountCoreGuiBackpack then
		if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack) then
			gui.Parent = RobloxGui
		end
	else
		gui.Visible = false
		gui.Parent = RobloxGui
	end

	gui2 = NewGui("Frame", "Hotbar")
	gui2.Parent = gui

	for i = 1, count2 do
		local slot = MakeSlot(gui2, i)
		slot.Frame.Visible = false

		if not v5 then
			v5 = slot
		end
	end

	gui3 = NewGui("ImageButton", "OpenInventory")

	gui3.Size = UDim2.new(0, 30, 0, 30)
	gui3.Image = "rbxasset://textures/ui/Backpack/ScrollUpArrow.png"
	gui3.MouseButton1Click:connect(function()
		BackpackScript.OpenClose()
	end)
	gui3.SelectionGained:connect(function()
		gui3.ImageColor3 = color4
	end)
	gui3.SelectionLost:connect(function()
		gui3.ImageColor3 = Color3.new(1, 1, 1)
	end)
	local selectionImageObject = NewGui("Frame", "Selection")
	selectionImageObject.Visible = false
	gui3.SelectionImageObject = selectionImageObject

	vrRoundButton = MakeVRRoundButton("CloseInventory", "rbxasset://textures/ui/Keyboard/close_button_icon.png")
	vrRoundButton.Position = UDim2.new(0, 0, 0, -50)
	vrRoundButton.MouseButton1Click:connect(function()
		if gui4.Visible then
			BackpackScript.OpenClose()
		end
	end)

	local gui8 = NewGui("ImageLabel", "LeftBumper")
	gui8.Size = UDim2.new(0, 40, 0, 40)
	gui8.Position = UDim2.new(0, -gui8.Size.X.Offset, 0.5, -gui8.Size.Y.Offset / 2)

	local gui9 = NewGui("ImageLabel", "RightBumper")
	gui9.Size = UDim2.new(0, 40, 0, 40)
	gui9.Position = UDim2.new(1, 0, 0.5, -gui9.Size.Y.Offset / 2)

	gui4 = NewGui("Frame", "Inventory")
	gui4.BackgroundTransparency = backgroundTransparency
	gui4.BackgroundColor3 = color
	gui4.Active = true
	gui4.Visible = false
	gui4.Parent = gui

	gui5 = NewGui("TextButton", "VRInventorySelector")
	gui5.Position = UDim2.new(0, 0, 0, 0)
	gui5.Size = UDim2.new(1, 0, 1, 0)
	gui5.BackgroundTransparency = 1
	gui5.Text = ""
	gui5.Parent = gui4

	local selectionImageObject2 = NewGui("ImageLabel", "Selector")
	selectionImageObject2.Size = UDim2.new(1, 0, 1, 0)
	selectionImageObject2.Image = "rbxasset://textures/ui/Keyboard/key_selection_9slice.png"
	selectionImageObject2.ScaleType = Enum.ScaleType.Slice
	selectionImageObject2.SliceCenter = Rect.new(12, 12, 52, 52)
	selectionImageObject2.Visible = false
	gui5.SelectionImageObject = selectionImageObject2

	gui6 = NewGui("ScrollingFrame", "ScrollingFrame")
	gui6.Selectable = false
	gui6.CanvasSize = UDim2.new(0, 0, 0, 0)
	gui6.Parent = gui4

	gui7 = NewGui("Frame", "UIGridFrame")
	gui7.Selectable = false
	gui7.Size = UDim2.new(1, -10, 1, 0)
	gui7.Position = UDim2.new(0, 5, 0, 0)
	gui7.Parent = gui6

	uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.CellSize = UDim2.new(0, v, 0, v)
	uiGridLayout.CellPadding = UDim2.new(0, 5, 0, 5)
	uiGridLayout.Parent = gui7

	vrRoundButton2 = MakeVRRoundButton("ScrollUpButton", "rbxasset://textures/ui/Backpack/ScrollUpArrow.png")
	vrRoundButton2.Size = UDim2.new(0, 34, 0, 34)
	vrRoundButton2.Position = UDim2.new(0.5, -vrRoundButton2.Size.X.Offset / 2, 0, 43)
	vrRoundButton2.Icon.Position = vrRoundButton2.Icon.Position - UDim2.new(0, 0, 0, 2)
	vrRoundButton2.MouseButton1Click:connect(function()
		if not gui6 then
			return
		end
		gui6.CanvasPosition = Vector2.new(
			gui6.CanvasPosition.X,
			Clamp(0, gui6.CanvasSize.Y.Offset - gui6.AbsoluteWindowSize.Y, gui6.CanvasPosition.Y - (v + 5)) -- inferred equivalent call
		)
	end)

	vrRoundButton3 = MakeVRRoundButton("ScrollDownButton", "rbxasset://textures/ui/Backpack/ScrollUpArrow.png")
	vrRoundButton3.Rotation = 180
	vrRoundButton3.Icon.Position = vrRoundButton3.Icon.Position - UDim2.new(0, 0, 0, 2)
	vrRoundButton3.Size = UDim2.new(0, 34, 0, 34)
	vrRoundButton3.Position = UDim2.new(0.5, -vrRoundButton3.Size.X.Offset / 2, 1, -vrRoundButton3.Size.Y.Offset - 3)
	vrRoundButton3.MouseButton1Click:connect(function()
		if not gui6 then
			return
		end
		gui6.CanvasPosition = Vector2.new(
			gui6.CanvasPosition.X,
			Clamp(0, gui6.CanvasSize.Y.Offset - gui6.AbsoluteWindowSize.Y, gui6.CanvasPosition.Y + (v + 5)) -- inferred equivalent call
		)
	end)

	gui6.Changed:connect(function(kind)
		if not gui6 then
			return
		end
		if kind == "AbsoluteWindowSize" or kind == "CanvasPosition" or kind == "CanvasSize" then
			local visible = gui6.CanvasPosition.Y ~= 0
			local visible2 = gui6.CanvasPosition.Y < gui6.CanvasSize.Y.Offset - gui6.AbsoluteWindowSize.Y

			vrRoundButton2.Visible = visible
			vrRoundButton3.Visible = visible2
		end
	end)

	UpdateBackpackLayout()

	local frame = Create("Frame")({
		Name = "GamepadHintsFrame",
		Size = UDim2.new(0, gui2.Size.X.Offset, 0, if v2 then 95 else 60),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
	})

	local function addGamepadHint(p, p2, text)
		local frame2 = Create("Frame")({
			Name = "HintFrame",
			Size = UDim2.new(1, 0, 1, -5),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			Parent = frame,
		})

		Create("ImageLabel")({
			Name = "HintImage",
			Size = v2 and UDim2.new(0, 90, 0, 90) or UDim2.new(0, 60, 0, 60),
			BackgroundTransparency = 1,
			Image = v2 and p2 or p,
			Parent = frame2,
		})

		local textLabel = Create("TextLabel")({
			Name = "HintText",
			Position = UDim2.new(0, if v2 then 100 else 70, 0, 0),
			Size = UDim2.new(1, -(v2 and 100 or 70), 1, 0),
			Font = Enum.Font.SourceSansBold,
			FontSize = v2 and Enum.FontSize.Size36 or Enum.FontSize.Size24,
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Parent = frame2,
		})
		local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
		uiTextSizeConstraint.Parent = textLabel
		uiTextSizeConstraint.MaxTextSize = textLabel.TextSize
	end

	local function resizeGamepadHintsFrame()
		if not gui2 or not gui4 then
			return
		end
		frame.Size = UDim2.new(gui2.Size.X.Scale, gui2.Size.X.Offset, 0, if v2 then 95 else 60)
		frame.Position = UDim2.new(
			gui2.Position.X.Scale,
			gui2.Position.X.Offset,
			gui4.Position.Y.Scale,
			gui4.Position.Y.Offset - frame.Size.Y.Offset
		)

		local sum = 0

		local children = frame:GetChildren()

		for i = 1, #children do
			children[i].Size = UDim2.new(1, 0, 1, -5)
			children[i].Position = UDim2.new(0, 0, 0, 0)

			sum += children[i].HintText.Position.X.Offset + children[i].HintText.TextBounds.X
		end

		local ratio = (frame.AbsoluteSize.X - sum) / (#children - 1)
		for i = 1, #children do
			children[i].Position = i == 1 and UDim2.new(0, 0, 0, 0) or UDim2.new(
				0,
				children[i - 1].Position.X.Offset + children[i - 1].Size.X.Offset + ratio,
				0,
				0
			)

			children[i].Size = UDim2.new(
				0,
				children[i].HintText.Position.X.Offset + children[i].HintText.TextBounds.X,
				1,
				-5
			)
		end
	end

	addGamepadHint(
		"rbxasset://textures/ui/Controls/DesignSystem/ButtonX.png",
		"rbxasset://textures/ui/Controls/DesignSystem/ButtonX@2x.png",
		"Remove From Hotbar"
	)
	addGamepadHint(
		"rbxasset://textures/ui/Controls/DesignSystem/ButtonA.png",
		"rbxasset://textures/ui/Controls/DesignSystem/ButtonA@2x.png",
		"Select/Swap"
	)
	addGamepadHint(
		"rbxasset://textures/ui/Controls/DesignSystem/ButtonB.png",
		"rbxasset://textures/ui/Controls/DesignSystem/ButtonB@2x.png",
		"Close Backpack"
	)

	local gui10 = NewGui("Frame", "Search")

	gui10.BackgroundColor3 = color5
	gui10.BackgroundTransparency = backgroundTransparency3
	gui10.Size = UDim2.new(0, 190, 0, 30)
	gui10.Position = UDim2.new(1, -gui10.Size.X.Offset - 5, 0, 5)
	gui10.Parent = gui4

	local gui11 = NewGui("TextBox", "TextBox")
	gui11.Text = text
	gui11.ClearTextOnFocus = false
	gui11.FontSize = Enum.FontSize.Size24
	gui11.TextXAlignment = Enum.TextXAlignment.Left
	gui11.Size = gui10.Size - UDim2.new(0, 0, 0, 0)
	gui11.Position = UDim2.new(0, 0, 0, 0)
	gui11.Parent = gui10

	local gui12 = NewGui("TextButton", "X")
	gui12.Text = "x"
	gui12.TextColor3 = color3
	gui12.FontSize = Enum.FontSize.Size24
	gui12.TextYAlignment = Enum.TextYAlignment.Bottom
	gui12.BackgroundColor3 = color5
	gui12.BackgroundTransparency = 0
	gui12.Size = UDim2.new(
		0,
		gui10.Size.Y.Offset - 10,
		0,
		gui10.Size.Y.Offset - 10
	)
	gui12.Position = UDim2.new(1, -gui12.Size.X.Offset - 10, 0.5, -gui12.Size.Y.Offset / 2)
	gui12.ZIndex = 0
	gui12.Visible = false
	gui12.BorderSizePixel = 0
	gui12.Parent = gui10

	local function search()
		local set = {}
		for match in gui11.Text:gmatch("%S+") do
			set[match:lower()] = true
		end

		local list = {}
		for i = count2 + 1, #slotsByIndex do
			local slot = slotsByIndex[i]
			local result = slot:CheckTerms(set)
			table.insert(list, { slot, result })
			slot.Frame.Visible = false
			slot.Frame.Parent = gui4
		end

		table.sort(list, function(a, b)
			return a[2] > b[2]
		end)
		flag2 = true

		local count = 0
		for _, item in ipairs(list) do
			local entry, entry2 = item[1], item[2]
			if entry2 > 0 then
				entry.Frame.Visible = true
				entry.Frame.Parent = gui7
				entry.Frame.LayoutOrder = count2 + count
				count += 1
			end
		end

		if gui6 then
			gui6.CanvasPosition = Vector2.new(0, 0)
		end
		UpdateScrollingFrameCanvasSize()

		gui12.ZIndex = 3
	end

	local function clearResults()
		if gui12.ZIndex > 0 then
			flag2 = false
			for i = count2 + 1, #slotsByIndex do
				local slot = slotsByIndex[i]
				slot.Frame.LayoutOrder = slot.Index
				slot.Frame.Parent = gui7
				slot.Frame.Visible = true
			end
			gui12.ZIndex = 0
		end
		UpdateScrollingFrameCanvasSize()
	end

	local function reset() -- 2 equivalent calls inferred from this helper
		clearResults()
		gui11.Text = text
	end

	local function onChanged(kind: string)
		if kind == "Text" then
			local guiText = gui11.Text
			if guiText == "" then
				clearResults()
			elseif guiText ~= text then
				search()
			end
			gui12.Visible = guiText ~= "" and guiText ~= text
		end
	end

	local function onFocused()
		if gui11.Text == text then
			gui11.Text = ""
		end
	end

	local function focusLost(enterPressed)
		if enterPressed then
			search()
		elseif gui11.Text == "" then
			gui11.Text = text
		end
	end

	gui11.Focused:connect(onFocused)
	gui12.MouseButton1Click:connect(reset)
	gui11.Changed:connect(onChanged)
	gui11.FocusLost:connect(focusLost)

	table.insert(
		connections2,
		BackpackScript.StateChanged.Event:connect(function(modal)
			gui12.Modal = modal
			if not modal then
				reset() -- inferred equivalent call
			end
		end)
	)

	functions[Enum.KeyCode.Escape.Value] = function(flag)
		if flag then
			reset() -- inferred equivalent call
		elseif gui4 and gui4.Visible then
			BackpackScript.OpenClose()
		end
	end

	local function detectGamepad(lastInputType)
		if lastInputType == Enum.UserInputType.Gamepad1 and not VRService.VREnabled then
			gui10.Visible = false
		else
			gui10.Visible = true
		end
	end
	table.insert(connections2, UserInputService.LastInputTypeChanged:connect(detectGamepad))

	local function callback3(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return
		end
		if not GuiService.SelectedCoreObject then
			return
		end

		for i = 1, count2 do
			if slotsByIndex[i].Frame == GuiService.SelectedCoreObject and slotsByIndex[i].Tool then
				slotsByIndex[i]:MoveToInventory()
				return
			end
		end
	end

	local function openClose()
		if not gui4 then
			return
		end
		if not next(frameSet) then
			gui4.Visible = not gui4.Visible
			local visible = gui4.Visible
			AdjustHotbarFrames()
			gui2.Active = not gui2.Active
			for i = 1, count2 do
				slotsByIndex[i]:SetClickability(not visible)
			end
		end

		if gui4.Visible then
			if flag3 then
				if set[UserInputService:GetLastInputType()] then
					resizeGamepadHintsFrame()
					frame.Visible = true
				end
				enableGamepadInventoryControl()
			end
		else
			if flag3 then
				frame.Visible = false
			end
			disableGamepadInventoryControl()
		end

		if gui4.Visible then
			ContextActionService:BindAction("RBXRemoveSlot", callback3, false, Enum.KeyCode.ButtonX)
		else
			ContextActionService:UnbindAction("RBXRemoveSlot")
		end

		BackpackScript.IsOpen = gui4.Visible
		BackpackScript.StateChanged:Fire(gui4.Visible)
	end

	functions[backquote] = function()
		if GuiService.MenuIsOpen then
			return
		end

		openClose()
	end
	BackpackScript.OpenClose = openClose

	while not localPlayer do
		wait()
		localPlayer = Players.LocalPlayer
	end

	table.insert(connections2, localPlayer.CharacterAdded:connect(OnCharacterAdded))
	if localPlayer.Character then
		OnCharacterAdded(localPlayer.Character)
	end

	for i = 0, 9 do
		table.insert(list, tostring(i))
	end
	table.insert(list, "`")

	table.insert(connections2, UserInputService.InputBegan:connect(OnInputBegan))

	table.insert(
		connections2,
		UserInputService.TextBoxFocused:connect(function()
			textBoxFocused = true
		end)
	)

	table.insert(
		connections2,
		UserInputService.TextBoxFocusReleased:connect(function()
			textBoxFocused = false
		end)
	)

	functions[backspace] = function()
		if v6 then
			UnequipAllTools() -- inferred equivalent call
		end
	end

	table.insert(connections2, UserInputService.Changed:connect(OnUISChanged))
	OnUISChanged("KeyboardEnabled") -- inferred equivalent call

	if UserInputService:GetGamepadConnected(Enum.UserInputType.Gamepad1) then
		gamepadConnected()
	end
	table.insert(
		connections2,
		UserInputService.GamepadConnected:connect(function(gamepad)
			if gamepad == Enum.UserInputType.Gamepad1 then
				gamepadConnected()
			end
		end)
	)

	table.insert(
		connections2,
		UserInputService.GamepadDisconnected:connect(function(gamepad)
			if gamepad == Enum.UserInputType.Gamepad1 then
				gamepadDisconnected()
			end
		end)
	)

	if defineFastFlag then
		table.insert(
			connections2,
			SettingsShowSignal:connect(function(flag)
				if flag then
					if BackpackScript.IsHotbarVisible then
						AdjustHotbarFrames(true)
					end
				else
					AdjustHotbarFrames(false)
				end
			end)
		)
	end

	table.insert(
		connections2,
		GuiService.MenuOpened:Connect(function()
			if
				BackpackScript.IsOpen
				and (
					not isInExperienceUIVREnabled
					or InExperienceUIVRIXP:isMovePanelToCenter()
					or not VRService.VREnabled
				)
			then
				BackpackScript.OpenClose()
			end
		end)
	)

	table.insert(
		connections2,
		InExperienceAppChatModal.default.visibilitySignal.Event:Connect(function(flag)
			if flag and BackpackScript.IsOpen then
				BackpackScript.OpenClose()
			end
		end)
	)

	local function OnPreferredTransparencyChanged()
		local preferredTransparency = UserGameSettings.PreferredTransparency

		backgroundTransparency = 0.5 * UserGameSettings.PreferredTransparency
		if gui4 then
			gui4.BackgroundTransparency = backgroundTransparency
		end

		backgroundTransparency2 = 0.5 * preferredTransparency
		for _, slot in ipairs(slotsByIndex) do
			slot.Frame.BackgroundTransparency = backgroundTransparency2
		end

		backgroundTransparency3 = 0.15 * UserGameSettings.PreferredTransparency
		gui10.BackgroundTransparency = backgroundTransparency3
	end
	table.insert(
		connections2,
		UserGameSettings:GetPropertyChangedSignal("PreferredTransparency"):connect(OnPreferredTransparencyChanged)
	)
end

function BackpackScript.destroyGui()
	for _, connection in pairs(connections2) do
		connection:disconnect()
	end
	table.clear(connections2)

	for _, connection in pairs(connections) do
		connection:disconnect()
	end
	table.clear(connections)

	ContextActionService:UnbindAction("RBXHotbarEquip")
	ContextActionService:UnbindAction("RBXRemoveSlot")
	unbindAllGamepadEquipActions()

	for i = #slotsByIndex, 1, -1 do
		local slot = slotsByIndex[i]
		if slot.Tool then
			slot:Clear()
		end
	end
	table.clear(slotsByIndex)
	table.clear(dict)
	table.clear(functions)
	table.clear(frameSet)
	table.clear(list)

	if gui then
		gui:Destroy()
		gui = nil
	end

	gui2 = nil
	gui3 = nil
	vrRoundButton = nil
	gui4 = nil
	gui5 = nil
	gui6 = nil
	gui7 = nil
	uiGridLayout = nil
	vrRoundButton2 = nil
	vrRoundButton3 = nil

	currentCharacter = nil
	currentChild = nil
	backpack = nil
	v5 = nil
	count = 0
	v6 = nil
	childAdded = false
	currentVisible = false
	textBoxFocused = false
	flag2 = false
	flag3 = false
	flag = false
	lastTime = 0
	currentSlot = nil
	BackpackScript.OpenClose = nil
	BackpackScript.IsOpen = false
	BackpackScript.IsHotbarVisible = false
end

function BackpackScript:TopbarEnabledChanged(topBarCoreGuiEnabled)
	v3 = topBarCoreGuiEnabled
	setBackpackEnabled(StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack))
end

if FFlagTopBarSignalizeSetCores then
	BackpackScript.disposeEffect = Signals.createEffect(function(p)
		local getTopBarStore = InExperienceTopBar.Stores.GetTopBarStore
		if getTopBarStore then
			BackpackScript:TopbarEnabledChanged(getTopBarStore(p).getTopBarCoreGuiEnabled(p))
		end
	end)
end

local Features = System.Features
local lifecycle = Features.registerLifecycle(Features.FeatureName.Backpack, {
	defaultVisible = false,
	coreGuiType = Enum.CoreGuiType.Backpack,
})
local lifecycle2 = lifecycle.lifecycle

lifecycle2:onEnabledChanged(function(visible)
	if visible then
		BackpackScript.createGui()
	else
		BackpackScript.destroyGui()
	end
	setBackpackEnabled(visible)
end)

lifecycle2:onVisibilityChanged(function(p)
	if BackpackScript.OpenClose and BackpackScript.IsOpen ~= p then
		BackpackScript.OpenClose()
	end

	return BackpackScript.IsOpen
end)

BackpackScript.StateChanged.Event:connect(function(visible)
	if lifecycle2 then
		lifecycle2.setVisible(visible)
	end
end)

return BackpackScript