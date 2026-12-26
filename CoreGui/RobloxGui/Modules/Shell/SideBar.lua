local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:FindFirstChild("RobloxGui")
local Modules = RobloxGui:FindFirstChild("Modules")
local Shell = Modules:FindFirstChild("Shell")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")

local GlobalSettings = require(Shell:FindFirstChild("GlobalSettings"))
local Utility = require(Shell:FindFirstChild("Utility"))
local ScreenManager = require(Shell:FindFirstChild("ScreenManager"))
local SoundManager = require(Shell:FindFirstChild("SoundManager"))
local Analytics = require(Shell:FindFirstChild("Analytics"))
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local function SideBar()
	local class = {}

	local textButtons = {}
	local selectedCoreObject
	local isFocused = false

	local frame = Create("Frame")(
		{
			Name = "ModalOverlay",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BackgroundColor3 = GlobalSettings.ModalBackgroundColor,
			BorderSizePixel = 0,
			ZIndex = 4,
		}
	)
	local frame2 = Create("Frame")(
		{
			Name = "SideBarContainer",
			Size = UDim2.new(0.3, 0, 1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			BorderSizePixel = 0,
			BackgroundColor3 = GlobalSettings.OverlayColor,
			ZIndex = 5,
			Parent = frame,
		}
	)
	local textButton = Create("TextButton")(
		{
			Name = "DummySelectionImage",
			Size = UDim2.new(0, 0, 0, 0),
			Visible = false, SoundManager:CreateSound("MoveSelection"),
		}
	)
	local textLabel = Create("TextLabel")(
		{
			Name = "Text",
			Size = UDim2.new(1, -165, 1, -156),
			Position = UDim2.new(0, 65, 0, 156),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			ZIndex = 6,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = GlobalSettings.WhiteTextColor,
			Font = GlobalSettings.RegularFont,
			FontSize = GlobalSettings.DescriptionSize,
			TextWrapped = true,
		}
	)
	local function recalcPositions()
		for i = 1, #textButtons do
			textButtons[i].Position = UDim2.new(0, 0, 0, (i - 1) * 75 + 156)
		end
	end

	local closedEvent = Instance.new("BindableEvent")
	closedEvent.Name = "ClosedEvent"
	class.Closed = closedEvent.Event

	function class:GetAnalyticsInfo()
		return { [Analytics.WidgetNames("WidgetId")] = Analytics.WidgetNames("SideBarId") }
	end

	function class:AddItem(text, callback)
		local textButton2 = Create("TextButton")(
			{
				Name = "SortButton",
				Size = UDim2.new(1, 0, 0, 75),
				BorderSizePixel = 0,
				BackgroundColor3 = GlobalSettings.BlueButtonColor,
				BackgroundTransparency = 1,
				ZIndex = 6,
				Text = "",
				SelectionImageObject = textButton,
				Parent = frame2, SoundManager:CreateSound("MoveSelection"),
			}
		)
		local textLabel = Create("TextLabel")(
			{
				Name = "SortName",
				Size = UDim2.new(1, -65, 1, 0),
				Position = UDim2.new(0, 65, 0, 0),
				BackgroundTransparency = 1,
				Text = text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = GlobalSettings.WhiteTextColor,
				Font = GlobalSettings.RegularFont,
				FontSize = GlobalSettings.MediumFontSize,
				ZIndex = 7,
				Parent = textButton2,
			}
		)
		textButton2.MouseButton1Click:connect(function()
			SoundManager:Play("ButtonPress")
			ScreenManager:CloseCurrent(class)
			closedEvent:Fire()
			callback()
		end)
		textButton2.SelectionGained:connect(function()
			textButton2.BackgroundTransparency = 0
			textLabel.TextColor3 = GlobalSettings.TextSelectedColor
		end)
		textButton2.SelectionLost:connect(function()
			textButton2.BackgroundTransparency = 1
			textLabel.TextColor3 = GlobalSettings.WhiteTextColor
		end)

		textButtons[#textButtons + 1] = textButton2
		recalcPositions()
	end

	function class:SetText(text)
		textLabel.Text = text
		textLabel.Parent = frame2
	end

	function class:ResetText()
		textLabel.Text = ""
		textLabel.Parent = nil
	end

	function class:RemoveAllItems()
		class:ResetText()
		for k, textButton in pairs(textButtons) do
			textButton:Destroy()
			textButtons[k] = nil
		end
	end

	function class:SetSelectedObject(key, p)
		if #textButtons > 0 then
			selectedCoreObject = key and textButtons[key] or textButtons[1]

			if p == true and selectedCoreObject and isFocused then
				GuiService.SelectedCoreObject = selectedCoreObject
			end
		else
			selectedCoreObject = nil
		end
	end

	function class:GetPriority()
		return GlobalSettings.OverlayPriority
	end

	function class:Show()
		frame.Parent = ScreenManager:GetScreenGuiByPriority(self:GetPriority())
		Utility.PropertyTweener(
			frame,
			"BackgroundTransparency",
			1,
			GlobalSettings.ModalBackgroundTransparency,
			0.25,
			Utility.EaseInOutQuad,
			true,
			nil
		)
		frame2:TweenPositionInternal(
			UDim2.new(1 - frame2.Size.X.Scale, 0, 0, 0),
			Enum.EasingDirection.InOut,
			Enum.EasingStyle.Quad,
			0.25,
			true,
			nil
		)
		SoundManager:Play("SideMenuSlideIn")
	end

	function class:Hide()
		Utility.PropertyTweener(
			frame,
			"BackgroundTransparency",
			0.3,
			1,
			0.25,
			Utility.EaseInOutQuad,
			true,
			function()
				frame.Parent = nil
			end
		)
		frame2:TweenPositionInternal(
			UDim2.new(1, 0, 0, 0),
			Enum.EasingDirection.InOut,
			Enum.EasingStyle.Sine,
			0.25,
			true
		)
	end

	function class:IsFocused()
		return isFocused
	end

	function class:Focus()
		isFocused = true
		GuiService:AddSelectionParent("SideBar", frame2)
		if not selectedCoreObject then
			self:SetSelectedObject(1)
		end
		Utility.SetSelectedCoreObject(selectedCoreObject)

		ContextActionService:BindCoreAction(
			"CloseSideBar",
			function(_, userInputState, _)
				if userInputState == Enum.UserInputState.End then
					ScreenManager:CloseCurrent(class)
					closedEvent:Fire()
				end
			end,
			false,
			Enum.KeyCode.ButtonB
		)
	end

	function class:RemoveFocus()
		isFocused = false
		GuiService:RemoveSelectionGroup("SideBar")
		ContextActionService:UnbindCoreAction("CloseSideBar")
		selectedCoreObject = nil
	end

	return class
end

return SideBar