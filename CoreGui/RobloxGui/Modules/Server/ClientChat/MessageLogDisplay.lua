local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserRemoveMessageOnTextFilterFailures")
end)
local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)
local v2 = success2 and result2

local MessageLogDisplay = {}
MessageLogDisplay.ScrollBarThickness = 4

local Chat = game:GetService("Chat")
local ClientChatModules = Chat:WaitForChild("ClientChatModules")
local parent = script.Parent
local MessageLabelCreator = require(parent:WaitForChild("MessageLabelCreator"))
local CurveUtil = require(parent:WaitForChild("CurveUtil"))

local ChatSettings = require(ClientChatModules:WaitForChild("ChatSettings"))

local messageLabelCreator = MessageLabelCreator.new()

local class = {}
class.__index = class

local function CreateGuiObjects()
	local frame = Instance.new("Frame")
	frame.Selectable = false
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1

	local scroller = Instance.new("ScrollingFrame")
	scroller.Selectable = ChatSettings.GamepadNavigationEnabled
	scroller.Name = "Scroller"
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.Position = UDim2.new(0, 0, 0, 3)
	scroller.Size = UDim2.new(1, -4, 1, -6)
	scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroller.ScrollBarThickness = MessageLogDisplay.ScrollBarThickness
	scroller.Active = true
	scroller.Parent = frame

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = scroller

	return frame, scroller, uiListLayout
end

function class:Destroy()
	self.GuiObject:Destroy()
	self.Destroyed = true
end

function class:SetActive(visible)
	self.GuiObject.Visible = visible
end

function class:UpdateMessageFiltered(p)
	local found
	local i = 1
	local messageObjectLog = self.MessageObjectLog

	while i <= #messageObjectLog do
		local entry = messageObjectLog[i]

		if entry.ID == p.ID then
			found = entry
			break
		end

		i += 1
	end

	if found then
		if v then
			if p.Message == "" then
				self:RemoveMessageAtIndex(i)
			else
				found.UpdateTextFunction(p)
				self:PositionMessageLabelInWindow(found, i)
			end
		else
			found.UpdateTextFunction(p)
			self:PositionMessageLabelInWindow(found, i)
		end
	end
end

function class:RefreshMessagePlacement(p)
	local found
	local i = 1
	local messageObjectLog = self.MessageObjectLog

	while i <= #messageObjectLog do
		local entry = messageObjectLog[i]

		if entry.ID == p.ID then
			found = entry
			break
		end

		i += 1
	end

	if found then
		self:PositionMessageLabelInWindow(found, i)
	end
end

function class:AddMessage(message)
	self:WaitUntilParentedCorrectly()

	local data = if v2
		then messageLabelCreator:CreateMessageLabel_Chat(message, self.CurrentChannelName, function()
			self:RefreshMessagePlacement(message)
		end)
		else messageLabelCreator:CreateMessageLabel(message, self.CurrentChannelName)

	if data == nil then
		return
	end

	table.insert(self.MessageObjectLog, data)
	self:PositionMessageLabelInWindow(data, #self.MessageObjectLog)
end

function class:RemoveMessageAtIndex(index)
	self:WaitUntilParentedCorrectly()

	local instance = self.MessageObjectLog[index]

	if instance then
		instance:Destroy()
		table.remove(self.MessageObjectLog, index)
	end
end

function class:AddMessageAtIndex(p, index)
	local data = if v2
		then messageLabelCreator:CreateMessageLabel_Chat(p, self.CurrentChannelName, function()
			self:RefreshMessagePlacement(p)
		end)
		else messageLabelCreator:CreateMessageLabel(p, self.CurrentChannelName)

	if data == nil then
		return
	end

	table.insert(self.MessageObjectLog, index, data)

	self:PositionMessageLabelInWindow(data, index)
end

function class:RemoveLastMessage()
	self:WaitUntilParentedCorrectly()

	local instance = self.MessageObjectLog[1]

	instance:Destroy()
	table.remove(self.MessageObjectLog, 1)
end

function class:IsScrolledDown(): boolean
	local offset = self.Scroller.CanvasSize.Y.Offset
	local y = self.Scroller.AbsoluteWindowSize.Y
	local y2 = self.Scroller.CanvasPosition.Y

	return offset < y or offset - y2 <= y + 5
end

function class:UpdateMessageTextHeight(data)
	local baseFrame = data.BaseFrame
	for i = 1, 10 do
		if data.BaseMessage.TextFits then
			break
		end

		local x = self.Scroller.AbsoluteSize.X - i
		baseFrame.Size = UDim2.new(1, 0, 0, data.GetHeightFunction(x))
	end
end

function class:PositionMessageLabelInWindow(data, p: number)
	self:WaitUntilParentedCorrectly()

	local isScrolledDown = self:IsScrolledDown()

	local baseFrame = data.BaseFrame

	local layoutOrder = 1
	if self.MessageObjectLog[p - 1] then
		if p == #self.MessageObjectLog then
			layoutOrder = self.MessageObjectLog[p - 1].BaseFrame.LayoutOrder + 1
		else
			layoutOrder = self.MessageObjectLog[p - 1].BaseFrame.LayoutOrder
		end
	end
	baseFrame.LayoutOrder = layoutOrder

	baseFrame.Size = UDim2.new(1, 0, 0, data.GetHeightFunction(self.Scroller.AbsoluteSize.X))
	baseFrame.Parent = self.Scroller

	if data.BaseMessage then
		self:UpdateMessageTextHeight(data)
	end

	if isScrolledDown then
		self.Scroller.CanvasPosition = Vector2.new(
			0,
			math.max(0, self.Scroller.CanvasSize.Y.Offset - self.Scroller.AbsoluteSize.Y)
		)
	end
end

function class:ReorderAllMessages()
	self:WaitUntilParentedCorrectly()

	if self.GuiObject.AbsoluteSize.Y < 1 then return end

	local canvasPosition = self.Scroller.CanvasPosition
	local isScrolledDown = self:IsScrolledDown()

	for _, data in pairs(self.MessageObjectLog) do
		self:UpdateMessageTextHeight(data)
	end

	if isScrolledDown then
		self.Scroller.CanvasPosition = Vector2.new(
			0,
			math.max(0, self.Scroller.CanvasSize.Y.Offset - self.Scroller.AbsoluteSize.Y)
		)
	else
		self.Scroller.CanvasPosition = canvasPosition
	end
end

function class:Clear()
	for _, instance in pairs(self.MessageObjectLog) do
		instance:Destroy()
	end
	self.MessageObjectLog = {}
end

function class:SetCurrentChannelName(currentChannelName)
	self.CurrentChannelName = currentChannelName
end

function class:FadeOutBackground(_) end

function class:FadeInBackground(_) end

function class:FadeOutText(p)
	for i = 1, #self.MessageObjectLog do
		if self.MessageObjectLog[i].FadeOutFunction then
			self.MessageObjectLog[i].FadeOutFunction(p, CurveUtil)
		end
	end
end

function class:FadeInText(p)
	for i = 1, #self.MessageObjectLog do
		if self.MessageObjectLog[i].FadeInFunction then
			self.MessageObjectLog[i].FadeInFunction(p, CurveUtil)
		end
	end
end

function class:Update(p)
	for i = 1, #self.MessageObjectLog do
		if self.MessageObjectLog[i].UpdateAnimFunction then
			self.MessageObjectLog[i].UpdateAnimFunction(p, CurveUtil)
		end
	end
end

function class:WaitUntilParentedCorrectly()
	while not self.GuiObject:IsDescendantOf(game:GetService("Players").LocalPlayer) do
		self.GuiObject.AncestryChanged:wait()
	end
end

function MessageLogDisplay.new()
	local messageLogDisplay = setmetatable({}, class)
	messageLogDisplay.Destroyed = false

	messageLogDisplay.GuiObject, messageLogDisplay.Scroller, messageLogDisplay.Layout = CreateGuiObjects()

	messageLogDisplay.MessageObjectLog = {}

	messageLogDisplay.Name = "MessageLogDisplay"
	messageLogDisplay.GuiObject.Name = "Frame_" .. messageLogDisplay.Name

	messageLogDisplay.CurrentChannelName = ""

	messageLogDisplay.GuiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		spawn(function() messageLogDisplay:ReorderAllMessages() end)
	end)

	local isScrolledDown = true

	messageLogDisplay.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		local absoluteContentSize = messageLogDisplay.Layout.AbsoluteContentSize
		messageLogDisplay.Scroller.CanvasSize = UDim2.new(0, 0, 0, absoluteContentSize.Y)
		if isScrolledDown then
			local absoluteWindowSize = messageLogDisplay.Scroller.AbsoluteWindowSize
			messageLogDisplay.Scroller.CanvasPosition = Vector2.new(0, absoluteContentSize.Y - absoluteWindowSize.Y)
		end
	end)

	messageLogDisplay.Scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		isScrolledDown = messageLogDisplay:IsScrolledDown()
	end)

	return messageLogDisplay
end

return MessageLogDisplay