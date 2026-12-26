local Theme = require(script.Parent.Theme)

local backgroundColor = Theme.color("SELECTED_COLOR", Color3.fromRGB(0, 162, 255))
local backgroundColor2 = Theme.color("NON_SELECTED_COLOR", Color3.fromRGB(78, 84, 96))

local imageColor = Theme.color("ARROW_COLOR", Color3.fromRGB(204, 204, 204))
local imageColor2 = Theme.color("ARROW_COLOR_HOVER", Color3.fromRGB(255, 255, 255))

local imageColor3 = Theme.color("ARROW_COLOR_INACTIVE", Color3.fromRGB(150, 150, 150))

local udim = UDim.new(0, 14)

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:FindFirstChild("RobloxGui")
local ContextActionService = game:GetService("ContextActionService")
local VRService = game:GetService("VRService")
local Workspace = game:GetService("Workspace")
local CorePackages = game:GetService("CorePackages")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local defineFastFlag = game:DefineFastFlag("RepositionDropDownScrim", false)

local FFlagEnablePioneerIGMAccountSection = require(RobloxGui.Modules.Settings.Flags.FFlagEnablePioneerIGMAccountSection)
local FFlagAddFromUserToIndexChanged = require(RobloxGui.Modules.Settings.Flags.FFlagAddFromUserToIndexChanged)
local FFlagUIScaleEngineOptions = require(CorePackages.Workspace.Packages.SharedFlags).FFlagUIScaleEngineOptions
local FFlagUIScaleSliderImprovements = require(RobloxGui.Modules.Settings.Flags.FFlagUIScaleSliderImprovements)

local Chrome = RobloxGui.Modules.Chrome
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local Service = if enabled then require(Chrome.Service) else nil

local Signals = require(CorePackages.Packages.Signals)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)

local Flags = require(Chrome.Flags)
local FFlagHideShortcutsWhileIemDropdownActive = Flags.FFlagHideShortcutsWhileIemDropdownActive

local enablePreferredTextSizeAccessGuiService = game:GetEngineFeature("EnablePreferredTextSizeAccessGuiService")

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local defineFastFlag2 = game:DefineFastFlag("IncreaseLegacyPeopleRowButtonSize", false)

local shouldSelectorArrowStep = require(RobloxGui.Modules.Settings.shouldSelectorArrowStep)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local CorePackages2 = game:GetService("CorePackages")
local AppCommonLib = require(CorePackages2.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal
local Create = AppCommonLib.Create
local BuilderIcons = require(CorePackages2.Packages.BuilderIcons)
local Migration = BuilderIcons.Migration

local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages2.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot
local v = require(RobloxGui.Modules:WaitForChild("TenFootInterface")):IsEnabled()
	and not FFlagResponsiveUnitsDeprecateTenFoot

local computed = Signals.createComputed(function(p): boolean
	local inputModeStore = Responsive.GetInputModeStore(p)
	local lastInputType = inputModeStore.getLastInputType(p)
	return lastInputType == Responsive.Input.Touch
end)
local computed2 = Signals.createComputed(function(p): boolean
	local inputModeStore = Responsive.GetInputModeStore(p)
	local lastInputType = inputModeStore.getLastInputType(p)
	return lastInputType == Responsive.Input.Pointer
end)

local dict = {}
setmetatable(dict, { __mode = "k" })
local imageLabel = Create("ImageLabel")({
	Image = "",
	BackgroundTransparency = 1,
})

function clamp(value: number, low, high): number
	return math.max(value, math.min(low, high))
end

local function Linear(t, start, change, duration)
	if t >= duration then
		return start + change
	end

	return change * t / duration + start
end

local function EaseOutQuad(t, start, change, duration)
	if t >= duration then
		return start + change
	end

	t /= duration
	return start - change * t * (t - 2)
end

local function EaseInOutQuad(t, start, change, duration)
	if t >= duration then
		return start + change
	end

	t /= duration
	if t < 0.5 then
		return 2 * change * t * t + start
	end
	return start + change * (2 * (2 - t) * t - 1)
end

function PropertyTweener(instance, key, value, p, p2, callback, callback2)
	local v = {}
	v.StartTime = tick()
	v.EndTime = v.StartTime + p2
	v.Cancelled = false

	local isFinished = false
	local clamped = 0

	local function finalize() -- 2 equivalent calls inferred from this helper
		if instance then
			instance[key] = callback(1, value, p - value, 1)
		end
		isFinished = true
		clamped = 1
		if callback2 then
			callback2()
		end
	end

	instance[key] = callback(0, value, p - value, p2)
	coroutine.wrap(function()
		local lastTime = tick()
		while lastTime < v.EndTime and instance do
			if v.Cancelled then
				return
			end
			instance[key] = callback(lastTime - v.StartTime, value, p - value, p2)
			clamped = clamp(0, 1, (lastTime - v.StartTime) / p2)
			RunService.RenderStepped:Wait()
			lastTime = tick()
		end
		if v.Cancelled == false and instance then
			finalize() -- inferred equivalent call
		end
	end)()

	function v:GetFinal()
		return p
	end

	function v:GetPercentComplete()
		return clamped
	end

	function v:IsFinished()
		return isFinished
	end

	function v:Finish()
		if not isFinished then
			self:Cancel()
			finalize() -- inferred equivalent call
		end
	end

	function v:Cancel()
		v.Cancelled = true
	end

	return v
end

local function isTouchInput(): boolean -- 5 equivalent calls inferred from this helper
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

local function CreateSignal()
	local signal = {}

	local bindableEvent = Instance.new("BindableEvent")

	local args
	local last

	function signal:fire(...)
		args = { ... }
		last = select("#", ...)
		bindableEvent:Fire()
	end

	function signal:connect(callback)
		if not callback then
			error("connect(nil)", 2)
		end
		return bindableEvent.Event:Connect(function()
			callback(unpack(args, 1, last))
		end)
	end

	function signal:wait()
		bindableEvent.Event:wait()
		if not args then
			error("Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")
		end
		return unpack(args, 1, last)
	end

	return signal
end

local function getViewportSize() -- 5 equivalent calls inferred from this helper
	if _G.__TESTEZ_RUNNING_TEST__ then
		return Vector2.new(1024, 1024)
	end

	return GuiService:GetHardwareSafeViewport()
end

local function isSmallTouchScreen() -- 2 equivalent calls inferred from this helper
	local viewportSize = getViewportSize() -- inferred equivalent call
	return UserInputService.TouchEnabled and (viewportSize.Y < 500 or viewportSize.X < 700)
end

local function isPortrait(): boolean -- 3 equivalent calls inferred from this helper
	local viewportSize = getViewportSize() -- inferred equivalent call
	return viewportSize.Y > viewportSize.X
end

local function isTenFootInterface() -- 5 equivalent calls inferred from this helper
	return v
end

local function usesSelectedObject(): boolean -- 19 equivalent calls inferred from this helper
	if VRService.VREnabled then
		return false
	elseif isTouchInput() and not UserInputService.GamepadEnabled then -- inferred equivalent call
		return false
	end

	return true
end

local function addHoverState(imageButton, imageLabel, callback, callback2)
	local function onNormalButtonStateCallback()
		if imageButton.Active then
			callback(imageLabel)
		end
	end
	local function onHoverButtonStateCallback()
		if imageButton.Active then
			callback2(imageLabel)
		end
	end

	imageButton.MouseEnter:Connect(onHoverButtonStateCallback)
	imageButton.SelectionGained:Connect(onHoverButtonStateCallback)
	imageButton.MouseLeave:Connect(onNormalButtonStateCallback)
	imageButton.SelectionLost:Connect(onNormalButtonStateCallback)

	callback(imageLabel)
end

local function addOnResizedCallback(key, callback) -- 3 equivalent calls inferred from this helper
	dict[key] = callback
	callback(getViewportSize(), isPortrait()) -- inferred equivalent call
end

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

local function MakeDefaultButton(kind: string, size, callback, p, p2, kind2: string)
	local imageLabel = Create("ImageLabel")({
		Image = "",
		BackgroundTransparency = 1,
	})

	local text = "DefaultButtonStroke"
	local text2 = "DefaultButton"
	if kind == "DropDownFrame" then
		text = "ControlInputStroke"
		text2 = "ControlInputBackground"
	end

	if kind2 == "ImageButton" then
		text2 = "ImageButton"
	end

	local imageButton = Create("ImageButton")({
		Name = kind .. "Button",
		AutoButtonColor = false,
		BackgroundColor3 = Theme.color(text2),
		BackgroundTransparency = Theme.transparency(text2),
		Size = size,
		ZIndex = 2,
		SelectionImageObject = imageLabel,
	})
	Create("UICorner")({
		CornerRadius = Theme.DefaultCornerRadius,
		Parent = imageButton,
	})
	local uiStroke = Create("UIStroke")({
		Name = "Border",
		Color = Theme.color(text),
		Transparency = Theme.transparency(text),
		Thickness = Theme.DefaultStokeThickness,
		Parent = imageButton,
	})

	Create("BoolValue")({
		Name = "Enabled",
		Parent = imageButton,
		Value = true,
	})

	if callback then
		imageButton.MouseButton1Click:Connect(function()
			callback(set[UserInputService:GetLastInputType()] or false)
		end)
	else
		if uiStroke then
			uiStroke.Enabled = false
		end
		imageButton.Selectable = false
	end

	local function isPointerInput(input): boolean -- 2 equivalent calls inferred from this helper
		return input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
	end

	local currentRowRef
	local function setRowRef(rowRef)
		currentRowRef = rowRef
	end

	local function selectButton()
		local v = p2
		if v == nil and p then
			v = p.HubRef
		end

		if v and v.Active or v == nil then
			imageButton.BackgroundColor3 = Theme.color("DefaultButtonHover")
			imageButton.BackgroundTransparency = Theme.transparency("DefaultButtonHover")

			local currentImageButton = imageButton
			if currentRowRef then
				currentImageButton = currentRowRef
			end
			if v then
				v:ScrollToFrame(currentImageButton)
			end
		end
	end

	local function deselectButton() -- 3 equivalent calls inferred from this helper
		imageButton.BackgroundColor3 = Theme.color(text2)
		imageButton.BackgroundTransparency = Theme.transparency(text2)
	end

	imageButton.InputBegan:Connect(function(input)
		if imageButton.Selectable and isPointerInput(input) then -- inferred equivalent call
			selectButton()
		end
	end)
	imageButton.InputEnded:Connect(function(input)
		if imageButton.Selectable and GuiService.SelectedCoreObject ~= imageButton and isPointerInput(input) then -- inferred equivalent call
			deselectButton() -- inferred equivalent call
		end
	end)

	imageButton.SelectionGained:Connect(function()
		selectButton()
	end)
	imageButton.SelectionLost:Connect(function()
		deselectButton() -- inferred equivalent call
	end)

	local _changedConnection = GuiService.Changed:Connect(function(kind)
		if kind ~= "SelectedCoreObject" then
			return
		elseif not usesSelectedObject() then -- inferred equivalent call
			return
		end

		if GuiService.SelectedCoreObject == nil or GuiService.SelectedCoreObject ~= imageButton then
			deselectButton() -- inferred equivalent call
		elseif imageButton.Selectable then
			selectButton()
		end
	end)

	return imageButton, setRowRef
end

local function MakeButton(kind: string, text, size, callback, p, p2)
	local defaultButton, setRowRef = MakeDefaultButton(kind, size, callback, p, p2)

	local textLabel = Create("TextLabel")({
		Name = kind .. "TextLabel",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		TextColor3 = Theme.color("WhiteButtonText", Color3.fromRGB(255, 255, 255)),
		TextTransparency = Theme.transparency("WhiteButtonText", 0),
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = Theme.font(Enum.Font.SourceSansBold, "Button"),
		TextSize = Theme.textSize(24, "Button"),
		Text = text,
		TextScaled = false,
		TextWrapped = true,
		ZIndex = 2,
		Parent = defaultButton,
	})
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint", textLabel)
	if isSmallTouchScreen() then -- inferred equivalent call
		textLabel.TextSize = Theme.textSize(18)
	elseif isTenFootInterface() and kind ~= "FriendStatus" and kind ~= "BlockButton" then -- inferred equivalent call
		textLabel.TextSize = Theme.textSize(36)
	end

	if enablePreferredTextSizeAccessGuiService then
		local v = (GuiService.PreferredTextSize.Value - 1) * 3
		uiTextSizeConstraint.MaxTextSize = textLabel.TextSize + v
		local textSize = textLabel.TextSize
		GuiService:GetPropertyChangedSignal("PreferredTextSize"):Connect(function()
			v = (GuiService.PreferredTextSize.Value - 1) * 3
			uiTextSizeConstraint.MaxTextSize = textSize + v
		end)
	else
		uiTextSizeConstraint.MaxTextSize = textLabel.TextSize
	end

	return defaultButton, textLabel, setRowRef
end

local function MakeImageButton(p, image, size, size2, callback, p2, p3, kind)
	if not kind then
		kind = "ImageButton"
	end
	local defaultButton, setRowRef = MakeDefaultButton(p, size, callback, p2, p3, kind)

	local imageRectOffset
	local imageRectSize

	local luaApp = Migration.uiblox[image] or Migration.luaApps[image]
	if not string.match(image, "^rbxasset://") then image = Theme.Images[image] end

	if typeof(image) == "table" then
		imageRectOffset = image.ImageRectOffset
		imageRectSize = image.ImageRectSize
		image = image.Image
	end

	local label
	if luaApp then
		label = Create("TextLabel")({
			Name = p .. "TextLabel",
			BackgroundTransparency = 1,
			Size = size2,
			TextSize = if defineFastFlag2 then size2.Y.Offset * (6 / 7) else size2.Y.Offset * (2 / 3),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			TextColor3 = Color3.new(1, 1, 1),
			Text = luaApp.name,
			FontFace = BuilderIcons.Font[luaApp.variant],
			Parent = defaultButton,
			ZIndex = 2,
		})
	else
		label = Create("ImageLabel")({
			Name = p .. "ImageLabel",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = size2,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = image,
			ImageRectOffset = imageRectOffset,
			ImageRectSize = imageRectSize,
			ZIndex = 2,
			Parent = defaultButton,
		})
	end

	if kind == "ImageButton" then
		defaultButton.Border.Thickness = 0
		defaultButton.Border.Transparency = 1
	end
	return defaultButton, label, setRowRef
end

local function AddButtonRow(p, p2, text, size, callback, p3)
	local button, textLabel, setRowRef = MakeButton(p2, text, size, callback, p, p3)
	local frame = Create("Frame")({
		Name = p2 .. "Row",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, size.Y.Scale, size.Y.Offset),
		Parent = p.Page,
	})
	button.Parent = frame
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -20, 0, 0)
	return frame, button, textLabel, setRowRef
end

local function MakeRoundedRectFocusState(instance, name)
	local frame = Create("Frame")({
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 12, 1, 12),
		Position = UDim2.fromOffset(-6, -6),
	})

	Create("UICorner")({
		CornerRadius = udim,
		Parent = frame,
	})

	local uiStroke = Create("UIStroke")({
		Color = Theme.selectionCursor.AnimatedColor,
		Transparency = 0,
		Thickness = 3,
		Parent = frame,
	})

	local uiGradient = Create("UIGradient")({
		Rotation = 0,
		Color = Theme.selectionCursor.GradientColorSequence,
		Transparency = Theme.selectionCursor.GradientTransparencySequence,
		Parent = uiStroke,
	})
	RunService:UnbindFromRenderStep(name)

	RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value, function()
		local rotation = uiGradient.Rotation + 2
		local colorSequence = Theme.selectionCursor.GradientColorSequence
		local sequence = Theme.selectionCursor.GradientTransparencySequence

		if UserGameSettings.ReducedMotion then
			local alpha = (math.sin(math.rad(rotation)) + 1) / 2

			local value = colorSequence.Keypoints[1].Value
			local value2 = colorSequence.Keypoints[#colorSequence.Keypoints].Value
			colorSequence = ColorSequence.new(value:lerp(value2, alpha))

			local value3 = sequence.Keypoints[1].Value
			local value4 = sequence.Keypoints[#sequence.Keypoints].Value
			sequence = NumberSequence.new(value3 + (value4 - value3) * alpha)
		end

		uiGradient.Rotation = rotation
		uiGradient.Color = colorSequence
		uiGradient.Transparency = sequence
	end)

	instance.AncestryChanged:Connect(function(_, parent)
		if not parent then
			RunService:UnbindFromRenderStep(name)
		end
	end)

	instance.SelectionImageObject = frame
end

local function CreateDropDown(list, p, object)
	local color = Theme.color("SELECTION_TEXT_COLOR_NORMAL", Color3.fromRGB(178, 178, 178))
	local color2 = Color3.fromRGB(229, 229, 229)

	local textColor = Theme.color("SELECTION_TEXT_COLOR_HIGHLIGHTED", Color3.fromRGB(255, 255, 255))

	local dropDownFrame

	local dropDown = {}
	dropDown.CurrentIndex = nil
	dropDown.UpdateDropDownList = nil
	dropDown.DropDownFrame = nil
	dropDown.Selections = nil

	local indexChanged = Instance.new("BindableEvent")
	indexChanged.Name = "IndexChanged"

	if type(list) ~= "table" then
		error("CreateDropDown dropDownStringTable (first arg) is not a table", 2)
		return dropDown
	end

	local indexChanged2 = Instance.new("BindableEvent")
	indexChanged2.Name = "IndexChanged"

	local selectable = true
	local guid = HttpService:GenerateGUID(false)
	local enabled
	local v = list

	local guiInset = GuiService:GetGuiInset()
	local imageButton = Create("ImageButton")({
		Name = "DropDownFullscreenFrame",
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, if defineFastFlag then guiInset.Y else 0),
		Position = if defineFastFlag then UDim2.new(0, 0, 0, -guiInset.Y) else nil,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		ZIndex = 10,
		Active = true,
		Visible = false,
		Selectable = false,
		AutoButtonColor = false,
		Parent = CoreGui.RobloxGui,
	})

	local function onVREnabled(kind: string)
		if kind ~= "VREnabled" then
			return
		end
		if VRService.VREnabled then
			if isInExperienceUIVREnabled then
				local VrSpatialUi = require(CorePackages2.Workspace.Packages.VrSpatialUi)
				local panelType = VrSpatialUi.Constants.PanelType
				local uiManager = VrSpatialUi.UIManager
				local panelObject = uiManager.getInstance():getPanelObject(panelType.MoreMenu)

				imageButton.Parent = panelObject
				imageButton.BackgroundTransparency = 0.2
			else
				local panel3D = require(CorePackages2.Workspace.Packages.VrCommon).Panel3D
				imageButton.Parent = panel3D.Get("SettingsMenu"):GetGUI()
				imageButton.BackgroundTransparency = 1
			end
		else
			imageButton.Parent = CoreGui.RobloxGui
			imageButton.BackgroundTransparency = 0.2
		end

		if dropDown.UpdateDropDownList then
			dropDown:UpdateDropDownList(v)
		end
	end
	VRService.Changed:Connect(onVREnabled)
	onVREnabled("VREnabled")

	local imageLabel = Create("ImageLabel")({
		Name = "DropDownSelectionFrame",
		Image = "",
		ScaleType = Enum.ScaleType.Stretch,
		SliceCenter = Rect.new(8, 6, 46, 44),
		BackgroundTransparency = Theme.transparency("DropdownListBg", 1),
		BackgroundColor3 = Theme.color("DropdownListBg"),
		Size = UDim2.new(0.6, 0, 0.9, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 10,
		Parent = imageButton,
	})

	Create("UICorner")({
		CornerRadius = Theme.DefaultCornerRadius,
		Parent = imageLabel,
	})

	local scrollingFrame = Create("ScrollingFrame")({
		Name = "DropDownScrollingFrame",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -20, 1, -25),
		Position = UDim2.new(0, 10, 0, 10),
		ZIndex = 10,
		ScrollBarThickness = Theme.DefaultScrollBarThickness,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = imageLabel,
	})

	local selectedCoreObjectChangedConnection
	local flag = false
	local function onMouseButton1Click(a, b)
		if a ~= nil and b ~= Enum.UserInputState.Begin then
			return
		end
		dropDown.DropDownFrame.Selectable = selectable

		object:SetActive(true)

		if imageButton.Visible and usesSelectedObject() then -- inferred equivalent call
			GuiService.SelectedCoreObject = dropDownFrame
		end
		imageButton.Visible = false
		if selectedCoreObjectChangedConnection then
			selectedCoreObjectChangedConnection:Disconnect()
		end
		ContextActionService:UnbindCoreAction(guid .. "Action")
		ContextActionService:UnbindCoreAction(guid .. "FreezeAction")

		enabled.Value = selectable
		flag = false

		if VRService.VREnabled and not isInExperienceUIVREnabled then
			local panel3D = require(CorePackages2.Workspace.Packages.VrCommon).Panel3D
			panel3D.Get("SettingsMenu"):SetSubpanelDepth(imageButton, 0)
		end
	end
	local function fn() end

	local function fn2()
		if not selectable then
			return
		end

		dropDown.DropDownFrame.Selectable = false
		flag = true

		imageButton.Visible = true
		if VRService.VREnabled and not isInExperienceUIVREnabled then
			local panel3D = require(CorePackages2.Workspace.Packages.VrCommon).Panel3D
			panel3D.Get("SettingsMenu"):SetSubpanelDepth(imageButton, 0.5)
		end

		dropDownFrame = dropDown.DropDownFrame
		if dropDown.CurrentIndex and dropDown.CurrentIndex > 0 then
			GuiService.SelectedCoreObject = dropDown.Selections[dropDown.CurrentIndex]
		elseif #dropDown.Selections > 0 then
			GuiService.SelectedCoreObject = dropDown.Selections[1]
		end

		selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
			:Connect(function()
				for i = 1, #dropDown.Selections do
					if GuiService.SelectedCoreObject == dropDown.Selections[i] then
						dropDown.Selections[i].TextColor3 = textColor
					else
						dropDown.Selections[i].TextColor3 = VRService.VREnabled and color2 or color
					end
				end
			end)

		local v = onMouseButton1Click
		if FFlagHideShortcutsWhileIemDropdownActive then
			Service:setHideShortcutBar("InExperienceMenuDropdown", true)
			v = function(a, b)
				onMouseButton1Click(a, b)
				Service:setHideShortcutBar("InExperienceMenuDropdown", false)
			end
		end

		ContextActionService:BindCoreAction(
			guid .. "FreezeAction",
			fn,
			false,
			Enum.UserInputType.Keyboard,
			Enum.UserInputType.Gamepad1
		)
		ContextActionService:BindCoreAction(
			guid .. "Action",
			v,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.Escape
		)

		object:SetActive(false)

		enabled.Value = false
	end

	local text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.ChooseOne")

	local udim = UDim2.new(0.6, 0, 0, 40)
	dropDown.DropDownFrame = MakeButton("DropDownFrame", text, udim, fn2, nil, object)
	dropDown.DropDownFrame.Position = UDim2.new(1, 0, 0.5, 0)
	dropDown.DropDownFrame.AnchorPoint = Vector2.new(1, 0.5)

	enabled = dropDown.DropDownFrame.Enabled
	local dropDownFrameTextLabel = dropDown.DropDownFrame.DropDownFrameTextLabel
	dropDownFrameTextLabel.Position = UDim2.new(0, 15, 0, 0)
	dropDownFrameTextLabel.Size = UDim2.new(1, -50, 1, 0)
	dropDownFrameTextLabel.ClipsDescendants = true
	dropDownFrameTextLabel.TextXAlignment = Enum.TextXAlignment.Left
	local imageLabel2 = Create("ImageLabel")({
		Name = "DropDownImage",
		Image = "rbxasset://textures/ui/Settings/DropDown/DropDown.png",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.new(0, 15, 0, 10),
		Position = UDim2.new(1, -12, 0.5, 0),
		ZIndex = 2,
		Parent = dropDown.DropDownFrame,
	})
	dropDown.DropDownImage = imageLabel2

	local function setSelection(selection)
		local flag = false
		for currentIndex, selection2 in pairs(dropDown.Selections) do
			if currentIndex == selection then
				dropDownFrameTextLabel.Text = selection2.Text
				dropDown.CurrentIndex = currentIndex

				flag = true
			end
		end

		if flag then
			indexChanged2:Fire(selection)
		end
	end

	local function setSelectionByValue(text)
		local flag = false
		for currentIndex, selection in pairs(dropDown.Selections) do
			if selection.Text == text then
				dropDownFrameTextLabel.Text = selection.Text
				dropDown.CurrentIndex = currentIndex

				flag = true
			end
		end

		if flag then
			indexChanged2:Fire(dropDown.CurrentIndex)
		end
		return flag
	end

	local function setIsFaded(vrEnabled) -- 2 equivalent calls inferred from this helper
		if vrEnabled then
			dropDown.DropDownFrame.DropDownFrameTextLabel.TextTransparency = 0.5
			dropDown.DropDownFrame.ImageTransparency = 0.5
			dropDown.DropDownImage.ImageTransparency = 0.5
		else
			dropDown.DropDownFrame.DropDownFrameTextLabel.TextTransparency = 0
			dropDown.DropDownFrame.ImageTransparency = 0
			dropDown.DropDownImage.ImageTransparency = 0
		end
	end

	dropDown.IndexChanged = indexChanged2.Event

	function dropDown:SetSelectionIndex(selectionIndex)
		setSelection(selectionIndex)
	end

	function dropDown:SetSelectionByValue(text)
		return setSelectionByValue(text)
	end

	function dropDown:ResetSelectionIndex()
		dropDown.CurrentIndex = nil
		dropDownFrameTextLabel.Text = text
		onMouseButton1Click()
	end

	function dropDown:GetSelectedIndex()
		return dropDown.CurrentIndex
	end

	function dropDown:SetZIndex(zIndex)
		dropDown.DropDownFrame.ZIndex = zIndex
		imageLabel2.ZIndex = zIndex
		dropDownFrameTextLabel.ZIndex = zIndex
	end

	function dropDown:SetInteractable(visible)
		selectable = visible
		dropDown.DropDownFrame.Selectable = selectable

		if selectable then
			setIsFaded(false) -- inferred equivalent call

			if not VRService.VREnabled then
				dropDown:SetZIndex(2)
			end
		else
			onMouseButton1Click()
			setIsFaded(VRService.VREnabled) -- inferred equivalent call
			if not VRService.VREnabled then
				dropDown:SetZIndex(1)
			end
		end

		enabled.Value = visible and not flag

		dropDown.DropDownImage.Visible = visible
		if visible then
			dropDown.DropDownFrame.ImageTransparency = 0
		else
			dropDown.DropDownFrame.ImageTransparency = 0.5
		end
	end

	function dropDown:SetAutoLocalize(autoLocalize)
		imageButton.AutoLocalize = autoLocalize
	end

	function dropDown:UpdateDropDownList(texts)
		v = texts

		if dropDown.Selections then
			for i = 1, #dropDown.Selections do
				dropDown.Selections[i]:Destroy()
			end
		end

		dropDown.Selections = {}
		dropDown.SelectionInfo = {}

		local vrEnabled = VRService.VREnabled
		local font = vrEnabled and Theme.font(Enum.Font.SourceSansBold, "Bold")
			or Theme.font(Enum.Font.SourceSans, "UtilityText")
		local textSize = vrEnabled and Theme.textSize(36) or Theme.textSize(24, "UtilityText")
		local yOffset = if vrEnabled then 70 else 50
		local v2 = yOffset + 1
		local xOffset = if vrEnabled then 600 else 400
		local sum = 0

		for currentIndex, text in pairs(texts) do
			local frame = Create("Frame")({
				BackgroundTransparency = 0.7,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			})
			Create("UICorner")({
				CornerRadius = Theme.DefaultCornerRadius,
				Parent = frame,
			})

			local text2 = text
			local subtitle = ""
			local isTable = typeof(text) == "table"
			if isTable then
				text2 = text.title
				subtitle = text.subtitle
				sum += 10
			end

			local textButton

			if isTable then
				textButton = Create("TextButton")({
					Name = "Selection" .. tostring(currentIndex),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					TextYAlignment = Enum.TextYAlignment.Top,
					Size = UDim2.new(1, -28, 0, yOffset + 10),
					Position = UDim2.new(0, 14, 0, (currentIndex - 1) * (v2 + 10)),
					TextColor3 = VRService.VREnabled and color2 or color,
					Font = font,
					TextSize = textSize,
					Text = text2,
					ZIndex = 10,
					SelectionImageObject = frame,
					Parent = scrollingFrame,
				})

				Create("TextLabel")({
					Name = "Subtitle" .. tostring(currentIndex),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -28, 0, yOffset * 0.8),
					Position = UDim2.new(0, 14, 0, 15),
					TextColor3 = VRService.VREnabled and color2 or color,
					Font = font,
					TextSize = textSize * 0.8,
					Text = subtitle,
					ZIndex = 10,
					Parent = textButton,
				})
			else
				textButton = Create("TextButton")({
					Name = "Selection" .. tostring(currentIndex),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Size = UDim2.new(1, -28, 0, yOffset),
					Position = UDim2.new(0, 14, 0, (currentIndex - 1) * v2),
					TextColor3 = VRService.VREnabled and color2 or color,
					Font = font,
					TextSize = textSize,
					Text = text,
					ZIndex = 10,
					SelectionImageObject = frame,
					Parent = scrollingFrame,
				})
			end

			if currentIndex == p then
				dropDown.CurrentIndex = currentIndex
				dropDownFrameTextLabel.Text = text2
				textButton.TextColor3 = textColor
			elseif not p and currentIndex == 1 then
				textButton.TextColor3 = textColor
			end

			local function onMouseButton1Click2()
				dropDownFrameTextLabel.Text = textButton.Text
				onMouseButton1Click()
				dropDown.CurrentIndex = currentIndex
				indexChanged2:Fire(currentIndex)
			end

			textButton.MouseButton1Click:Connect(onMouseButton1Click2)

			textButton.MouseEnter:Connect(function()
				if usesSelectedObject() then -- inferred equivalent call
					GuiService.SelectedCoreObject = textButton
				end
			end)

			dropDown.Selections[currentIndex] = textButton
			dropDown.SelectionInfo[textButton] = { Clicked = onMouseButton1Click2 }
		end

		GuiService:RemoveSelectionGroup(guid)
		GuiService:AddSelectionTuple(guid, unpack(dropDown.Selections))

		scrollingFrame.CanvasSize = UDim2.new(1, -20, 0, #texts * v2 + sum)

		local function updateDropDownSize()
			if scrollingFrame.CanvasSize.Y.Offset < imageButton.AbsoluteSize.Y - 10 then
				imageLabel.Size = UDim2.new(
					0,
					xOffset,
					0,
					scrollingFrame.CanvasSize.Y.Offset + 25
				)
			else
				imageLabel.Size = UDim2.new(0, xOffset, 0.9, 0)
			end
		end

		imageButton.Changed:Connect(function(kind)
			if kind ~= "AbsoluteSize" then
				return
			end
			updateDropDownSize()
		end)

		updateDropDownSize()
	end

	dropDown:UpdateDropDownList(list)

	imageButton.MouseButton1Click:Connect(onMouseButton1Click)

	object.PoppedMenu:Connect(function(p)
		if p == imageButton then
			onMouseButton1Click()
		end
	end)

	return dropDown
end

local function CreateSelector(items, p)
	local v = 0

	local selector = {}
	selector.HubRef = nil
	selector.SetSelectionIndex = nil

	if type(items) ~= "table" then
		error("CreateSelector selectionStringTable (first arg) is not a table", 2)
		return selector
	end

	local indexChanged = Instance.new("BindableEvent")
	indexChanged.Name = "IndexChanged"

	local currentInteractable = true

	selector.CurrentIndex = 0

	selector.SelectorFrame = Create("ImageButton")({
		Name = "Selector",
		Image = "",
		AutoButtonColor = false,
		NextSelectionLeft = selector.SelectorFrame,
		NextSelectionRight = selector.SelectorFrame,
		BackgroundTransparency = 1,
		Size = UDim2.new(0.6, 0, 0, 50),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		ZIndex = 2,
		SelectionImageObject = imageLabel,
	})

	local imageButton = Create("ImageButton")({
		Name = "LeftButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, Theme.SelectorArrowButtonWidth, 0, 50),
		Image = "",
		ZIndex = 3,
		Selectable = false,
		SelectionImageObject = imageLabel,
		Parent = selector.SelectorFrame,
	})
	local imageButton2 = Create("ImageButton")({
		Name = "RightButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, Theme.SelectorArrowButtonWidth, 0, 50),
		Image = "",
		ZIndex = 3,
		Selectable = false,
		SelectionImageObject = imageLabel,
		Parent = selector.SelectorFrame,
	})

	local imageLabel2 = Create("ImageLabel")({
		Name = "LeftButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 30),
		Image = "rbxasset://textures/ui/Settings/Slider/Left.png",
		ImageColor3 = imageColor,
		ZIndex = 4,
		Parent = imageButton,
	})
	local imageLabel3 = Create("ImageLabel")({
		Name = "RightButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 30),
		Image = "rbxasset://textures/ui/Settings/Slider/Right.png",
		ImageColor3 = imageColor,
		ZIndex = 4,
		Parent = imageButton2,
	})

	if not isTouchInput() then -- inferred equivalent call
		local function fn(guiObject)
			guiObject.ImageColor3 = imageColor
		end
		local function fn2(guiObject)
			guiObject.ImageColor3 = imageColor2
		end
		addHoverState(imageButton, imageLabel2, fn, fn2)
		addHoverState(imageButton2, imageLabel3, fn, fn2)
	end

	selector.Selections = {}
	local dict = {}
	local imageButtonSet = {}

	local setSelection

	local imageButton3 = Create("ImageButton")({
		Name = "AutoSelectButton",
		BackgroundTransparency = 1,
		Image = "",
		Position = UDim2.new(0, imageButton.Size.X.Offset, 0, 0),
		Size = UDim2.new(1, imageButton.Size.X.Offset * -2, 1, 0),
		Parent = selector.SelectorFrame,
		ZIndex = 2,
		SelectionImageObject = imageLabel,
	})
	imageButton3.MouseButton1Click:Connect(function()
		if not currentInteractable then
			return
		end
		if #selector.Selections <= 1 then
			return
		end
		local selectionIndex = selector.CurrentIndex + 1
		if selectionIndex > #selector.Selections then
			selectionIndex = 1
		end
		if FFlagAddFromUserToIndexChanged then
			setSelection(selectionIndex, 1, true)
		else
			selector:SetSelectionIndex(selectionIndex)
		end
		if usesSelectedObject() then -- inferred equivalent call
			GuiService.SelectedCoreObject = selector.SelectorFrame
		end
	end)
	imageButtonSet[imageButton3] = true

	function setSelection(p: number, scale: number, flag: boolean?)
		for currentIndex, selection in pairs(selector.Selections) do
			local flag2 = currentIndex == p

			local udim = UDim2.new(0, imageButton.Size.X.Offset, 0, 0)
			local udim_2 = UDim2.new(0, imageButton.Size.X.Offset * scale * 3, 0, 0)

			if dict[selection] then
				udim_2 = UDim2.new(0, imageButton.Size.X.Offset * -scale * 3, 0, 0)
			end

			if udim_2.X.Offset < 0 then
				udim_2 = UDim2.new(0, udim_2.X.Offset + selection.AbsoluteSize.X / 4, 0, 0)
			end

			if flag2 then
				dict[selection] = true
				selection.Position = udim_2
				selection.Visible = true
				PropertyTweener(selection, "TextTransparency", 1, 0, 0.165, EaseOutQuad)
				if selection:IsDescendantOf(game) then
					selection:TweenPositionInternal(
						udim,
						Enum.EasingDirection.In,
						Enum.EasingStyle.Quad,
						0.15,
						true
					)
				else
					selection.Position = udim
				end
				selector.CurrentIndex = currentIndex
				if FFlagAddFromUserToIndexChanged then
					indexChanged:Fire(p, flag == true)
				else
					indexChanged:Fire(p)
				end
			elseif dict[selection] then
				dict[selection] = false
				PropertyTweener(selection, "TextTransparency", 0, 1, 0.165, EaseOutQuad)
				if selection:IsDescendantOf(game) then
					selection:TweenPositionInternal(
						udim_2,
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.135,
						true
					)
				else
					selection.Position = udim_2
				end
			end
		end
	end

	local function stepFunc(input, p) -- 4 equivalent calls inferred from this helper
		if not currentInteractable then
			return
		end

		if
			input ~= nil
			and input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Gamepad1
			and input.UserInputType ~= Enum.UserInputType.Gamepad2
			and input.UserInputType ~= Enum.UserInputType.Gamepad3
			and input.UserInputType ~= Enum.UserInputType.Gamepad4
			and input.UserInputType ~= Enum.UserInputType.Keyboard
		then
			return
		elseif usesSelectedObject() then -- inferred equivalent call
			GuiService.SelectedCoreObject = selector.SelectorFrame
		end

		local v = p + selector.CurrentIndex

		local sign = if v > selector.CurrentIndex then 1 else -1

		if v > #selector.Selections then
			v = 1
		elseif v < 1 then
			v = #selector.Selections
		end

		if FFlagAddFromUserToIndexChanged then
			setSelection(v, sign, true)
		else
			setSelection(v, sign)
		end
	end

	local selectedCoreObjectChangedConnection
	local function connectToGuiService() -- 2 equivalent calls inferred from this helper
		selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
			:Connect(function()
				if #selector.Selections <= 0 then
					return
				end

				if
					GuiService.SelectedCoreObject ~= nil
					and imageButtonSet[GuiService.SelectedCoreObject]
					and not VRService.VREnabled
				then
					GuiService.SelectedCoreObject = selector.SelectorFrame
				end
			end)
	end

	selector.IndexChanged = indexChanged.Event

	function selector:SetSelectionIndex(selectionIndex)
		setSelection(selectionIndex, 1)
	end

	function selector:GetSelectedIndex()
		return selector.CurrentIndex
	end

	function selector:SetZIndex(zIndex)
		imageButton.ZIndex = zIndex
		imageButton2.ZIndex = zIndex
		imageLabel2.ZIndex = zIndex
		imageLabel3.ZIndex = zIndex

		for i = 1, #selector.Selections do
			selector.Selections[i].ZIndex = zIndex
		end
	end

	function selector:SetInteractable(interactable)
		currentInteractable = interactable
		selector.SelectorFrame.Selectable = currentInteractable

		imageButton.Active = currentInteractable
		imageButton2.Active = currentInteractable

		imageButton.Visible = currentInteractable
		imageButton2.Visible = currentInteractable

		if currentInteractable then
			for _, selection in pairs(selector.Selections) do
				selection.TextColor3 = Color3.fromRGB(255, 255, 255)
			end
			imageLabel2.ImageColor3 = imageColor
			imageLabel3.ImageColor3 = imageColor
		else
			for _, selection in pairs(selector.Selections) do
				selection.TextColor3 = Theme.color("NotInteractableSelection", Color3.fromRGB(255, 255, 255))
			end
			imageLabel2.ImageColor3 = imageColor3
			imageLabel3.ImageColor3 = imageColor3
		end
	end

	function selector:UpdateOptions(texts)
		for _, selection in pairs(selector.Selections) do
			selection:Destroy()
		end

		dict = {}
		selector.Selections = {}

		for currentIndex, text in pairs(texts) do
			local textLabel = Create("TextLabel")({
				Name = "Selection" .. tostring(currentIndex),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, imageButton.Size.X.Offset * -2, 1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextYAlignment = Enum.TextYAlignment.Center,
				Font = Theme.font(Enum.Font.SourceSans, "UtilityText"),
				TextSize = Theme.textSize(24, "UtilityText"),
				TextWrapped = true,
				Text = text,
				ZIndex = 2,
				Visible = false,
				Parent = selector.SelectorFrame,
			})

			if isTenFootInterface() then -- inferred equivalent call
				textLabel.TextSize = Theme.textSize(36)
			end

			if currentIndex == p then
				selector.CurrentIndex = currentIndex
				textLabel.Position = UDim2.new(0, imageButton.Size.X.Offset, 0, 0)
				textLabel.Visible = true

				dict[textLabel] = true
			else
				dict[textLabel] = false
			end

			selector.Selections[currentIndex] = textLabel
		end

		local visible = #selector.Selections > 1
		imageButton.Visible = visible
		imageButton2.Visible = visible
	end

	local function onVREnabled(kind: string) -- 1 equivalent call inferred from this helper
		if kind ~= "VREnabled" then
			return
		end
		local vrEnabled = VRService.VREnabled
		imageButton.Selectable = vrEnabled
		imageButton2.Selectable = vrEnabled
		imageButton3.Selectable = vrEnabled
	end
	VRService.Changed:Connect(onVREnabled)
	onVREnabled("VREnabled") -- inferred equivalent call

	imageButton.InputBegan:Connect(function(input)
		local result = shouldSelectorArrowStep(input.UserInputType, computed(false), computed2(false))
		if result then
			stepFunc(nil, -1) -- inferred equivalent call
		end
	end)
	imageButton2.InputBegan:Connect(function(input)
		local result = shouldSelectorArrowStep(input.UserInputType, computed(false), computed2(false))
		if result then
			stepFunc(nil, 1) -- inferred equivalent call
		end
	end)

	local currentParent = true
	selector:UpdateOptions(items)

	UserInputService.InputBegan:Connect(function(input)
		if not currentInteractable then
			return
		end
		if not currentParent then
			return
		end

		if
			input.UserInputType ~= Enum.UserInputType.Gamepad1
			and input.UserInputType ~= Enum.UserInputType.Keyboard
		then
			return
		end
		if GuiService.SelectedCoreObject ~= selector.SelectorFrame then
			return
		end

		if
			input.KeyCode == Enum.KeyCode.DPadLeft
			or input.KeyCode == Enum.KeyCode.Left
			or input.KeyCode == Enum.KeyCode.A
		then
			stepFunc(input, -1) -- inferred equivalent call
		elseif
			input.KeyCode == Enum.KeyCode.DPadRight
			or input.KeyCode == Enum.KeyCode.Right
			or input.KeyCode == Enum.KeyCode.D
		then
			stepFunc(input, 1) -- inferred equivalent call
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not currentInteractable then
			return
		end
		if not currentParent then
			v = 0
			return
		end

		if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
			return
		end

		local selectedCoreObject = GuiService.SelectedCoreObject
		if not selectedCoreObject or not selectedCoreObject:IsDescendantOf(selector.SelectorFrame.Parent) then
			return
		end

		if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then
			return
		end

		if input.Position.X > 0.8 and input.Delta.X > 0 and v ~= 1 then
			v = 1
			stepFunc(input, v)
		elseif input.Position.X < -0.8 and input.Delta.X < 0 and v ~= -1 then
			v = -1
			stepFunc(input, v)
		elseif math.abs(input.Position.X) < 0.8 then
			v = 0
		end
	end)

	selector.SelectorFrame.AncestryChanged:Connect(function(_, parent)
		currentParent = parent
		if currentParent then
			connectToGuiService() -- inferred equivalent call
		elseif selectedCoreObjectChangedConnection then
			selectedCoreObjectChangedConnection:Disconnect()
		end
	end)

	addOnResizedCallback(selector.SelectorFrame, function(_, flag) -- inferred equivalent call
		local textSize
		if flag then
			textSize = Theme.textSize(16)
		else
			textSize = isTenFootInterface() and Theme.textSize(36) or Theme.textSize(24, "UtilityText") -- inferred equivalent call
		end

		for _, selection in pairs(selector.Selections) do
			selection.TextSize = textSize
		end
	end)
	connectToGuiService() -- inferred equivalent call

	return selector
end

local function ShowAlert(text, text2, object, callback, flag)
	local instance = CoreGui.RobloxGui
	if instance:FindFirstChild("AlertViewFullScreen") then
		return
	end

	local imageLabel

	local function onVREnabled(kind: string)
		if kind ~= "VREnabled" then
			return
		end
		local settingsMenu
		if VRService.VREnabled then
			if isInExperienceUIVREnabled then
				local VrSpatialUi = require(CorePackages2.Workspace.Packages.VrSpatialUi)
				local panelType = VrSpatialUi.Constants.PanelType
				local uiManager = VrSpatialUi.UIManager
				local panelObject = uiManager.getInstance():getPanelObject(panelType.MoreMenu)
				instance = panelObject
			else
				local panel3D = require(CorePackages2.Workspace.Packages.VrCommon).Panel3D
				settingsMenu = panel3D.Get("SettingsMenu")
				instance = settingsMenu:GetGUI()
			end
		else
			instance = CoreGui.RobloxGui
		end
		if imageLabel and imageLabel.Parent ~= nil then
			imageLabel.Parent = instance
			if VRService.VREnabled and not isInExperienceUIVREnabled then
				settingsMenu:SetSubpanelDepth(imageLabel, 0.5)
			end
		end
	end
	local changedConnection = VRService.Changed:Connect(onVREnabled)

	imageLabel = Create("ImageLabel")({
		Name = "AlertViewBacking",
		Image = "rbxasset://textures/ui/Settings/MenuBarAssets/MenuButton.png",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(8, 6, 46, 44),
		BackgroundTransparency = 1,
		ImageTransparency = 1,

		Size = UDim2.new(0, 400, 0, 350),
		Position = UDim2.new(0.5, -200, 0.5, -175),
		ZIndex = 9,
		Parent = instance,
	})
	onVREnabled("VREnabled")
	if flag or not isInExperienceUIVREnabled and VRService.VREnabled then
		imageLabel.ImageTransparency = 0
	else
		imageLabel.Size = UDim2.new(0.8, 0, 0, 350)
		imageLabel.Position = UDim2.new(0.1, 0, 0.1, 0)
	end

	if CoreGui.RobloxGui.AbsoluteSize.Y <= imageLabel.Size.Y.Offset then
		imageLabel.Size = UDim2.new(
			imageLabel.Size.X.Scale,
			imageLabel.Size.X.Offset,
			imageLabel.Size.Y.Scale,
			CoreGui.RobloxGui.AbsoluteSize.Y
		)
		imageLabel.Position = UDim2.new(
			imageLabel.Position.X.Scale,
			-imageLabel.Size.X.Offset / 2,
			0.5,
			-imageLabel.Size.Y.Offset / 2
		)
	end

	if not flag then
		Create("UICorner")({
			CornerRadius = Theme.DefaultCornerRadius,
			Parent = imageLabel,
		})
		imageLabel.BackgroundColor3 = Theme.color("MenuContainer")
		imageLabel.BackgroundTransparency = Theme.transparency("MenuContainer")
	end

	Create("TextLabel")({
		Name = "AlertViewText",
		BackgroundTransparency = 1,
		Size = UDim2.new(0.95, 0, 0.6, 0),
		Position = UDim2.new(0.025, 0, 0.05, 0),
		Font = Theme.font(Enum.Font.SourceSansBold, "Bold"),
		TextSize = Theme.textSize(36),
		Text = text,
		TextWrapped = true,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 10,
		Parent = imageLabel,
	})

	Create("ImageLabel")({
		Image = "",
		BackgroundTransparency = 1,
	})

	local guid = HttpService:GenerateGUID(false)

	local function fn(_, userInputState)
		if
			VRService.VREnabled
			and (userInputState == Enum.UserInputState.Begin or userInputState == Enum.UserInputState.Cancel)
		then
			return
		end
		if not imageLabel then
			return
		end
		if VRService.VREnabled and not isInExperienceUIVREnabled then
			local panel3D = require(CorePackages2.Workspace.Packages.VrCommon).Panel3D
			panel3D.Get("SettingsMenu"):SetSubpanelDepth(imageLabel, 0)
		end

		imageLabel:Destroy()
		imageLabel = nil
		if callback then
			callback()
		end
		ContextActionService:UnbindCoreAction(guid)
		GuiService.SelectedCoreObject = nil
		if object then
			object:ShowBar()
		end
		if changedConnection then
			changedConnection:Disconnect()
		end
	end

	local udim = UDim2.new(1, -20, 0, 60)
	local udim_2 = UDim2.new(0, 10, 0.65, 0)
	if not flag then
		udim = UDim2.new(0, 200, 0, 50)
		udim_2 = UDim2.new(0.5, -100, 0.65, 0)
	end

	local button, textLabel = MakeButton("AlertViewButton", text2, udim, fn)
	button.Position = udim_2
	button.NextSelectionLeft = button
	button.NextSelectionRight = button
	button.NextSelectionUp = button
	button.NextSelectionDown = button
	button.ZIndex = 9
	textLabel.ZIndex = button.ZIndex
	button.Parent = imageLabel
	if usesSelectedObject() then -- inferred equivalent call
		GuiService.SelectedCoreObject = button
	end

	GuiService.SelectedCoreObject = button

	ContextActionService:BindCoreAction(
		guid,
		fn,
		false,
		Enum.KeyCode.Escape,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.ButtonA
	)

	if object and (isInExperienceUIVREnabled or not VRService.VREnabled) then
		object:HideBar()
		object.Pages.CurrentPage:Hide(1, 1)
	end
end

local function CreateNewSlider(p, p2, p3, text, text2)
	local v = {}

	local max = tonumber(p)
	local value = p2

	local v2 = 0
	local lastTime

	local currentSelectable = true

	local currentEnabledSteps

	local v3 = false
	local flag = false

	local input

	local name = HttpService:GenerateGUID(false)

	if max <= 0 then
		error(
			"CreateNewSlider failed because numOfSteps (first arg) is 0 or negative, please supply a positive integer",
			2
		)
		return
	end

	local v4 = text or text2

	local valueChanged = Instance.new("BindableEvent")
	valueChanged.Name = "ValueChanged"
	local signal = Signal.new()

	v.SliderFrame = Create("ImageButton")({
		Name = "Slider",
		Image = "",
		AutoButtonColor = false,
		NextSelectionLeft = v.SliderFrame,
		NextSelectionRight = v.SliderFrame,
		BackgroundTransparency = 1,
		Size = UDim2.new(0.6, 0, 0, 50),
		AutomaticSize = if v4 then Enum.AutomaticSize.Y else nil,
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		SelectionImageObject = imageLabel,
		ZIndex = 2,
	})

	local frame
	if v4 then
		frame = Create("Frame")({
			Name = "StepsAndButtonsContainer",
			Size = UDim2.new(1, 0, 0, 50),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = v.SliderFrame,
		})

		Create("UIListLayout")({
			Name = "UIListLayout",
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = v.SliderFrame,
		})

		local frame2 = Create("Frame")({
			Name = "SliderLabels",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = v.SliderFrame,
			LayoutOrder = 2,
		})

		Create("UIPadding")({
			Name = "UIPadding",
			PaddingRight = UDim.new(0, 50),
			PaddingLeft = UDim.new(0, 50),
			Parent = frame2,
		})

		local function isWideEnough(): boolean -- 4 equivalent calls inferred from this helper
			return RobloxGui.AbsoluteSize.X > 460
		end
		if text then
			v.LeftLabel = Create("TextLabel")({
				Name = "LeftLabel",
				Text = text,
				Font = Theme.font(Enum.Font.SourceSans, "UtilityRow"),
				TextSize = Theme.textSize(18, "UtilityRow"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = 0.25,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = frame2,
				Visible = isWideEnough(), -- inferred equivalent call
			})
		end

		if text2 then
			v.RightLabel = Create("TextLabel")({
				Name = "RightLabel",
				Text = text2,
				Font = Theme.font(Enum.Font.SourceSans, "UtilityRow"),
				TextSize = Theme.textSize(18, "UtilityRow"),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = 0.25,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextWrapped = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = frame2,
				Visible = isWideEnough(), -- inferred equivalent call
			})
		end

		RobloxGui:GetPropertyChangedSignal("AbsoluteSize"):connect(function()
			if v.LeftLabel then
				v.LeftLabel.Visible = isWideEnough() -- inferred equivalent call
			end

			if v.RightLabel then
				v.RightLabel.Visible = isWideEnough() -- inferred equivalent call
			end
		end)
	end

	v.StepsContainer = Create("Frame")({
		Name = "StepsContainer",
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, -100, 1, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Parent = if v4 then frame else v.SliderFrame,
	})

	local imageButton = Create("ImageButton")({
		Name = "LeftButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, Theme.SelectorArrowButtonWidth, 0, 50),
		Image = "",
		ZIndex = 3,
		Selectable = false,
		SelectionImageObject = imageLabel,
		Active = true,
		Parent = if v4 then frame else v.SliderFrame,
	})
	local imageButton2 = Create("ImageButton")({
		Name = "RightButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, Theme.SelectorArrowButtonWidth, 0, 50),
		Image = "",
		ZIndex = 3,
		Selectable = false,
		SelectionImageObject = imageLabel,
		Active = true,
		Parent = if v4 then frame else v.SliderFrame,
	})

	local imageLabel2 = Create("ImageLabel")({
		Name = "LeftButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 30, 0, 30),
		Image = "rbxasset://textures/ui/Settings/Slider/Less.png",
		ZIndex = 4,
		Parent = imageButton,
		ImageColor3 = isTouchInput() and imageColor2 or imageColor, -- inferred equivalent call
	})
	local imageLabel3 = Create("ImageLabel")({
		Name = "RightButton",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 30, 0, 30),
		Image = "rbxasset://textures/ui/Settings/Slider/More.png",
		ZIndex = 4,
		Parent = imageButton2,
		ImageColor3 = isTouchInput() and imageColor2 or imageColor, -- inferred equivalent call
	})

	if not isTouchInput() then -- inferred equivalent call
		local function fn(guiObject)
			guiObject.ImageColor3 = imageColor
		end
		local function fn2(guiObject)
			guiObject.ImageColor3 = imageColor2
		end

		addHoverState(imageButton, imageLabel2, fn, fn2)
		addHoverState(imageButton2, imageLabel3, fn, fn2)
	end

	v.Steps = {}

	local xScale = 1 / max

	for i = 1, max do
		local imageButton3 = Create("ImageButton")({
			Name = "Step" .. tostring(i),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Active = false,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new((i - 1) * xScale, 2, 0.5, 0),
			Size = UDim2.new(xScale, -4, 0, 24),
			Image = "",
			ZIndex = 3,
			Selectable = false,
			ImageTransparency = 0.36,
			Parent = v.StepsContainer,
			SelectionImageObject = imageLabel,
		})

		if i > value then
			imageButton3.BackgroundColor3 = backgroundColor2
		end

		if i == 1 or i == max then
			Create("UICorner")({
				CornerRadius = Theme.DefaultCornerRadius,
				Parent = imageButton3,
			})
			Create("Frame")({
				Name = "Filler",
				BackgroundColor3 = imageButton3.BackgroundColor3,
				Parent = imageButton3,
				Size = UDim2.new(0.25, 0, 1, 0),
				BorderSizePixel = 0,
				Position = if i == 1 then UDim2.new(0.75, 0, 0, 0) else UDim2.new(0, 0, 0, 0),
			})
		end

		v.Steps[#v.Steps + 1] = imageButton3
	end

	local function hideSelection()
		for i = 1, max do
			v.Steps[i].BackgroundColor3 = backgroundColor2
			if FFlagUIScaleEngineOptions and currentEnabledSteps then
				v.Steps[i].BackgroundTransparency = if currentEnabledSteps[i] then 0 else 0.8
			elseif i == 1 or i == max then
				v.Steps[i].Filler.BackgroundColor3 = backgroundColor2
			end
		end
	end
	local function showSelection()
		for i = 1, max do
			if i > value then
				break
			end
			if FFlagUIScaleEngineOptions and currentEnabledSteps then
				if currentEnabledSteps[i] or i == value and not FFlagUIScaleSliderImprovements then
					v.Steps[i].BackgroundTransparency = 0
					v.Steps[i].BackgroundColor3 = backgroundColor
				end
			else
				v.Steps[i].BackgroundColor3 = backgroundColor
				if i == 1 or i == max then
					v.Steps[i].Filler.BackgroundColor3 = backgroundColor
				end
			end
		end
	end

	local function updateEnabledArrows() -- 3 equivalent calls inferred from this helper
		local v, v5 = false, false
		for i, currentEnabledStep in currentEnabledSteps do
			if currentEnabledStep then
				v = v or i < value
				v5 = v5 or i > value
			end
		end
		imageButton.Visible = currentSelectable and v
		imageButton2.Visible = currentSelectable and v5
	end

	local function setCurrentStep(value2, currentStep)
		if FFlagUIScaleEngineOptions and currentEnabledSteps and not currentStep and value2 ~= value then
			value2 = math.clamp(value2, 1, max)
			local sign = if value2 < value then -1 else 1
			while not currentEnabledSteps[value2] do
				value2 += sign
				if value2 < 1 or value2 > max then
					return
				end
			end
		end
		if not p3 then
			p3 = 0
		end

		imageButton.Visible = true
		imageButton2.Visible = true

		if value2 <= p3 then
			value2 = p3
			imageButton.Visible = false
		end
		if value2 >= max then
			value2 = max
			imageButton2.Visible = false
		end

		if value == value2 then
			if FFlagUIScaleEngineOptions and currentEnabledSteps then
				updateEnabledArrows() -- inferred equivalent call
			end
			return
		end

		value = value2
		if FFlagUIScaleEngineOptions and currentEnabledSteps then
			updateEnabledArrows() -- inferred equivalent call
		end

		hideSelection()
		showSelection()

		lastTime = tick()
		if FFlagUIScaleSliderImprovements and v3 then
			flag = true
		elseif signal then
			signal:fire(value)
		else
			valueChanged:Fire(value)
		end
	end

	local function endDeferredValueChanged() -- 3 equivalent calls inferred from this helper
		v3 = false
		input = nil
		if not flag then
			return
		end
		flag = false
		if signal then
			signal:fire(value)
		else
			valueChanged:Fire(value)
		end
	end

	local function isActivateEvent(input): boolean -- 3 equivalent calls inferred from this helper
		if not input then
			return false
		end
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA
	end

	local function mouseDownFunc(input2, key, flag)
		if not currentSelectable then
			return
		end
		if FFlagUIScaleEngineOptions and currentEnabledSteps and not flag and not currentEnabledSteps[key] then
			return
		end

		if input2 == nil then
			return
		elseif not isActivateEvent(input2) then -- inferred equivalent call
			return
		elseif usesSelectedObject() and not VRService.VREnabled then -- inferred equivalent call
			GuiService.SelectedCoreObject = v.SliderFrame
		end

		if FFlagUIScaleSliderImprovements and input2 ~= input then
			endDeferredValueChanged() -- inferred equivalent call

			v3 = FFlagUIScaleEngineOptions and currentEnabledSteps ~= nil and not flag and not VRService.VREnabled
			input = if v3 then input2 else nil
		end

		if VRService.VREnabled then
			v2 = 0
		elseif flag then
			v2 = key - value
		else
			v2 = 0

			local inputEndedConnection

			local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end

				local x = input.Position.X
				for i = 1, max do
					local x2 = v.Steps[i].AbsolutePosition.X
					local x3 = v.Steps[i].AbsoluteSize.X
					if x >= x2 and x <= x2 + x3 then
						setCurrentStep(i)
						return
					elseif i == 1 and x2 > x then
						setCurrentStep(0)
						return
					elseif i == max and x2 <= x then
						setCurrentStep(i)
						return
					end
				end
			end)
			inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
				if not isActivateEvent(input) then -- inferred equivalent call
					return
				end

				v2 = 0
				inputEndedConnection:Disconnect()
				inputChangedConnection:Disconnect()
				if FFlagUIScaleSliderImprovements and v3 then
					endDeferredValueChanged() -- inferred equivalent call
				end
			end)
		end

		setCurrentStep(key)
	end

	local function mouseUpFunc(input) -- 4 equivalent calls inferred from this helper
		if not currentSelectable then
			return
		elseif not isActivateEvent(input) then -- inferred equivalent call
			return
		end

		v2 = 0
	end

	v.ValueChanged = valueChanged.Event
	if signal then
		v.ValueChanged = signal
	end

	function v:SetValue(value)
		if FFlagUIScaleEngineOptions then
			setCurrentStep(value, currentEnabledSteps ~= nil)
		else
			setCurrentStep(value)
		end
	end

	function v:GetValue()
		return value
	end

	function v:SetEnabledSteps(enabledSteps)
		if not FFlagUIScaleEngineOptions then
			return
		end
		currentEnabledSteps = enabledSteps
		for k, step in v.Steps do
			local filler = step:FindFirstChild("Filler")
			if filler then
				local uiCorner = step:FindFirstChildOfClass("UICorner")
				uiCorner.TopLeftRadius = if k == 1 then Theme.DefaultCornerRadius else UDim.new(0, 0)
				uiCorner.BottomLeftRadius = uiCorner.TopLeftRadius
				uiCorner.TopRightRadius = if k == max then Theme.DefaultCornerRadius else UDim.new(0, 0)
				uiCorner.BottomRightRadius = uiCorner.TopRightRadius
				filler:Destroy()
			end
			local enabledStep = currentSelectable and enabledSteps[k]

			step.BackgroundTransparency = if enabledSteps[k] or k == value then 0 else 0.8
			step.Active = VRService.VREnabled and enabledStep
			step.Selectable = VRService.VREnabled and enabledStep
		end
		hideSelection()
		showSelection()
		updateEnabledArrows() -- inferred equivalent call
	end

	function v:SetInteractable(selectable)
		v2 = 0
		currentSelectable = selectable
		v.SliderFrame.Selectable = selectable
		if currentSelectable then
			showSelection()
		else
			hideSelection()
		end
	end

	function v:SetZIndex(zIndex)
		imageButton.ZIndex = zIndex
		imageButton2.ZIndex = zIndex
		imageLabel2.ZIndex = zIndex
		imageLabel3.ZIndex = zIndex

		for i = 1, #v.Steps do
			v.Steps[i].ZIndex = zIndex
		end
	end

	function v:SetMinStep(minStep)
		if minStep >= 0 and minStep <= max then
			p3 = minStep
		end

		if value <= p3 then
			value = p3
			imageButton.Visible = false
		end
		if value >= max then
			value = max
			imageButton2.Visible = false
		end
	end

	imageButton.InputBegan:Connect(function(input)
		mouseDownFunc(input, value - 1, true)
	end)
	imageButton.InputEnded:Connect(function(input)
		mouseUpFunc(input) -- inferred equivalent call
	end)
	imageButton2.InputBegan:Connect(function(input)
		mouseDownFunc(input, value + 1, true)
	end)
	imageButton2.InputEnded:Connect(function(input)
		mouseUpFunc(input) -- inferred equivalent call
	end)

	local function onVREnabled(kind: string)
		if kind ~= "VREnabled" then
			return
		end
		if VRService.VREnabled then
			imageButton.Selectable = currentSelectable
			imageButton2.Selectable = currentSelectable
			v.SliderFrame.Selectable = currentSelectable

			for i = 1, max do
				if FFlagUIScaleEngineOptions and currentEnabledSteps then
					local currentEnabledStep = currentSelectable and currentEnabledSteps[i]
					v.Steps[i].Selectable = currentEnabledStep
					v.Steps[i].Active = currentEnabledStep
				else
					v.Steps[i].Selectable = currentSelectable
					v.Steps[i].Active = currentSelectable
				end
			end
		else
			imageButton.Selectable = false
			imageButton2.Selectable = false
			v.SliderFrame.Selectable = currentSelectable
			for i = 1, max do
				v.Steps[i].Selectable = false
				v.Steps[i].Active = false
			end
		end
	end
	VRService.Changed:Connect(onVREnabled)
	onVREnabled("VREnabled")

	for i = 1, max do
		v.Steps[i].InputBegan:Connect(function(input)
			mouseDownFunc(input, i)
		end)
		v.Steps[i].InputEnded:Connect(function(input)
			mouseUpFunc(input) -- inferred equivalent call
		end)
	end

	v.SliderFrame.InputBegan:Connect(function(input)
		if VRService.VREnabled then
			local selectedCoreObject = GuiService.SelectedCoreObject
			if not selectedCoreObject or not selectedCoreObject:IsDescendantOf(v.SliderFrame.Parent) then
				return
			end
		end
		mouseDownFunc(input, value)
	end)
	v.SliderFrame.InputEnded:Connect(function(input)
		if VRService.VREnabled then
			local selectedCoreObject = GuiService.SelectedCoreObject
			if not selectedCoreObject or not selectedCoreObject:IsDescendantOf(v.SliderFrame.Parent) then
				return
			end
		end
		mouseUpFunc(input) -- inferred equivalent call
	end)

	local function callback()
		if lastTime == nil then
			return
		end

		local now = tick()
		local elapsed = now - lastTime
		if elapsed >= 0.2 then
			setCurrentStep(value + v2)
		end
	end

	local currentParent = true

	local byKeyCode = {
		[Enum.KeyCode.Thumbstick1] = true,
		[Enum.KeyCode.DPadLeft] = -1,
		[Enum.KeyCode.DPadRight] = 1,
		[Enum.KeyCode.Left] = -1,
		[Enum.KeyCode.Right] = 1,
		[Enum.KeyCode.A] = -1,
		[Enum.KeyCode.D] = 1,
		[Enum.KeyCode.ButtonA] = true,
	}
	UserInputService.InputBegan:Connect(function(input)
		if not currentSelectable then
			return
		end
		if not currentParent then
			return
		end

		if
			input.UserInputType ~= Enum.UserInputType.Gamepad1
			and input.UserInputType ~= Enum.UserInputType.Keyboard
		then
			return
		end
		local selectedCoreObject = GuiService.SelectedCoreObject
		if not selectedCoreObject or not selectedCoreObject:IsDescendantOf(v.SliderFrame.Parent) then
			return
		end

		if FFlagUIScaleSliderImprovements and v3 and byKeyCode[input.KeyCode] then
			endDeferredValueChanged() -- inferred equivalent call
		end

		if byKeyCode[input.KeyCode] == -1 then
			v2 = -1
			setCurrentStep(value - 1)
		elseif byKeyCode[input.KeyCode] == 1 then
			v2 = 1
			setCurrentStep(value + 1)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if not currentSelectable then
			return
		end

		if
			input.UserInputType ~= Enum.UserInputType.Gamepad1
			and input.UserInputType ~= Enum.UserInputType.Keyboard
		then
			return
		end
		local selectedCoreObject = GuiService.SelectedCoreObject
		if not selectedCoreObject or not selectedCoreObject:IsDescendantOf(v.SliderFrame.Parent) then
			return
		end

		if byKeyCode[input.KeyCode] then
			v2 = 0
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not currentSelectable then
			v2 = 0
			return
		end
		if not currentParent then
			v2 = 0
			return
		end

		if input.UserInputType ~= Enum.UserInputType.Gamepad1 then
			return
		end
		local selectedCoreObject = GuiService.SelectedCoreObject
		if not selectedCoreObject or not selectedCoreObject:IsDescendantOf(v.SliderFrame.Parent) then
			return
		end
		if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then
			return
		end

		if input.Position.X > 0.8 and input.Delta.X > 0 and v2 ~= 1 then
			v2 = 1
			setCurrentStep(value + 1)
		elseif input.Position.X < -0.8 and input.Delta.X < 0 and v2 ~= -1 then
			v2 = -1
			setCurrentStep(value - 1)
		elseif math.abs(input.Position.X) < 0.8 then
			v2 = 0
		end
	end)

	local changed = false
	GuiService.Changed:Connect(function(kind)
		if kind ~= "SelectedCoreObject" then
			return
		end

		local selectedCoreObject = GuiService.SelectedCoreObject
		local isDescendant = selectedCoreObject and selectedCoreObject:IsDescendantOf(v.SliderFrame.Parent)
		if isDescendant then
			if not changed then
				changed = true
				lastTime = tick()
				RunService:BindToRenderStep(name, Enum.RenderPriority.Input.Value + 1, callback)
			end
		elseif changed then
			changed = false
			RunService:UnbindFromRenderStep(name)
		end
	end)

	v.SliderFrame.AncestryChanged:Connect(function(_, parent)
		currentParent = parent
	end)

	setCurrentStep(value)

	return v
end

local yOffset = 50

if v then
	yOffset = 90
end

local yOffsets = {}
local function AddNewRow(object, text, kind: string, p, p2, p3, text2, text3, text4, interactable)
	local yOffset2 = 0
	local flag = kind ~= "TextBox"

	if yOffsets[object] then
		yOffset2 = yOffsets[object]
	end

	local imageButton = Create("ImageButton")({
		Name = text .. "Frame",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(2, 2, 18, 18),
		ImageTransparency = 1,
		Active = false,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, yOffset),
		AutomaticSize = if text2 or text3 or text4 then Enum.AutomaticSize.Y else nil,

		Position = UDim2.new(0, 0, 0, yOffset2),
		ZIndex = 2,
		Selectable = false,
		SelectionImageObject = imageLabel,
		Parent = object.Page,
	})

	imageButton.BackgroundColor3 = Theme.color("RowFrameBackground")
	imageButton.ImageColor3 = imageButton.BackgroundColor3
	Create("UICorner")({
		CornerRadius = Theme.DefaultCornerRadius,
		Parent = imageButton,
	})

	if imageButton and p3 then
		imageButton.Position = UDim2.new(
			imageButton.Position.X.Scale,
			imageButton.Position.X.Offset,
			imageButton.Position.Y.Scale,
			imageButton.Position.Y.Offset + p3
		)
	end

	local textLabel

	if text2 then
		local frame = Create("Frame")({
			Name = text .. "RowLabelAndDescriptionFrame",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(0.4, -20, 0, 50),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = imageButton,
		})

		textLabel = Create("TextLabel")({
			Name = text .. "Label",
			Text = text,
			Font = Theme.font(Enum.Font.SourceSansBold, "UtilityRow"),
			TextSize = Theme.textSize(16, "UtilityRow"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			ZIndex = 2,
			Parent = frame,
			LayoutOrder = 1,
		})

		Create("TextLabel")({
			Name = text .. "Description",
			Text = text2,
			Font = Theme.font(Enum.Font.SourceSans, "UtilityRow"),
			TextSize = Theme.textSize(18, "UtilityRow"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0.25,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 2,
			Parent = frame,
			LayoutOrder = 2,
		})

		Create("UIListLayout")({
			Name = text .. "UIListLayout",
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			Parent = frame,
		})

		Create("UIPadding")({
			Name = text .. "UIListLayout",
			PaddingBottom = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
			Parent = frame,
		})
	else
		textLabel = Create("TextLabel")({
			Name = text .. "Label",
			Text = text,
			Font = Theme.font(Enum.Font.SourceSansBold, "UtilityRow"),
			TextSize = Theme.textSize(16, "UtilityRow"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.4, -20, 1, 0),
			Position = UDim2.new(0, 10, 0, 0),
			ZIndex = 2,
			Parent = imageButton,
		})

		Create("UIPadding")({
			Name = text .. "UIPadding",
			PaddingBottom = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
			Parent = textLabel,
		})
	end

	if not flag then
		textLabel.Text = ""
	end

	local function onResized(_, portrait) -- 1 equivalent call inferred from this helper
		if portrait then
			textLabel.TextSize = Theme.textSize(16, "UtilityRow")
		else
			textLabel.TextSize = isTenFootInterface() and Theme.textSize(36) or Theme.textSize(24, "UtilityText") -- inferred equivalent call
		end
	end

	getViewportSize() -- inferred equivalent call
	onResized(nil, isPortrait()) -- inferred equivalent call

	addOnResizedCallback(imageButton, onResized) -- inferred equivalent call

	local selection
	local v
	if kind == "Slider" then
		v = CreateNewSlider(p, p2, nil, text3, text4)
		v.SliderFrame.Parent = imageButton
		selection = v.SliderFrame
	elseif kind == "Selector" then
		v = CreateSelector(p, p2)
		v.SelectorFrame.Parent = imageButton
		selection = v.SelectorFrame
	elseif kind == "DropDown" then
		v = CreateDropDown(p, p2, object.HubRef)
		v.DropDownFrame.Parent = imageButton
		selection = v.DropDownFrame
	elseif kind == "TextBox" then
		local imageLabel2 = Create("ImageLabel")({
			Image = "",
			BackgroundTransparency = 1,
		})

		v = {}
		v.HubRef = nil

		local textBox = Create("TextBox")({
			AnchorPoint = Vector2.new(1, 0.5),
			Size = UDim2.new(0.6, 0, 1, 0),
			Position = UDim2.new(1, 0, 0.5, 0),
			Text = text,
			TextColor3 = Color3.fromRGB(49, 49, 49),
			BackgroundTransparency = Theme.transparency("ControlInputBackground", 0.5),
			BorderSizePixel = 0,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Font = Theme.font(Enum.Font.SourceSans, "UtilityText"),
			TextSize = Theme.textSize(24, "UtilityText"),
			ZIndex = 2,
			SelectionImageObject = imageLabel2,
			ClearTextOnFocus = false,
			Interactable = interactable,
			Parent = imageButton,
		})
		selection = textBox

		textBox.Focused:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				GuiService.SelectedCoreObject = textBox
			end

			if textBox.Text == text then
				textBox.Text = ""
			end
		end)
		if p3 then
			textBox.Position = UDim2.new(
				textBox.Position.X.Scale,
				textBox.Position.X.Offset,
				textBox.Position.Y.Scale,
				textBox.Position.Y.Offset + p3
			)
		end

		selection.SelectionGained:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				textBox.BackgroundTransparency = Theme.transparency("ControlInputBackground", 0.1)

				if v.HubRef then
					v.HubRef:ScrollToFrame(selection)
				end
			end
		end)
		selection.SelectionLost:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				textBox.BackgroundTransparency = Theme.transparency("ControlInputBackground", 0.5)
			end
		end)

		local function onMouseEnter()
			local dropDownFullscreenFrame = CoreGui.RobloxGui:FindFirstChild("DropDownFullscreenFrame")
			if dropDownFullscreenFrame and dropDownFullscreenFrame.Visible then
				return
			end

			local selectedCoreObject = selection

			if
				selectedCoreObject
				and selectedCoreObject.Visible
				and selectedCoreObject.ZIndex > 1
				and usesSelectedObject() -- inferred equivalent call
				and object.Active
			then
				GuiService.SelectedCoreObject = selectedCoreObject
			end
		end
		local function processInput(input)
			if
				input.UserInputState == Enum.UserInputState.Begin
				and input.KeyCode == Enum.KeyCode.Return
				and GuiService.SelectedCoreObject == selection
			then
				textBox:CaptureFocus()
			end
		end
		textBox.MouseEnter:Connect(onMouseEnter)

		UserInputService.InputBegan:Connect(processInput)
	elseif kind == "TextEntry" then
		local imageLabel2 = Create("ImageLabel")({
			Image = "",
			BackgroundTransparency = 1,
		})

		v = {}
		v.HubRef = nil

		local textBox = Create("TextBox")({
			AnchorPoint = Vector2.new(1, 0.5),
			Size = UDim2.new(0.4, -10, 0, 40),
			Position = UDim2.new(1, 0, 0.5, 0),
			Text = text,
			TextColor3 = Color3.fromRGB(178, 178, 178),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false,
			Font = Theme.font(Enum.Font.SourceSans, "UtilityText"),
			TextSize = Theme.textSize(24, "UtilityText"),
			ZIndex = 2,
			SelectionImageObject = imageLabel2,
			ClearTextOnFocus = false,
			Parent = imageButton,
		})
		selection = textBox

		textBox.Focused:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				GuiService.SelectedCoreObject = textBox
			end

			if textBox.Text == text then
				textBox.Text = ""
			end
		end)
		if p3 then
			textBox.Position = UDim2.new(
				textBox.Position.X.Scale,
				textBox.Position.X.Offset,
				textBox.Position.Y.Scale,
				textBox.Position.Y.Offset + p3
			)
		end

		selection.SelectionGained:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				textBox.BackgroundTransparency = 0.8

				if v.HubRef then
					v.HubRef:ScrollToFrame(selection)
				end
			end
		end)
		selection.SelectionLost:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				textBox.BackgroundTransparency = 1
			end
		end)

		local function onMouseEnter()
			local dropDownFullscreenFrame = CoreGui.RobloxGui:FindFirstChild("DropDownFullscreenFrame")
			if dropDownFullscreenFrame and dropDownFullscreenFrame.Visible then
				return
			end

			local selectedCoreObject = selection

			if
				selectedCoreObject
				and selectedCoreObject.Visible
				and selectedCoreObject.ZIndex > 1
				and usesSelectedObject() -- inferred equivalent call
				and object.Active
			then
				GuiService.SelectedCoreObject = selectedCoreObject
			end
		end
		local function processInput(input)
			if
				input.UserInputState == Enum.UserInputState.Begin
				and input.KeyCode == Enum.KeyCode.Return
				and GuiService.SelectedCoreObject == selection
			then
				textBox:CaptureFocus()
			end
		end
		imageButton.MouseEnter:Connect(onMouseEnter)

		function v:SetZIndex(zIndex)
			textBox.ZIndex = zIndex
		end

		function v:SetInteractable(selectable)
			textBox.Selectable = selectable
			if selectable then
				textBox.TextColor3 = Color3.fromRGB(178, 178, 178)
				textBox.ZIndex = 2
			else
				textBox.TextColor3 = Color3.fromRGB(49, 49, 49)
				textBox.ZIndex = 1
			end
		end

		function v:SetValue(text)
			textBox.Text = text
		end

		local valueChanged = Instance.new("BindableEvent")
		valueChanged.Name = "ValueChanged"

		textBox.FocusLost:Connect(function()
			valueChanged:Fire(textBox.Text)
		end)

		v.ValueChanged = valueChanged.Event

		UserInputService.InputBegan:Connect(processInput)
	end

	v.Name = text .. "ValueChanger"

	local setAutoLocalize = v.SetAutoLocalize
	function v.SetAutoLocalize(p, autoLocalize)
		imageButton.AutoLocalize = autoLocalize
		if setAutoLocalize then
			setAutoLocalize(p, autoLocalize)
		end
	end

	yOffset2 += yOffset
	if p3 then
		yOffset2 += p3
	end

	yOffsets[object] = yOffset2

	if flag then
		local function onMouseEnter()
			local dropDownFullscreenFrame = CoreGui.RobloxGui:FindFirstChild("DropDownFullscreenFrame")
			if dropDownFullscreenFrame and dropDownFullscreenFrame.Visible then
				return
			end

			local sliderFrame = v.SliderFrame or v.SliderFrame or v.DropDownFrame or v.SelectorFrame

			if
				sliderFrame
				and sliderFrame.Visible
				and sliderFrame.ZIndex > 1
				and usesSelectedObject() -- inferred equivalent call
				and object.Active
			then
				GuiService.SelectedCoreObject = sliderFrame
			end
		end
		imageButton.MouseEnter:Connect(onMouseEnter)

		local function onVREnabled(kind: string) -- 1 equivalent call inferred from this helper
			if kind == "VREnabled" then
				if VRService.VREnabled then
					imageButton.Selectable = true
					imageButton.Active = true
					selection.Active = true
					GuiService.Changed:Connect(function(kind)
						if kind == "SelectedCoreObject" then
							local selectedCoreObject = GuiService.SelectedCoreObject
							if
								selectedCoreObject
								and (
									selectedCoreObject == imageButton
									or selectedCoreObject:IsDescendantOf(imageButton)
								)
							then
								imageButton.ImageTransparency = Theme.transparency("RowFrameBackground", 0.5)
							else
								imageButton.ImageTransparency = 1
							end
							imageButton.BackgroundTransparency = 1
						end
					end)
				else
					imageButton.Selectable = false
					imageButton.Active = false
				end
			end
		end
		VRService.Changed:Connect(onVREnabled)
		onVREnabled("VREnabled") -- inferred equivalent call

		selection.SelectionGained:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				if VRService.VREnabled then
					imageButton.ImageTransparency = 0.5
					imageButton.BackgroundTransparency = 1
				else
					imageButton.ImageTransparency = 1
					imageButton.BackgroundTransparency = Theme.transparency("RowFrameBackground", 0.5)
				end

				if v.HubRef then
					v.HubRef:ScrollToFrame(imageButton)
				end
			end
		end)
		selection.SelectionLost:Connect(function()
			if usesSelectedObject() then -- inferred equivalent call
				imageButton.ImageTransparency = 1
				imageButton.BackgroundTransparency = 1
			end
		end)
	end

	object:AddRow(imageButton, textLabel, v, p3, false)

	v.Selection = selection

	return imageButton, textLabel, v
end

local function AddNewRowObject(object, text, state, p, flag, text2)
	local yOffset2 = 0

	if yOffsets[object] then
		yOffset2 = yOffsets[object]
	end

	local imageButton = Create("ImageButton")({
		Name = text .. "Frame",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		Image = "rbxasset://textures/ui/VR/rectBackgroundWhite.png",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 10, 10),
		ImageTransparency = 1,
		Active = false,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, yOffset),
		Position = UDim2.new(0, 0, 0, yOffset2),
		ZIndex = 2,
		Selectable = false,
		SelectionImageObject = imageLabel,
		Parent = object.Page,
	})

	imageButton.BackgroundColor3 = Theme.color("RowFrameBackground")
	imageButton.ImageColor3 = imageButton.BackgroundColor3
	imageButton.SelectionGained:Connect(function()
		imageButton.BackgroundTransparency = Theme.transparency("RowFrameBackground", 0.5)
	end)
	imageButton.SelectionLost:Connect(function()
		imageButton.BackgroundTransparency = 1
	end)

	Create("UICorner")({
		CornerRadius = Theme.DefaultCornerRadius,
		Parent = imageButton,
	})

	local textLabel

	if FFlagEnablePioneerIGMAccountSection and text2 then
		local frame = Create("Frame")({
			Name = text .. "RowLabelAndDescriptionFrame",
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(0.4, -20, 0, 50),
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = imageButton,
		})

		textLabel = Create("TextLabel")({
			Name = text .. "Label",
			Text = text,
			Font = Theme.font(Enum.Font.SourceSansBold, "UtilityRow"),
			TextSize = Theme.textSize(16, "UtilityRow"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			ZIndex = 2,
			Parent = frame,
			LayoutOrder = 1,
		})

		Create("TextLabel")({
			Name = text .. "Description",
			Text = text2,
			Font = Theme.font(Enum.Font.SourceSans, "UtilityRow"),
			TextSize = Theme.textSize(18, "UtilityRow"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0.25,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 2,
			Parent = frame,
			LayoutOrder = 2,
		})

		Create("UIListLayout")({
			Name = text .. "UIListLayout",
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			Parent = frame,
		})

		Create("UIPadding")({
			Name = text .. "UIPadding",
			PaddingBottom = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
			Parent = frame,
		})
	else
		textLabel = Create("TextLabel")({
			Name = text .. "Label",
			Text = text,
			Font = Theme.font(Enum.Font.SourceSansBold, "UtilityRow"),
			TextSize = Theme.textSize(16, "UtilityRow"),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(0.4, -20, 1, 0),
			Position = UDim2.new(0, 10, 0, 0),
			ZIndex = 2,
			Parent = imageButton,
		})

		Create("UIPadding")({
			Name = text .. "UIPadding",
			PaddingBottom = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
			Parent = textLabel,
		})
	end

	addOnResizedCallback(imageButton, function(_, flag2) -- inferred equivalent call
		if flag then
			UDim2.new(0, 200, 1, 0)
		end
		if flag2 then
			textLabel.TextSize = Theme.textSize(16, "UtilityRow")
		else
			textLabel.TextSize = isTenFootInterface() and Theme.textSize(36) or Theme.textSize(24, "UtilityText") -- inferred equivalent call
		end
	end)

	if p then
		imageButton.Position = UDim2.new(
			imageButton.Position.X.Scale,
			imageButton.Position.X.Offset,
			imageButton.Position.Y.Scale,
			imageButton.Position.Y.Offset + p
		)
	end

	yOffset2 += yOffset
	if p then
		yOffset2 += p
	end

	yOffsets[object] = yOffset2

	local function onMouseEnter()
		if imageButton.Visible then
			GuiService.SelectedCoreObject = imageButton
		end
	end
	imageButton.MouseEnter:Connect(onMouseEnter)

	state.SelectionImageObject = imageLabel

	state.SelectionGained:Connect(function()
		if VRService.VREnabled then
			imageButton.ImageTransparency = Theme.transparency("RowFrameBackground", 0.5)
			imageButton.BackgroundTransparency = 1
		else
			imageButton.ImageTransparency = 1
			imageButton.BackgroundTransparency = Theme.transparency("RowFrameBackground", 0.5)
		end
	end)
	state.SelectionLost:Connect(function()
		imageButton.ImageTransparency = 1
		imageButton.BackgroundTransparency = 1
	end)

	state.Parent = imageButton

	object:AddRow(imageButton, textLabel, state, p, true)
	return imageButton
end

local Utility = {}

function Utility:GetEaseLinear()
	return Linear
end
function Utility:GetEaseOutQuad()
	return EaseOutQuad
end
function Utility:GetEaseInOutQuad()
	return EaseInOutQuad
end

function Utility:CreateNewSlider(p, p2, p3, text, text2)
	return CreateNewSlider(p, p2, p3, text, text2)
end

function Utility:CreateNewSelector(items, p)
	return CreateSelector(items, p)
end

function Utility:CreateNewDropDown(list, p)
	return CreateDropDown(list, p, nil)
end

function Utility:AddNewRow(object, text, p, p2, p3, p4, text2, text3, text4, interactable)
	return AddNewRow(
		object,
		text,
		p,
		p2,
		p3,
		p4,
		text2,
		text3,
		text4,
		interactable
	)
end

function Utility:AddNewRowObject(object, text, state, p, p2, text2)
	return AddNewRowObject(object, text, state, p, p2, text2)
end

function Utility:ShowAlert(text, text2, object, callback, p)
	ShowAlert(text, text2, object, callback, p)
end

function Utility:IsSmallTouchScreen()
	return isSmallTouchScreen() -- inferred equivalent call
end

function Utility:IsPortrait()
	return isPortrait() -- inferred equivalent call
end

local function isUsingGamepad() -- 1 equivalent call inferred from this helper
	return set[UserInputService:GetLastInputType()] or false
end

function Utility:IsUsingGamepad()
	return isUsingGamepad() -- inferred equivalent call
end

function Utility:MakeStyledButton(p, text, size, callback, p2, p3)
	return MakeButton(p, text, size, callback, p2, p3)
end

function Utility:MakeStyledImageButton(p, image, size, size2, callback, p2, p3, p4)
	return MakeImageButton(p, image, size, size2, callback, p2, p3, p4)
end

function Utility:AddButtonRow(p, p2, text, p3, p4, p5)
	return AddButtonRow(p, p2, text, p3, p4, p5)
end

function Utility:MakeFocusState(instance, name)
	return MakeRoundedRectFocusState(instance, name)
end

function Utility:CreateSignal()
	return CreateSignal()
end

function Utility:UsesSelectedObject()
	return usesSelectedObject() -- inferred equivalent call
end

function Utility:TweenProperty(instance, p, value, p2, p3, callback, callback2)
	return PropertyTweener(instance, p, value, p2, p3, callback, callback2)
end

function Utility:OnResized(p, callback)
	return addOnResizedCallback(p, callback)
end

function Utility:FireOnResized()
	local viewportSize = getViewportSize() -- inferred equivalent call
	local utilityIsPortrait = Utility:IsPortrait()

	for _, fn in pairs(dict) do
		fn(viewportSize, utilityIsPortrait)
	end
end

function Utility:Lerp(t, alpha, p)
	return (1 - t) * alpha + t * p
end

function Utility:Round(p: number): number
	return p % 1 >= 0.5 and math.ceil(p) or math.floor(p)
end

function Utility:IsExperienceOlderThanOneWeek(expected): boolean
	if expected ~= nil and expected.Created ~= nil then
		local dateTime = DateTime.fromIsoDate(expected.Created)
		local unixTimestampMillis = dateTime.UnixTimestampMillis
		local v = Workspace:GetServerTimeNow() * 1000

		if v - unixTimestampMillis > 604_800_000 then
			return true
		end
	end

	return false
end

return Utility