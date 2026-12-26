local GuiService = game:GetService("GuiService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CorePackages = game:GetService("CorePackages")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local TweenService = game:GetService("TweenService")

local Utility = require(RobloxGui.Modules.Settings.Utility)
local Theme = require(RobloxGui.Modules.Settings.Theme)
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Create = AppCommonLib.Create
local Signal = AppCommonLib.Signal

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local FFlagResponsiveUnitsDeprecateTenFoot = SharedFlags.FFlagResponsiveUnitsDeprecateTenFoot
local v = require(RobloxGui.Modules.TenFootInterface):IsEnabled() and not FFlagResponsiveUnitsDeprecateTenFoot

local GetFFlagFixIGMTabTransitions = require(script.Parent.Flags.GetFFlagFixIGMTabTransitions)
local FFlagIEMFocusNavSupportNewButtons = require(script.Parent.Flags.FFlagIEMFocusNavSupportNewButtons)

local FFlagIEMTabFocusNav = SharedFlags.FFlagIEMTabFocusNav
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local function Initialize()
	local class = {}
	class.HubRef = nil
	class.LastSelectedObject = nil
	class.TabPosition = 0
	class.Active = false
	class.OpenStateChangedCount = 0
	class.ShouldShowBottomBar = not isSideSheetEnabled
	class.ShouldShowHubBar = true
	class.ShouldDisableDefaultScroll = false
	class.IsPageClipped = true
	class.SelectARow = nil
	class.LastSelectableObjectsUpdated = Signal.new()
	class.LastSelectableObjects = {}
	class.PageNextSelectionDown = nil
	if FFlagIEMTabFocusNav then
		class.FirstSelectableObjectsUpdated = Signal.new()
		class.FirstSelectableObjects = {}
	end
	local rows = {}
	local displayed = false

	class.TabHeader = Create("TextButton")({
		Name = "Header",
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(0.2, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		Selectable = if FFlagIEMTabFocusNav then true else false,
	})
	if Utility:IsSmallTouchScreen() then
		class.TabHeader.Size = UDim2.new(0, 84, 1, 0)
	elseif v then
		class.TabHeader.Size = UDim2.new(0, 220, 1, 0)
	end
	if FFlagIEMTabFocusNav then
		local function switchToPage()
			if class.HubRef and class.HubRef.Pages.CurrentPage ~= class then
				class.HubRef:SwitchToPage(class, true)
			end
		end
		class.TabHeader.Activated:connect(switchToPage)
		class.TabHeader.SelectionGained:connect(switchToPage)
	else
		class.TabHeader.MouseButton1Click:connect(function()
			if class.HubRef then
				class.HubRef:SwitchToPage(class, true)
			end
		end)
	end

	local textLabel = Create("TextLabel")({
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = UDim2.new(0.5, 0, 0.5, 0),
		Position = UDim2.new(0, 10, 0.5, -18),
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextTransparency = 0.5,
		Parent = class.TabHeader,
	})
	Create("UIAspectRatioConstraint")({
		Name = "AspectRatioConstraint",
		AspectRatio = 1,
		Parent = textLabel,
	})

	local textLabel2 = Create("TextLabel")({
		Name = "Title",
		Text = "",
		Font = Theme.font(Enum.Font.SourceSansBold, "Button"),
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Size = UDim2.new(1.05, 0, 1, 0),
		Position = UDim2.new(1.2, Theme.TabHeaderIconPadding, 0, -2),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 0.5,
	})
	textLabel2.TextSize = Theme.textSize(24)
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = Theme.textSize(24)
	textLabel2.Parent = textLabel
	if Utility:IsPortrait() and Utility:IsSmallTouchScreen() then
		uiTextSizeConstraint.Parent = textLabel2
	end

	if Utility:IsSmallTouchScreen() then
		textLabel2.TextSize = Theme.textSize(18)
		uiTextSizeConstraint.MaxTextSize = Theme.textSize(18)
	elseif v then
		textLabel2.TextSize = Theme.textSize(48)
		uiTextSizeConstraint.MaxTextSize = Theme.textSize(48)
	end

	Create("ImageLabel")({
		Name = "TabSelection",
		Visible = false,
		BackgroundColor3 = Theme.color("TabSelection"),
		BackgroundTransparency = Theme.transparency("TabSelection"),
		Size = UDim2.new(1, -2, 0, 2),
		Position = UDim2.new(0, 3, 1, -2),
		BorderSizePixel = 0,
		Parent = class.TabHeader,
	})
	local frame = Create("Frame")({
		Name = "TabLabel",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = class.TabHeader,
	})
	Create("UIListLayout")({
		Name = "Layout",
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = frame,
	})

	textLabel.Parent = frame
	textLabel2.Parent = frame
	textLabel2.Size = UDim2.new(0, 0, 0, 0)
	textLabel2.AutomaticSize = Enum.AutomaticSize.XY

	local function onResized()
		if not class.TabHeader then
			return
		end

		if Utility:IsSmallTouchScreen() then
			textLabel.Size = UDim2.new(0, 34, 0, 28)
		elseif v then
			textLabel.Size = UDim2.new(0, 88, 0, 74)
		else
			local iconSize = Theme.getIconSize(Theme.IconSize.Medium)
			textLabel.Size = UDim2.fromOffset(iconSize, iconSize)
		end

		local isPortrait = Utility:IsPortrait()
		local layout = frame.Layout
		if isPortrait then
			if Utility:IsSmallTouchScreen() then
				textLabel2.FontSize = Theme.fontSize(Enum.FontSize.Size14)
			end
			textLabel.Size = UDim2.new(0, 22, 0, 22)
			layout.FillDirection = Enum.FillDirection.Vertical
			layout.Padding = UDim.new(0, 0)
		else
			if Utility:IsSmallTouchScreen() then
				textLabel2.FontSize = Theme.fontSize(Enum.FontSize.Size18)
			end
			layout.FillDirection = Enum.FillDirection.Horizontal
			layout.Padding = UDim.new(0, 10)
		end

		textLabel.Size = UDim2.fromOffset(textLabel.Size.X.Offset * (2 / 3), textLabel.Size.Y.Offset * (2 / 3))
	end

	Utility:OnResized(class.TabHeader, onResized)

	class.Page = Create("Frame")({
		Name = "Page",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})

	Create("UIPadding")({
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 11),
		Parent = class.Page,
	})

	class.PageListLayout = Create("UIListLayout")({
		Name = "RowListLayout",
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = class.Page,
	})
	class.Page.SelectionGroup = true

	class.Displaying = Instance.new("BindableEvent")
	class.Displaying.Name = "Displaying"

	class.Displayed = Instance.new("BindableEvent")
	class.Displayed.Name = "Displayed"

	class.Displayed.Event:connect(function()
		if not class.HubRef.Shield.Visible then
			return
		end
		class:SelectARow()
	end)

	class.Hidden = Instance.new("BindableEvent")
	class.Hidden.Event:connect(function()
		if GuiService.SelectedCoreObject and GuiService.SelectedCoreObject:IsDescendantOf(class.Page) then
			GuiService.SelectedCoreObject = nil
		end
	end)
	class.Hidden.Name = "Hidden"

	function class:getValueChangerFrame(valueChanger)
		if type(valueChanger) ~= "table" then
			return valueChanger
		end
		return valueChanger.SliderFrame and valueChanger.SliderFrame
			or valueChanger.SelectorFrame
			or valueChanger.DropDownFrame
	end

	function class:SelectARow(flag)
		if FFlagIEMTabFocusNav and not flag and GuiService.SelectedCoreObject == class.TabHeader then
			return
		end
		if
			flag
			or not GuiService.SelectedCoreObject
			or not GuiService.SelectedCoreObject:IsDescendantOf(class.Page)
		then
			if class.LastSelectedObject then
				GuiService.SelectedCoreObject = class.LastSelectedObject
			elseif rows and #rows > 0 then
				local layoutOrder = math.huge
				local valueChanger = rows[1].ValueChanger
				for _, row in rows do
					if row.SelectionFrame and layoutOrder > row.SelectionFrame.LayoutOrder then
						layoutOrder = row.SelectionFrame.LayoutOrder
						valueChanger = row
					end
				end
				GuiService.SelectedCoreObject = class:getValueChangerFrame(valueChanger.ValueChanger)
			elseif
				class.PageNextSelectionDown
				and (not FFlagIEMFocusNavSupportNewButtons or class.PageNextSelectionDown:IsDescendantOf(CoreGui))
			then
				GuiService.SelectedCoreObject = class.PageNextSelectionDown
			end
		end
	end

	function class:Display(parent, flag)
		class.OpenStateChangedCount += 1

		if class.TabHeader then
			class.TabHeader.TabSelection.Visible = true
			textLabel.TextTransparency = 0
			textLabel2.TextTransparency = 0
		end

		class.Page.Parent = parent
		class.Page.Visible = true

		class.Displaying:Fire()

		local udim = UDim2.new(0, 0, 0, 0)
		local function fn() -- 2 equivalent calls inferred from this helper
			if UserGameSettings.ReducedMotion then
				parent.InnerCanvasGroupShow.Visible = false
			end
			if GetFFlagFixIGMTabTransitions() then
				if UserGameSettings.ReducedMotion then
					parent.InnerCanvasGroupShow.GroupTransparency = 0
				end
				class.Page.Position = udim
			end
			class.Page.Visible = true
			displayed = true
			class.Displayed:Fire()
		end
		if flag then
			class.Page.Position = udim
			fn() -- inferred equivalent call
		elseif UserGameSettings.ReducedMotion then
			class.Page.Position = udim
			parent.InnerCanvasGroupShow.GroupTransparency = 1
			parent.InnerCanvasGroupShow.Visible = true
			class.Page.Parent = parent.InnerCanvasGroupShow
			class.Page.Visible = true

			local tweenInfo = TweenInfo.new(0.25)
			local goal = { GroupTransparency = 0 }
			local tween = TweenService:Create(parent.InnerCanvasGroupShow, tweenInfo, goal)
			tween:Play()

			tween.Completed:Connect(function()
				class.Page.Parent = parent
				fn() -- inferred equivalent call
			end)
		else
			class.Page:TweenPositionInternal(
				udim,
				Enum.EasingDirection.In,
				Enum.EasingStyle.Quad,
				0.1,
				true,
				fn
			)
		end
	end
	function class:Hide(p, p2, flag, seconds, parent, flag2)
		class.OpenStateChangedCount += 1

		if class.TabHeader then
			class.TabHeader.TabSelection.Visible = false
			textLabel.TextTransparency = 0.5
			textLabel2.TextTransparency = 0.5
		end

		if class.Page.Parent then
			local udim = UDim2.new(1 * p, 0, 0, 0)
			local function fn() -- 2 equivalent calls inferred from this helper
				if UserGameSettings.ReducedMotion and flag2 then
					parent.InnerCanvasGroupHide.Visible = false
				end
				class.Page.Visible = false
				class.Page.Position = UDim2.new(class.TabPosition - p2, 0, 0, 0)
				displayed = false
				class.Hidden:Fire()
			end

			local function fn2()
				if flag then
					class.Page.Position = udim
					fn() -- inferred equivalent call
				elseif UserGameSettings.ReducedMotion and flag2 then
					parent.InnerCanvasGroupHide.GroupTransparency = 0
					parent.InnerCanvasGroupHide.Visible = true
					class.Page.Parent = parent.InnerCanvasGroupHide

					local tweenInfo = TweenInfo.new(0.25)
					local goal = { GroupTransparency = 1 }
					local tween = TweenService:Create(parent.InnerCanvasGroupHide, tweenInfo, goal)
					tween:Play()

					tween.Completed:Connect(function()
						class.Page.Parent = parent
						class.Page.Position = udim
						fn() -- inferred equivalent call
					end)
				else
					class.Page:TweenPositionInternal(
						udim,
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.1,
						true,
						fn
					)
				end
			end

			if seconds then
				local openStateChangedCount = class.OpenStateChangedCount
				delay(seconds, function()
					if openStateChangedCount == class.OpenStateChangedCount then
						fn2()
					end
				end)
			else
				fn2()
			end
		end
	end

	function class:GetDisplayed()
		return displayed
	end

	function class:GetVisibility()
		return class.Page.Parent
	end

	function class:GetTabHeader()
		return class.TabHeader
	end

	function class:GetRows()
		return rows
	end

	function class:SetHub(hubRef)
		class.HubRef = hubRef

		for _, row in next, rows do
			if type(row.ValueChanger) == "table" then
				row.ValueChanger.HubRef = class.HubRef
			end
		end
	end

	function class:GetSize()
		return class.Page.AbsoluteSize
	end

	function class:AddRow(selectionFrame, label, valueChanger, p)
		rows[#rows + 1] = { SelectionFrame = selectionFrame, Label = label, ValueChanger = valueChanger }

		local offset = 0
		if selectionFrame then
			offset = selectionFrame.Size.Y.Offset
		end

		if p then
			class.Page.Size = UDim2.new(1, 0, 0, class.Page.Size.Y.Offset + offset + p)
		else
			class.Page.Size = UDim2.new(1, 0, 0, class.Page.Size.Y.Offset + offset)
		end

		if class.HubRef and type(valueChanger) == "table" then
			valueChanger.HubRef = class.HubRef
		end
	end

	return class
end

local SettingsPageFactory = {}

function SettingsPageFactory:CreateNewPage()
	return Initialize()
end

return SettingsPageFactory