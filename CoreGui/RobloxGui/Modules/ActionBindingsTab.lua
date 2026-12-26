local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local color = Color3.new(0.1, 0, 0)
local black = Color3.new(0, 0, 0)

local _ = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
local _ = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, true, 0)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local currentScrollingFrame
local buttonRowsByInputType = {}
local inputTypesByButtonRow = {}
local guiObjects = {}
local dict = {}
local inputTypesByEmptyRow = {}
local inputTypesByEmptyRow2 = {}
local emptyRowsByInputType = {}
local byInputType = {}

local flag = true

local _ = {
	BoundInputType = 3,
	TableHeader = 2,
	BoundAction = 1,
}

local function sortInputTypeRows(a, b): boolean
	local inputType = inputTypesByButtonRow[a]
	local inputType2 = inputTypesByButtonRow[b]
	return tostring(inputType) < tostring(inputType2)
end

local function sortActionRows(a, b): boolean
	local entry = dict[a]
	local entry2 = dict[b]
	if entry and entry2 then
		local inputType = inputTypesByEmptyRow[a]
		local inputType2 = inputTypesByEmptyRow[b]
		if inputType ~= inputType2 then
			return tostring(inputType) < tostring(inputType2)
		end
		if entry.isCore and not entry2.isCore then
			return true
		elseif not entry.isCore and entry2.isCore then
			return false
		end
		local stackOrder = entry.stackOrder
		local stackOrder2 = entry2.stackOrder
		if stackOrder and stackOrder2 then
			return stackOrder > stackOrder2
		end
		return true
	end

	return true
end

local function createEmptyRow(name, value: number?)
	local frame = Create("Frame")({
		Name = name,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Size = UDim2.new(1, 0, 0, value or 0),
	})
	Create("UIListLayout")({
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = frame,
	})
	return frame
end

local function createButtonRow(name, value: number?)
	local textButton = Create("TextButton")({
		Name = name,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Text = "",
		Size = UDim2.new(1, 0, 0, value or 0),
	})
	Create("UIListLayout")({
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = textButton,
	})
	return textButton
end

local function createEmptyColumn(parent, name)
	local frame = Create("Frame")({
		Name = name,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 6,
		ClipsDescendants = true,
		Parent = parent,
	})

	return frame
end

local function createImageColumn(buttonRow, name, image, aspectRatio, value: number?)
	local emptyColumn = createEmptyColumn(buttonRow, name)

	Create("UIAspectRatioConstraint")({
		AspectRatio = aspectRatio or 1,
		Parent = emptyColumn,
	})

	Create("ImageLabel")({
		Name = "ColumnImage",
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(value or 1, 0, value or 1, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 6,
		Image = image,
		Parent = emptyColumn,
	})

	return emptyColumn
end

local function createTextColumn(row, name, text)
	local emptyColumn = createEmptyColumn(row, name)

	Create("TextLabel")({
		Name = "ColumnText",
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, -10, 1, -10),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 6,
		Text = text,
		TextSize = 18,
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.SourceSans,
		Parent = emptyColumn,
	})

	return emptyColumn
end

local function createActionColumns(emptyRow, backgroundColor)
	local sum = 0

	local emptyColumn = createEmptyColumn(emptyRow, "Inset")
	emptyColumn.LayoutOrder = 0
	emptyColumn.BackgroundTransparency = 1
	emptyColumn.Size = UDim2.new(0, 30, 1, 0)
	sum = sum + 30 + 5

	local textColumn = createTextColumn(emptyRow, "Priority", "Priority")
	textColumn.LayoutOrder = 1
	textColumn.BackgroundColor3 = backgroundColor
	textColumn.Size = UDim2.new(0, 80, 1, 0)
	sum = sum + 80 + 5

	local textColumn2 = createTextColumn(emptyRow, "Security", "Security")
	textColumn2.LayoutOrder = 2
	textColumn2.BackgroundColor3 = backgroundColor
	textColumn2.Size = UDim2.new(0, 80, 1, 0)
	sum = sum + 80 + 5

	local textColumn3 = createTextColumn(emptyRow, "ActionName", "Action Name")
	textColumn3.LayoutOrder = 3
	textColumn3.BackgroundColor3 = backgroundColor
	textColumn3.Size = UDim2.new(0.25, 0, 1, 0)

	local textColumn4 = createTextColumn(emptyRow, "InputTypes", "Input Types")
	textColumn4.LayoutOrder = 4
	textColumn4.BackgroundColor3 = backgroundColor
	textColumn4.Size = UDim2.new(0.75, -sum - 5, 1, 0)

	return emptyColumn, textColumn, textColumn2, textColumn3, textColumn4
end

local function updateContainerCanvas()
	debug.profilebegin("updateContainerCanvas")

	if flag then
		flag = false
		local layoutOrder = 1

		local buttonRows = {}

		for _, buttonRow in pairs(buttonRowsByInputType) do
			table.insert(buttonRows, buttonRow)
		end

		table.sort(buttonRows, sortInputTypeRows)

		for _, buttonRow in pairs(buttonRows) do
			local inputType = inputTypesByButtonRow[buttonRow]
			buttonRow.LayoutOrder = layoutOrder
			layoutOrder += 1
			local emptyRow = emptyRowsByInputType[inputType]
			if emptyRow then
				emptyRow.LayoutOrder = layoutOrder
				layoutOrder += 1
			end

			local guiObjects2 = guiObjects[inputType]
			if guiObjects2 then
				local guiObjects3 = {}
				for _, guiObject in pairs(guiObjects2) do
					table.insert(guiObjects3, guiObject)
				end

				table.sort(guiObjects3, sortActionRows)

				for _, guiObject in pairs(guiObjects3) do
					guiObject.LayoutOrder = layoutOrder
					layoutOrder += 1
				end
			end
		end
	end

	debug.profileend()
end

local function scrollContainerToRow(buttonRow)
	local dy = buttonRow.AbsolutePosition.Y - currentScrollingFrame.AbsolutePosition.Y
	local canvasPosition = currentScrollingFrame.CanvasPosition + Vector2.new(0, dy)
	TweenService:Create(currentScrollingFrame, tweenInfo2, { CanvasPosition = canvasPosition }):Play()
end

local ActionBindingsTab = {}

function ActionBindingsTab.initializeGui(parent)
	local scrollingFrame = Create("ScrollingFrame")({
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, -10, 1, -10),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = parent,
	})
	currentScrollingFrame = scrollingFrame

	local uiListLayout = Create("UIListLayout")({
		Padding = UDim.new(0, 5),
		Parent = scrollingFrame,
	})
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize")
		:Connect(function()
			currentScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout.AbsoluteContentSize.Y)
		end)

	ActionBindingsTab.updateGuis()

	ContextActionService.BoundActionAdded:connect(function(text, _, data, isCore)
		data.isCore = isCore
		ActionBindingsTab.updateActionRows(text, data)

		flag = true
		updateContainerCanvas()
	end)
	ContextActionService.BoundActionRemoved:connect(function(p, p2, isCore)
		p2.isCore = isCore
		ActionBindingsTab.removeActionRows(p, p2)

		flag = true
		updateContainerCanvas()
	end)
end

function ActionBindingsTab.updateBoundInputTypeRow(inputType)
	local buttonRow = buttonRowsByInputType[inputType]
	if not buttonRow then
		local buttonRow2 = createButtonRow("BoundInputType", 30)

		local imageColumn = createImageColumn(
			buttonRow2,
			"ExpandImage",
			"rbxasset://textures/ui/ExpandArrowSheet.png",
			1,
			0.35
		)
		imageColumn.ColumnImage.ImageRectSize = Vector2.new(21, 21)
		imageColumn.ColumnImage.ImageRectOffset = Vector2.new(0, 0)

		local textColumn = createTextColumn(buttonRow2, "InputType", tostring(inputType))
		textColumn.Size = UDim2.new(1, -35, 1, 0)
		textColumn.ColumnText.Font = Enum.Font.SourceSansBold

		local emptyRow = createEmptyRow("TableHeader", 20)
		emptyRow.Visible = false
		local _, textColumn2, textColumn3, textColumn4, textColumn5 = createActionColumns(emptyRow, black)
		textColumn2.ColumnText.Font = Enum.Font.SourceSansBold
		textColumn3.ColumnText.Font = Enum.Font.SourceSansBold
		textColumn4.ColumnText.Font = Enum.Font.SourceSansBold
		textColumn5.ColumnText.Font = Enum.Font.SourceSansBold

		buttonRowsByInputType[inputType] = buttonRow2
		inputTypesByButtonRow[buttonRow2] = inputType
		inputTypesByEmptyRow2[emptyRow] = inputType
		emptyRowsByInputType[inputType] = emptyRow

		emptyRow.Parent = currentScrollingFrame
		buttonRow2.Parent = currentScrollingFrame

		TweenService:Create(textColumn, tweenInfo, { BackgroundColor3 = Color3.new(0.5, 0.5, 0.5) }):Play()

		byInputType[inputType] = false
		buttonRow2.MouseButton1Click:connect(function()
			byInputType[inputType] = not byInputType[inputType]

			local guiObjects2 = guiObjects[inputType]
			if byInputType[inputType] then
				imageColumn.ColumnImage.ImageRectOffset = Vector2.new(21, 0)
				emptyRow.Visible = true
				if guiObjects2 then
					for _, guiObject in pairs(guiObjects2) do
						guiObject.Visible = true
					end
				end
			else
				imageColumn.ColumnImage.ImageRectOffset = Vector2.new(0, 0)
				emptyRow.Visible = false
				if guiObjects2 then
					for _, guiObject in pairs(guiObjects2) do
						guiObject.Visible = false
					end
				end
			end

			updateContainerCanvas()
			if byInputType[inputType] then
				TweenService:Create(textColumn, tweenInfo, { BackgroundColor3 = Color3.new(0.5, 0.5, 0.5) }):Play()
				scrollContainerToRow(buttonRow2)
			end
		end)
	end
end

function ActionBindingsTab.updateActionRowForInputType(text, data, inputType)
	local guiObject = guiObjects[inputType]
	if not guiObject then
		guiObject = {}
		guiObjects[inputType] = guiObject
	end

	local entry = guiObject[text]
	if not entry then
		local emptyRow = createEmptyRow("BoundAction", 20)
		emptyRow.Visible = byInputType[inputType]

		local texts = {}
		for k, inputType2 in pairs(data.inputTypes) do
			texts[k] = tostring(inputType2)
		end

		local _, textColumn, textColumn2, textColumn3, textColumn4 = createActionColumns(
			emptyRow,
			data.isCore and color or black
		)
		textColumn.ColumnText.Text = data.priorityLevel or "Default"
		textColumn2.ColumnText.Text = data.isCore and "Core" or "Developer"
		textColumn3.ColumnText.Text = text
		textColumn4.ColumnText.Text = table.concat(texts, ", ")

		if data.isCore then
			textColumn.ColumnText.Font = Enum.Font.SourceSansItalic
			textColumn2.ColumnText.Font = Enum.Font.SourceSansItalic
			textColumn3.ColumnText.Font = Enum.Font.SourceSansItalic
			textColumn4.ColumnText.Font = Enum.Font.SourceSansItalic
		end

		guiObject[text] = emptyRow
		inputTypesByEmptyRow[emptyRow] = inputType
		dict[emptyRow] = data
		emptyRow.Parent = currentScrollingFrame

		if emptyRow.Visible then
			TweenService:Create(textColumn3, tweenInfo, { BackgroundColor3 = Color3.new(0.5, 0.5, 0.5) }):Play()
		else
			local buttonRow = buttonRowsByInputType[inputType]
			if buttonRow then
				TweenService:Create(buttonRow.InputType, tweenInfo, {
					BackgroundColor3 = Color3.new(0.5, 0.5, 0.5),
				}):Play()
			end
		end
	end
end

function ActionBindingsTab.updateActionRows(text, data)
	for _, inputType in pairs(data.inputTypes) do
		ActionBindingsTab.updateBoundInputTypeRow(inputType)
		ActionBindingsTab.updateActionRowForInputType(text, data, inputType)
	end
end

function ActionBindingsTab.removeActionRows(key, p)
	for _, inputType in pairs(p.inputTypes) do
		local instances = guiObjects[inputType]
		if instances then
			local instance = instances[key]
			instance:Destroy()
			instances[key] = nil

			local flag = true
			for _, _ in pairs(instances) do
				flag = false
				break
			end

			if flag then
				local buttonRow = buttonRowsByInputType[inputType]
				if buttonRow then
					buttonRow:Destroy()
					buttonRowsByInputType[inputType] = nil
				end
				local emptyRow = emptyRowsByInputType[inputType]
				if emptyRow then
					emptyRowsByInputType[emptyRow] = nil
					emptyRow:Destroy()
					emptyRowsByInputType[inputType] = nil
				end
			end
		end
	end

	updateContainerCanvas()
	currentScrollingFrame.UIListLayout:ApplyLayout()
end

function ActionBindingsTab.updateGuis()
	local allBoundCoreActionInfo = ContextActionService:GetAllBoundCoreActionInfo()
	for k, data in pairs(allBoundCoreActionInfo) do
		data.isCore = true
		ActionBindingsTab.updateActionRows(k, data)
	end
	local allBoundActionInfo = ContextActionService:GetAllBoundActionInfo()
	for k, data in pairs(allBoundActionInfo) do
		data.isCore = false
		ActionBindingsTab.updateActionRows(k, data)
	end

	flag = true
	updateContainerCanvas()
end

return ActionBindingsTab