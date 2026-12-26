local color = Color3.new(0.35, 0.55, 0.35)
local color2 = Color3.new(0.15, 0.35, 0.15)
local white = Color3.new(1, 1, 1)
local white2 = Color3.new(1, 1, 1)
local white3 = Color3.new(1, 1, 1)

local udim = UDim2.new(0, 0, 0, 0)

local udim_2 = UDim2.new(1, -18, 0, 2)
local udim_3 = UDim2.new(0, 16, 0, 16)

local udim_4 = UDim2.new(1, -100, 0, 0)
local udim_5 = UDim2.new(0, 100, 0, 20)

local CoreGui = game:GetService("CoreGui")

local function __StyleAndSizeButton(button) -- 1 equivalent call inferred from this helper
	button.TextXAlignment = Enum.TextXAlignment.Center
	button.TextColor3 = white
	button.BackgroundTransparency = 1
	button.BorderColor3 = white3
	button.BorderSizePixel = 1

	button.Position = udim_2
	button.Size = udim_3
end

local function __StyleAndSizeLabel(textLabel) -- 2 equivalent calls inferred from this helper
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextColor3 = white
	textLabel.BackgroundTransparency = 1

	textLabel.Position = UDim2.new(0, 5, 0, 0)
	textLabel.Size = UDim2.new(1, -10, 1, 0)
end

local function __StyleRowCellFrame(frame) -- 3 equivalent calls inferred from this helper
	frame.BorderColor3 = white2
	frame.BorderSizePixel = 1
	frame.BackgroundTransparency = 0.6
end

local class = {}
class.__index = class

function class.new(treeViewItem)
	local self = {}
	setmetatable(self, class)

	self._treeViewItem = treeViewItem

	self._expanded = true
	self._expansionToggleCallback = nil

	self._frame = Instance.new("Frame")
	self._frame.Name = "MemoryAnalyzerRowClassFrame"
	self._frame.BackgroundTransparency = 1

	self._buttonFrame = Instance.new("Frame")
	self._buttonFrame.Name = "ButtonFrame"
	self._buttonFrame.Parent = self._frame
	self._buttonFrame.Position = udim
	local xOffset = (1 + treeViewItem:getStackDepth()) * 20
	self._buttonFrame.Size = UDim2.new(0, xOffset, 0, 20)
	__StyleRowCellFrame(self._buttonFrame) -- inferred equivalent call

	self._button = Instance.new("TextButton")
	self._button.Name = "Button"
	self._button.Parent = self._buttonFrame
	__StyleAndSizeButton(self._button) -- inferred equivalent call

	self._button.MouseButton1Click:connect(function()
		self:__toggleExpansion()
	end)

	self:__updateButtonState()

	self._labelFrame = Instance.new("Frame")
	self._labelFrame.Name = "LabelFrame"
	self._labelFrame.Parent = self._frame

	self._labelFrame.Position = UDim2.new(0, xOffset, 0, 0)
	self._labelFrame.Size = UDim2.new(1, -xOffset - 100, 0, 20)
	__StyleRowCellFrame(self._labelFrame) -- inferred equivalent call

	self._labelTextLabel = Instance.new("TextLabel")
	self._labelTextLabel.Name = "Label"
	self._labelTextLabel.Parent = self._labelFrame
	__StyleAndSizeLabel(self._labelTextLabel) -- inferred equivalent call

	self._labelTextLabel.Text = treeViewItem:getLabel()

	self._valueFrame = Instance.new("Frame")
	self._valueFrame.Name = "ValueFrame"
	self._valueFrame.Parent = self._frame
	self._valueFrame.Position = udim_4
	self._valueFrame.Size = udim_5
	__StyleRowCellFrame(self._valueFrame) -- inferred equivalent call

	self._valueTextLabel = Instance.new("TextLabel")
	self._valueTextLabel.Name = "Value"
	self._valueTextLabel.Parent = self._valueFrame
	__StyleAndSizeLabel(self._valueTextLabel) -- inferred equivalent call

	self._valueHasBeenNonZero = false
	self:updateValue()

	return self
end

function class:isExpanded()
	return self._expanded
end

function class:valueHasBeenNonZero()
	return self._valueHasBeenNonZero
end

function class:setExpansionToggleCallback(expansionToggleCallback)
	self._expansionToggleCallback = expansionToggleCallback
end

function class:__toggleExpansion()
	self._expanded = not self._expanded
	self:__updateButtonState()
	if self._expansionToggleCallback ~= nil then
		self._expansionToggleCallback()
	end
end

function class:__updateButtonState()
	local children = self._treeViewItem:getChildren()
	if #children == 0 then
		self._button.Visible = false
	else
		self._button.Visible = true
		if self._expanded then
			self._button.Text = "-"
		else
			self._button.Text = "+"
		end
	end
end

function class:updateValue()
	local value = self._treeViewItem:getValue()

	if value >= 0.001 then
		self._valueHasBeenNonZero = true
	end

	self._valueTextLabel.Text = string.format("%.3f", self._treeViewItem:getValue())
end

function class:setZIndex(zIndex)
	self._frame.ZIndex = zIndex
	self._labelTextLabel.ZIndex = zIndex
	self._valueTextLabel.ZIndex = zIndex
end

function class:setRowValue(rowValue)
	self._valueTextLabel.Text = string.format("%.3f", rowValue)
end

function class:getFrame()
	return self._frame
end

function class:setRowNumber(rowNumber)
	if rowNumber % 2 == 1 then
		self._buttonFrame.BackgroundColor3 = color
		self._labelFrame.BackgroundColor3 = color
		self._valueFrame.BackgroundColor3 = color
	else
		self._buttonFrame.BackgroundColor3 = color2
		self._labelFrame.BackgroundColor3 = color2
		self._valueFrame.BackgroundColor3 = color2
	end
end

local BaseMemoryAnalyzer = {}
BaseMemoryAnalyzer.__index = BaseMemoryAnalyzer

BaseMemoryAnalyzer.Indent = string.rep(" ", 4)

function BaseMemoryAnalyzer.new(parent)
	local self = {}
	setmetatable(self, BaseMemoryAnalyzer)

	self._frame = Instance.new("Frame")
	self._frame.Name = "MemoryAnalyzerClassFrame"
	self._frame.ZIndex = parent.ZIndex
	self._frame.BackgroundTransparency = 1

	self._rowsByTreeViewItem = {}

	self._layoutDirty = false

	self._heightChangedCallback = nil
	self._heightInPix = 0

	self._frame.Parent = parent

	return self
end

function BaseMemoryAnalyzer:getMemoryUsageTree()
	return nil
end

function BaseMemoryAnalyzer:setHeightChangedCallback(heightChangedCallback)
	self._heightChangedCallback = heightChangedCallback
end

function BaseMemoryAnalyzer:__getOrMakeRowForTreeViewItem(memoryUsageTree)
	if self._rowsByTreeViewItem[memoryUsageTree] == nil then
		local row = class.new(memoryUsageTree)
		row:setExpansionToggleCallback(function()
			self:__layoutRows()
		end)
		local frame = row:getFrame()
		frame.Parent = self._frame

		self._rowsByTreeViewItem[memoryUsageTree] = row
		self._layoutDirty = true
	end
	return self._rowsByTreeViewItem[memoryUsageTree]
end

function BaseMemoryAnalyzer:__recursiveUpdateStatValue(memoryUsageTree)
	local result = self:__getOrMakeRowForTreeViewItem(memoryUsageTree)
	result:updateValue()

	local children = memoryUsageTree:getChildren()
	for _, child in ipairs(children) do
		self:__recursiveUpdateStatValue(child)
	end
end

function BaseMemoryAnalyzer:renderUpdates()
	local memoryUsageTree = self:getMemoryUsageTree()
	if memoryUsageTree ~= nil then
		self:__recursiveUpdateStatValue(memoryUsageTree)
	end

	if self._layoutDirty then
		self:__layoutRows()
	end
end

function BaseMemoryAnalyzer:__layoutRows()
	self._layoutDirty = false
	self._heightInPix = 0

	local memoryUsageTree = self:getMemoryUsageTree()
	if memoryUsageTree ~= nil then
		self:__recursiveLayoutTreeViewItem(self:getMemoryUsageTree(), true)
	end

	self._frame.Size = UDim2.new(1, 0, 0, self._heightInPix)
	self._frame.Position = UDim2.new(0, 0, 0, 0)

	if self._heightChangedCallback then
		self._heightChangedCallback(self._heightInPix)
	end
end

function BaseMemoryAnalyzer:__recursiveLayoutTreeViewItem(memoryUsageTree, p)
	local result = self:__getOrMakeRowForTreeViewItem(memoryUsageTree)
	local frame = result:getFrame()

	p = p and result:valueHasBeenNonZero()

	if p then
		frame.Visible = true
		frame.Size = UDim2.new(1, 0, 0, 20)
		frame.Position = UDim2.new(0, 0, 0, self._heightInPix)
		result:setZIndex(self._frame.ZIndex)
		result:setRowNumber(self._heightInPix / 20)

		self._heightInPix += 20
	else
		frame.Visible = false
	end

	local children = memoryUsageTree:getChildren()
	for _, child in ipairs(children) do
		self:__recursiveLayoutTreeViewItem(child, result:isExpanded() and p)
	end
end

function BaseMemoryAnalyzer:getHeightInPix()
	return self._heightInPix
end

return BaseMemoryAnalyzer