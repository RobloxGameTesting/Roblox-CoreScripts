local PromptCreator = {}

local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")

local defineFastFlag = game:DefineFastFlag("PromptCreatorTransientDialog", false)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local TenFootInterface = require(Modules:WaitForChild("TenFootInterface"))
local FFlagVRFlatPresentationCoreScripts = require(Modules.Flags.FFlagVRFlatPresentationCoreScripts)
local VRService = if FFlagVRFlatPresentationCoreScripts then game:GetService("VRService") else nil
local vr = Modules:WaitForChild("VR")
local Dialog = require(vr:WaitForChild("Dialog"))

local dialog
local frame
local frame2

function getViewportSize()
	while not game.Workspace.CurrentCamera do
		game.Workspace.Changed:Wait()
	end
	assert(game.Workspace.CurrentCamera, "")

	while
		game.Workspace.CurrentCamera.ViewportSize == Vector2.new(0, 0)
		or game.Workspace.CurrentCamera.ViewportSize == Vector2.new(1, 1)
	do
		game.Workspace.CurrentCamera.Changed:Wait()
	end

	return game.Workspace.CurrentCamera.ViewportSize
end

local isEnabled = TenFootInterface:IsEnabled()
local flag = false
local flag2 = UserInputService.TouchEnabled == true and UserInputService.MouseEnabled == false
local v = flag2 and getViewportSize().Y <= 370
local v2 = flag2 and not v

local isCurrentlyPrompting = false

local flag3 = false
local coreGuiNavigationEnabled = false
local guiNavigationEnabled = false
local autoSelectGuiEnabled = false

local options = {
	WindowTitle = "Confirm",
	MainText = "Is this okay?",
	ConfirmationText = "Confirm",
	CancelText = "Cancel",
	CancelActive = true,
	StripeColor = Color3.new(0.01, 0.72, 0.34),
	Image = nil,
	ImageConsoleVR = nil,
	PromptCompletedCallback = nil,
}

local promptCompletedCallback
local v3

local connections = {}

local udim = UDim2.new(0, 438, 0, 300)
local udim_2 = UDim2.new(0.5, -219, 0, -300)
local udim_3 = UDim2.new(0.5, -219, 0.5, -150)

local yOffset = 52

local v4 = 24

if isEnabled or flag then
	udim = UDim2.new(1, 0, 0, 690)
	udim_2 = UDim2.new(0, 0, 0, -690)
	udim_3 = UDim2.new(0, 0, 0.5, -345)
elseif v then
	udim = UDim2.new(0.9, 0, 0.9, 0)
	udim_2 = UDim2.new(0.05, 0, -0.9, 0)
	udim_3 = UDim2.new(0.05, 0, 0.05, 0)
elseif v2 then
	udim = UDim2.new(0, 400, 0, 305)
	udim_2 = UDim2.new(0.5, -200, 0, -305)
	udim_3 = UDim2.new(0.5, -200, 0.5, -152)
end

if v then
	yOffset = 44
end

if isEnabled or flag then
	v4 = 42
end

local function createFrame(name, size, position, backgroundTransparency, backgroundColor)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = position or UDim2.new(0, 0, 0, 0)
	frame.BackgroundTransparency = backgroundTransparency
	frame.BackgroundColor3 = backgroundColor or Color3.new()
	frame.BorderSizePixel = 0
	frame.ZIndex = 8

	return frame
end

local function createTextLabel(name, size, position, font, textSize, text)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.Size = size or UDim2.new(0, 0, 0, 0)
	textLabel.Position = position
	textLabel.BackgroundTransparency = 1
	textLabel.Font = font
	textLabel.TextSize = textSize
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Text = text
	textLabel.ZIndex = 8

	return textLabel
end

local function createScrollingTextLabel(name, size, position, font, fontSize, mainText, scrollBarThickness)
	local textLabel = createTextLabel(name, size, position, font, fontSize, mainText)
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Top
	textLabel.TextWrapped = true

	local textSize = TextService:GetTextSize(mainText, fontSize, font, Vector2.new(size.X.Offset, 10000))

	if textSize.Y > size.Y.Offset then
		local vector2 = Vector2.new(size.X.Offset - (scrollBarThickness + 20), 10000)
		local textServiceTextSize = TextService:GetTextSize(mainText, fontSize, font, vector2)

		local scrollingTextParent = Instance.new("Frame")
		scrollingTextParent.Name = "ScrollingTextParent"
		scrollingTextParent.BackgroundTransparency = 1
		scrollingTextParent.BackgroundColor3 = Color3.new(1, 1, 1)
		scrollingTextParent.BorderSizePixel = 0
		scrollingTextParent.Position = position
		scrollingTextParent.Size = size - UDim2.new(0, scrollBarThickness * 2, 0, 0)

		local scrollingFrame = Instance.new("ScrollingFrame")
		scrollingFrame.Selectable = true
		scrollingFrame.Name = "ScrollingFrame"
		scrollingFrame.BackgroundTransparency = 1
		scrollingFrame.BackgroundColor3 = Color3.new(1, 1, 1)
		scrollingFrame.BorderSizePixel = 0
		scrollingFrame.Position = UDim2.new(0, 0, 0, 0)
		scrollingFrame.Size = size
		scrollingFrame.CanvasSize = UDim2.new(0, vector2.X - scrollBarThickness * 2, 0, textServiceTextSize.Y)
		scrollingFrame.ScrollBarThickness = scrollBarThickness
		scrollingFrame.SelectionImageObject = Instance.new("ImageLabel")
		scrollingFrame.SelectionImageObject.Name = "EmptySelectionImage"
		scrollingFrame.SelectionImageObject.BackgroundTransparency = 1
		scrollingFrame.SelectionImageObject.Image = ""
		scrollingFrame.Active = false

		scrollingFrame.SelectionGained:connect(function()
			scrollingTextParent.BackgroundTransparency = 0.15
		end)

		scrollingFrame.SelectionLost:connect(function()
			scrollingTextParent.BackgroundTransparency = 1
		end)

		textLabel.Position = UDim2.new(0, 10, 0, 0)
		textLabel.Size = UDim2.new(0, vector2.X, 0, textServiceTextSize.Y)
		textLabel.Parent = scrollingFrame

		scrollingFrame.Parent = scrollingTextParent

		return scrollingTextParent
	end

	return textLabel
end

local function createImageLabel(name, size, position, image, callback) -- 3 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.Size = size
	imageLabel.BackgroundTransparency = 1
	imageLabel.Position = position
	imageLabel.Image = image

	if callback then
		callback(imageLabel)
	end

	return imageLabel
end

local function createImageButtonWithText(name, size, position, image, image2, text, font)
	local imageButton = Instance.new("ImageButton")
	imageButton.Name = name
	imageButton.Size = size
	imageButton.Position = position
	imageButton.Image = image
	imageButton.BackgroundTransparency = 1
	imageButton.AutoButtonColor = false
	imageButton.ZIndex = 8
	imageButton.Modal = true
	imageButton.Selectable = true
	imageButton.SelectionImageObject = Instance.new("ImageLabel")
	imageButton.SelectionImageObject.Name = "EmptySelectionImage"
	imageButton.SelectionImageObject.BackgroundTransparency = 1
	imageButton.SelectionImageObject.Image = ""

	local textLabel = createTextLabel(name .. "Text", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), font, v4, text)
	textLabel.ZIndex = 9
	textLabel.Parent = imageButton

	imageButton.MouseEnter:connect(function()
		imageButton.Image = image2
	end)
	imageButton.MouseLeave:connect(function()
		imageButton.Image = image
	end)
	imageButton.MouseButton1Click:connect(function()
		imageButton.Image = image
	end)
	imageButton.SelectionGained:connect(function()
		imageButton.Image = image2
	end)
	imageButton.SelectionLost:connect(function()
		imageButton.Image = image
	end)

	return imageButton
end

local function createPromptDialog()
	frame = createFrame("PromptDialog", udim, udim_2, 1, nil)
	frame.Visible = false
	frame.Active = true
	frame.Parent = RobloxGui

	frame2 = createFrame("ContainerFrame", UDim2.new(1, 0, 1, 0), nil, 0.36, Color3.new(0, 0, 0))
	frame2.ZIndex = 8
	frame2.Parent = frame
end

local function destroyPromptDialog() -- 1 equivalent call inferred from this helper
	if frame then
		frame:Destroy()
		frame = nil
		frame2 = nil
	end
end

function AddDefaultsToPromptOptions(options, items)
	for k, option in pairs(items) do
		if options[k] == nil then
			options[k] = option
		end
	end
end

function CreatePromptVRorConsole(data)
	local xOffset = 90

	if data.ImageConsoleVR then
		local imageLabel = createImageLabel( -- inferred equivalent call
			"Image",
			UDim2.new(0, 600, 0, 600),
			UDim2.new(0, 100, 0, 45),
			data.ImageConsoleVR,
			data.FetchImageFunctionConsoleVR
		)
		imageLabel.ZIndex = 9
		imageLabel.Parent = frame2

		xOffset = 800
	end

	local textLabel = createTextLabel(
		"WindowTitle",
		UDim2.new(0, 800, 0, 60),
		UDim2.new(0, xOffset, 0, 60),
		Enum.Font.SourceSansBold,
		48,
		data.WindowTitle
	)
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	textLabel.Parent = frame2
	textLabel.ZIndex = 9

	local frame = createFrame(
		"ColorStripe",
		UDim2.new(0, 832, 0, 4),
		UDim2.new(0, xOffset, 0, 120),
		0,
		data.StripeColor
	)
	frame.ZIndex = 9
	frame.Parent = frame2

	local scrollingTextLabel = createScrollingTextLabel(
		"MainText",
		UDim2.new(0, 800, 0, 450),
		UDim2.new(0, xOffset, 0, 152),
		Enum.Font.SourceSansBold,
		44,
		data.MainText,
		16
	)
	scrollingTextLabel.Parent = frame2

	local rect = Rect.new(8, 8, 56, 56)
	local slice = Enum.ScaleType.Slice

	local imageButtonWithText = createImageButtonWithText(
		"ConfirmButton",
		UDim2.new(0, 320, 0, 80),
		UDim2.new(0, xOffset, 1, -125),
		"rbxasset://textures/ui/VR/button.png",
		"rbxasset://textures/ui/VR/buttonSelected.png",
		data.ConfirmationText,
		Enum.Font.SourceSans
	)

	imageButtonWithText.Parent = frame2
	imageButtonWithText.ScaleType = slice
	imageButtonWithText.SliceCenter = rect

	imageButtonWithText.MouseButton1Click:connect(function()
		OnPromptEnded(true)
	end)

	if data.CancelActive then
		local imageButtonWithText2 = createImageButtonWithText(
			"CancelButton",
			UDim2.new(0, 320, 0, 80),
			UDim2.new(0, xOffset + 340, 1, -125),
			"rbxasset://textures/ui/VR/button.png",
			"rbxasset://textures/ui/VR/buttonSelected.png",
			data.CancelText,
			Enum.Font.SourceSans
		)

		imageButtonWithText2.Parent = frame2
		imageButtonWithText2.ScaleType = slice
		imageButtonWithText2.SliceCenter = rect

		imageButtonWithText2.MouseButton1Click:connect(function()
			OnPromptEnded(false)
		end)
	end
end

function CreatePromptPCorTablet(data)
	local textLabel = createTextLabel(
		"WindowTitle",
		UDim2.new(1, 0, 0, yOffset),
		UDim2.new(0, 0, 0, 0),
		Enum.Font.SourceSansBold,
		24,
		data.WindowTitle
	)
	textLabel.Parent = frame2
	textLabel.ZIndex = 9

	local frame = createFrame("ColorStripe", UDim2.new(1, 0, 0, 2), nil, 0, data.StripeColor)
	frame.Position = UDim2.new(0, 0, 0, yOffset)
	frame.ZIndex = 9
	frame.Parent = frame2

	local scrollingTextLabel

	if data.Image then
		local imageLabel = createImageLabel( -- inferred equivalent call
			"Image",
			UDim2.new(0, 150, 0, 150),
			UDim2.new(0, 15, 0, yOffset + 17),
			data.Image,
			data.FetchImageFunction
		)
		imageLabel.ZIndex = 9
		imageLabel.Parent = frame2

		if v2 then
			scrollingTextLabel = createScrollingTextLabel(
				"MainText",
				UDim2.new(0, 195, 0, 150),
				UDim2.new(0, 185, 0, yOffset + 17),
				Enum.Font.SourceSansBold,
				22,
				data.MainText,
				8
			)
		else
			scrollingTextLabel = createScrollingTextLabel(
				"MainText",
				UDim2.new(0, 233, 0, 150),
				UDim2.new(0, 185, 0, yOffset + 17),
				Enum.Font.SourceSansBold,
				22,
				data.MainText,
				8
			)
		end
	elseif v2 then
		scrollingTextLabel = createScrollingTextLabel(
			"MainText",
			UDim2.new(0, 360, 0, 150),
			UDim2.new(0, 20, 0, yOffset + 17),
			Enum.Font.SourceSansBold,
			22,
			data.MainText,
			8
		)
	else
		scrollingTextLabel = createScrollingTextLabel(
			"MainText",
			UDim2.new(0, 398, 0, 150),
			UDim2.new(0, 20, 0, yOffset + 17),
			Enum.Font.SourceSansBold,
			22,
			data.MainText,
			8
		)
	end

	scrollingTextLabel.Parent = frame2

	local rect = Rect.new(8, 8, 56, 56)
	local slice = Enum.ScaleType.Slice

	local imageButtonWithText
	if v2 then
		imageButtonWithText = if data.CancelActive
			then createImageButtonWithText(
				"ConfirmButton",
				UDim2.new(0, 128, 0, 44),
				UDim2.new(0.5, -138, 1, -59),
				"rbxasset://textures/ui/VR/button.png",
				"rbxasset://textures/ui/VR/buttonSelected.png",
				data.ConfirmationText,
				Enum.Font.SourceSansBold
			)
			else createImageButtonWithText(
				"ConfirmButton",
				UDim2.new(0, 128, 0, 44),
				UDim2.new(0.5, -64, 1, -59),
				"rbxasset://textures/ui/VR/button.png",
				"rbxasset://textures/ui/VR/buttonSelected.png",
				data.ConfirmationText,
				Enum.Font.SourceSans
			)
	elseif data.CancelActive then
		imageButtonWithText = createImageButtonWithText(
			"ConfirmButton",
			UDim2.new(0, 128, 0, 38),
			UDim2.new(0.5, -138, 1, -53),
			"rbxasset://textures/ui/VR/button.png",
			"rbxasset://textures/ui/VR/buttonSelected.png",
			data.ConfirmationText,
			Enum.Font.SourceSansBold
		)
	else
		imageButtonWithText = createImageButtonWithText(
			"ConfirmButton",
			UDim2.new(0, 128, 0, 38),
			UDim2.new(0.5, -64, 1, -53),
			"rbxasset://textures/ui/VR/button.png",
			"rbxasset://textures/ui/VR/buttonSelected.png",
			data.ConfirmationText,
			Enum.Font.SourceSans
		)
	end

	imageButtonWithText.Parent = frame2
	imageButtonWithText.ScaleType = slice
	imageButtonWithText.SliceCenter = rect

	imageButtonWithText.MouseButton1Click:connect(function()
		OnPromptEnded(true)
	end)

	if data.CancelActive then
		local imageButtonWithText2
		if v2 then
			imageButtonWithText2 = createImageButtonWithText(
				"CancelButton",
				UDim2.new(0, 128, 0, 44),
				UDim2.new(0.5, 10, 1, -59),
				"rbxasset://textures/ui/VR/button.png",
				"rbxasset://textures/ui/VR/buttonSelected.png",
				data.CancelText,
				Enum.Font.SourceSans
			)
		else
			imageButtonWithText2 = createImageButtonWithText(
				"CancelButton",
				UDim2.new(0, 128, 0, 38),
				UDim2.new(0.5, 10, 1, -53),
				"rbxasset://textures/ui/VR/button.png",
				"rbxasset://textures/ui/VR/buttonSelected.png",
				data.CancelText,
				Enum.Font.SourceSans
			)
		end

		imageButtonWithText2.Parent = frame2
		imageButtonWithText2.ScaleType = slice
		imageButtonWithText2.SliceCenter = rect

		imageButtonWithText2.MouseButton1Click:connect(function()
			OnPromptEnded(false)
		end)

		imageButtonWithText2.NextSelectionLeft = imageButtonWithText
		imageButtonWithText.NextSelectionRight = imageButtonWithText2
	end
end

function CreatePromptPhone(data)
	local textLabel = createTextLabel(
		"WindowTitle",
		UDim2.new(1, 0, 0, yOffset),
		UDim2.new(0, 0, 0, 0),
		Enum.Font.SourceSansBold,
		24,
		data.WindowTitle
	)
	textLabel.Parent = frame2
	textLabel.ZIndex = 9

	local frame = createFrame("ColorStripe", UDim2.new(1, 0, 0, 2), nil, 0, data.StripeColor)
	frame.Position = UDim2.new(0, 0, 0, yOffset)
	frame.ZIndex = 9
	frame.Parent = frame2

	local scrollingTextLabel

	if data.Image then
		local imageLabel = createImageLabel( -- inferred equivalent call
			"Image",
			UDim2.new(0, 120, 0, 120),
			UDim2.new(0, 15, 0, yOffset + 17),
			data.Image,
			data.FetchImageFunction
		)
		imageLabel.ZIndex = 9
		imageLabel.Parent = frame2

		scrollingTextLabel = createScrollingTextLabel(
			"MainText",
			UDim2.new(0, frame2.AbsoluteSize.X - 175, 0, 120),
			UDim2.new(0, 155, 0, yOffset + 17),
			Enum.Font.SourceSansBold,
			20,
			data.MainText,
			8
		)
	else
		scrollingTextLabel = createScrollingTextLabel(
			"MainText",
			UDim2.new(1, frame2.AbsoluteSize.X - 40, 0, 120),
			UDim2.new(0, 20, 0, yOffset + 17),
			Enum.Font.SourceSansBold,
			20,
			data.MainText,
			8
		)
	end

	scrollingTextLabel.Parent = frame2

	local rect = Rect.new(8, 8, 56, 56)
	local slice = Enum.ScaleType.Slice

	local imageButtonWithText
	if data.CancelActive then
		imageButtonWithText = createImageButtonWithText(
			"ConfirmButton",
			UDim2.new(0, 128, 0, 44),
			UDim2.new(0.5, -138, 1, -59),
			"rbxasset://textures/ui/VR/button.png",
			"rbxasset://textures/ui/VR/buttonSelected.png",
			data.ConfirmationText,
			Enum.Font.SourceSansBold
		)
	else
		imageButtonWithText = createImageButtonWithText(
			"ConfirmButton",
			UDim2.new(0, 128, 0, 44),
			UDim2.new(0.5, -64, 1, -59),
			"rbxasset://textures/ui/VR/button.png",
			"rbxasset://textures/ui/VR/buttonSelected.png",
			data.ConfirmationText,
			Enum.Font.SourceSans
		)
	end

	imageButtonWithText.Parent = frame2
	imageButtonWithText.ScaleType = slice
	imageButtonWithText.SliceCenter = rect

	imageButtonWithText.MouseButton1Click:connect(function()
		OnPromptEnded(true)
	end)

	if data.CancelActive then
		local imageButtonWithText2 = createImageButtonWithText(
			"CancelButton",
			UDim2.new(0, 128, 0, 44),
			UDim2.new(0.5, 10, 1, -59),
			"rbxasset://textures/ui/VR/button.png",
			"rbxasset://textures/ui/VR/buttonSelected.png",
			data.CancelText,
			Enum.Font.SourceSans
		)
		imageButtonWithText2.Parent = frame2
		imageButtonWithText2.ScaleType = slice
		imageButtonWithText2.SliceCenter = rect

		imageButtonWithText2.MouseButton1Click:connect(function()
			OnPromptEnded(false)
		end)
	end
end

function CreatePromptFromOptions(data)
	frame2:ClearAllChildren()

	if flag or isEnabled then
		CreatePromptVRorConsole(data)
	elseif v then
		CreatePromptPhone(data)
	else
		CreatePromptPCorTablet(data)
	end
end

function SetSelectedObject()
	local cancelButton = frame2:FindFirstChild("CancelButton")
	if cancelButton then
		GuiService.SelectedCoreObject = cancelButton
	else
		local confirmButton = frame2:FindFirstChild("ConfirmButton")
		if confirmButton then
			GuiService.SelectedCoreObject = confirmButton
		end
	end
end

function OnTweenInFinished()
	if flag3 or isEnabled then
		SetSelectedObject()
	end
end

function ConnectActiveEvents()
	local function OnInputChanged(input)
		local userInputType = input.UserInputType
		local userInputType2 = Enum.UserInputType
		if not flag and valueInTable(userInputType, {
			userInputType2.Gamepad1,
			userInputType2.Gamepad2,
			userInputType2.Gamepad3,
			userInputType2.Gamepad4,
		}) then
			if input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2 then
				if
					math.abs(input.Position.X) > 0.1
					or math.abs(input.Position.Z) > 0.1
					or math.abs(input.Position.Y) > 0.1
				then
					flag3 = true
				end
			else
				flag3 = true
			end
		else
			flag3 = false
		end
	end

	table.insert(connections, UserInputService.InputChanged:connect(OnInputChanged))
	table.insert(connections, UserInputService.InputBegan:connect(OnInputChanged))

	table.insert(connections, GuiService.Changed:connect(function(kind)
		if isCurrentlyPrompting then
			if kind == "CoreGuiNavigationEnabled" then
				if GuiService.CoreGuiNavigationEnabled ~= true then
					coreGuiNavigationEnabled = GuiService.CoreGuiNavigationEnabled
					GuiService.CoreGuiNavigationEnabled = true
				end
			elseif kind == "GuiNavigationEnabled" then
				if GuiService.GuiNavigationEnabled ~= false then
					guiNavigationEnabled = GuiService.GuiNavigationEnabled
					GuiService.GuiNavigationEnabled = false
				end
			elseif kind == "AutoSelectGuiEnabled" and GuiService.AutoSelectGuiEnabled ~= false then
				autoSelectGuiEnabled = GuiService.AutoSelectGuiEnabled
				GuiService.AutoSelectGuiEnabled = false
			end
		end
	end))
end

function DisconnectActiveEvents()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	connections = {}
end

function ShowPrompt()
	frame.Visible = true
	if isEnabled then
		UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceHide
	end
	if flag then
		if not dialog then
			dialog = Dialog.new()
		end
		frame.Position = udim_3
		dialog:SetContent(frame)
		dialog:Show(true)
		DisableControllerMovement()
	else
		frame:TweenPositionInternal(
			udim_3, Enum.EasingDirection.InOut, Enum.EasingStyle.Quad, 0.3, true, OnTweenInFinished
		)
		DisableControllerMovement()
		EnableControllerInput()
	end
end

function HidePrompt()
	local function onClosed() -- 1 equivalent call inferred from this helper
		isCurrentlyPrompting = false
		GuiService.CoreGuiNavigationEnabled = coreGuiNavigationEnabled
		GuiService.GuiNavigationEnabled = guiNavigationEnabled
		GuiService.AutoSelectGuiEnabled = autoSelectGuiEnabled
		GuiService.SelectedCoreObject = nil
		if isEnabled then
			UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.None
		end
		if defineFastFlag then
			DisconnectActiveEvents()
			destroyPromptDialog() -- inferred equivalent call
		else
			frame.Visible = false
		end
	end
	if flag then
		frame.Position = udim_2
		if dialog then
			dialog:Close()
		end
		onClosed() -- inferred equivalent call
	else
		frame:TweenPositionInternal(udim_2, Enum.EasingDirection.InOut, Enum.EasingStyle.Quad, 0.3, true, onClosed)
	end
end

function DoCreatePrompt(data)
	promptCompletedCallback = data.PromptCompletedCallback
	AddDefaultsToPromptOptions(data, options)
	v3 = data
	CreatePromptFromOptions(data)
	ShowPrompt()
end

function OnPromptEnded(input)
	if promptCompletedCallback then
		if v3.CancelActive then
			spawn(function() promptCompletedCallback(input) end)
		else
			spawn(function() promptCompletedCallback(true) end)
		end
	end
	HidePrompt()
	EnableControllerMovement()
	DisableControllerInput()
end

function NoOpFunc() end

function EnableControllerMovement()
	ContextActionService:UnbindCoreAction("doNothingThumbstick2PromptCreator")
	ContextActionService:UnbindCoreAction("doNothingAButtonPromptCreator")
end

function DisableControllerMovement()
	ContextActionService:BindCoreAction("doNothingThumbstick2PromptCreator", NoOpFunc, false, Enum.KeyCode.Thumbstick2)
	ContextActionService:BindCoreAction("doNothingAButtonPromptCreator", NoOpFunc, false, Enum.KeyCode.ButtonA)
end

function EnableControllerInput()
	ContextActionService:BindCoreAction(
		"CoreScriptPromptCreatorCancel",
		function(_, userInputState, _)
			if userInputState ~= Enum.UserInputState.Begin then return end

			if v3.CancelActive then
				OnPromptEnded(false)
			end
		end,
		false,
		Enum.KeyCode.ButtonB
	)

	ContextActionService:BindCoreAction(
		"CoreScriptPromptCreatorSelect",
		function(_, userInputState, _)
			if userInputState ~= Enum.UserInputState.Begin then return end

			if GuiService.SelectedCoreObject == nil then
				SetSelectedObject()
			end
		end,
		false,
		Enum.KeyCode.ButtonSelect
	)
end

function DisableControllerInput()
	ContextActionService:UnbindCoreAction("CoreScriptPromptCreatorCancel")
	ContextActionService:UnbindCoreAction("CoreScriptPromptCreatorSelect")
end

function valueInTable(userInputType, items): boolean
	for _, item in pairs(items) do
		if item == userInputType then
			return true
		end
	end
	return false
end

function SetupGamepadSelection()
	coreGuiNavigationEnabled = GuiService.CoreGuiNavigationEnabled
	guiNavigationEnabled = GuiService.GuiNavigationEnabled
	autoSelectGuiEnabled = GuiService.AutoSelectGuiEnabled

	GuiService.SelectedCoreObject = nil
	GuiService.CoreGuiNavigationEnabled = true
	GuiService.GuiNavigationEnabled = false
	GuiService.AutoSelectGuiEnabled = false
end

if not defineFastFlag then
	createPromptDialog()

	local function OnInputChanged(input)
		local userInputType = input.UserInputType
		local userInputType2 = Enum.UserInputType
		if not flag and valueInTable(userInputType, {
			userInputType2.Gamepad1,
			userInputType2.Gamepad2,
			userInputType2.Gamepad3,
			userInputType2.Gamepad4,
		}) then
			if input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2 then
				if
					math.abs(input.Position.X) > 0.1
					or math.abs(input.Position.Z) > 0.1
					or math.abs(input.Position.Y) > 0.1
				then
					flag3 = true
				end
			else
				flag3 = true
			end
		else
			flag3 = false
		end
	end
	UserInputService.InputChanged:connect(OnInputChanged)
	UserInputService.InputBegan:connect(OnInputChanged)

	local function OnVREnabled(vrEnabled) -- 4 equivalent calls inferred from this helper
		if vrEnabled then
			if not dialog then
				dialog = Dialog.new()
			end
			dialog:SetContent(frame)
			flag = true
		else
			flag = false
			if dialog then
				dialog:SetContent(nil)
				if FFlagVRFlatPresentationCoreScripts then
					dialog:Close()
				end
			end
			frame.Parent = RobloxGui
		end
	end

	if VRService then
		spawn(function()
			OnVREnabled(VRService.VREnabled) -- inferred equivalent call
		end)
		VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
			OnVREnabled(VRService.VREnabled) -- inferred equivalent call
		end)
	else
		spawn(function()
			OnVREnabled(UserInputService.VREnabled) -- inferred equivalent call
		end)
		UserInputService.Changed:connect(function(kind)
			if kind == "VREnabled" then
				OnVREnabled(UserInputService.VREnabled) -- inferred equivalent call
			end
		end)
	end

	GuiService.Changed:connect(function(kind)
		if isCurrentlyPrompting then
			if kind == "CoreGuiNavigationEnabled" then
				if GuiService.CoreGuiNavigationEnabled ~= true then
					coreGuiNavigationEnabled = GuiService.CoreGuiNavigationEnabled
					GuiService.CoreGuiNavigationEnabled = true
				end
			elseif kind == "GuiNavigationEnabled" then
				if GuiService.GuiNavigationEnabled ~= false then
					guiNavigationEnabled = GuiService.GuiNavigationEnabled
					GuiService.GuiNavigationEnabled = false
				end
			elseif kind == "AutoSelectGuiEnabled" and GuiService.AutoSelectGuiEnabled ~= false then
				autoSelectGuiEnabled = GuiService.AutoSelectGuiEnabled
				GuiService.AutoSelectGuiEnabled = false
			end
		end
	end)
end

function PromptCreator:CreatePrompt(player): boolean
	if isCurrentlyPrompting then
		return false
	end
	isCurrentlyPrompting = true

	if defineFastFlag then
		createPromptDialog()
		ConnectActiveEvents()
	end

	SetupGamepadSelection()
	DoCreatePrompt(player)
	return true
end

function PromptCreator:IsCurrentlyPrompting()
	return isCurrentlyPrompting
end

return PromptCreator