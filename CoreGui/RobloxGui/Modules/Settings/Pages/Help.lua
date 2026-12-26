local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local CorePackages = game:GetService("CorePackages")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings

local Utility = require(RobloxGui.Modules.Settings.Utility)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)
local Theme = require(RobloxGui.Modules.Settings.Theme)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local FFlagResponsiveUnitsDeprecateTenFoot = require(CorePackages.Workspace.Packages.SharedFlags).FFlagResponsiveUnitsDeprecateTenFoot

RobloxGui:WaitForChild("Modules"):WaitForChild("TenFootInterface")
local v = require(RobloxGui.Modules.TenFootInterface):IsEnabled() and not FFlagResponsiveUnitsDeprecateTenFoot
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local object
if isInExperienceUIVREnabled then
	local LocalizationService = game:GetService("LocalizationService")
	local localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
	object = localization.new(LocalizationService.RobloxLocaleId)
end

local HelpConstants =
	if isInExperienceUIVREnabled then require(RobloxGui.Modules.Settings.Resources.HelpConstants) else nil

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()
	newPage.HelpPages = {}
	newPage.HelpPageContents = {}
	newPage.ActiveHelpScheme = nil

	local lastInputType

	function newPage:GetCurrentInputType(): string
		if isInExperienceUIVREnabled and isSpatial() then
			return "SpatialGamepad"
		end

		if lastInputType == nil then
			local platform = UserInputService:GetPlatform()
			if platform == Enum.Platform.XBoxOne or platform == Enum.Platform.WiiU then
				return "Gamepad"
			elseif platform == Enum.Platform.Windows or platform == Enum.Platform.OSX then
				return "KeyboardMouse"
			end
			return "Touch"
		end

		if
			lastInputType == Enum.UserInputType.Keyboard
			or lastInputType == Enum.UserInputType.MouseMovement
			or lastInputType == Enum.UserInputType.MouseButton1
			or lastInputType == Enum.UserInputType.MouseButton2
			or lastInputType == Enum.UserInputType.MouseButton3
			or lastInputType == Enum.UserInputType.MouseWheel
		then
			return "KeyboardMouse"
		elseif lastInputType == Enum.UserInputType.Touch then
			return "Touch"
		elseif
			lastInputType == Enum.UserInputType.Gamepad1
			or lastInputType == Enum.UserInputType.Gamepad2
			or lastInputType == Enum.UserInputType.Gamepad3
			or lastInputType == Enum.UserInputType.Gamepad4
		then
			return "Gamepad"
		end

		return "KeyboardMouse"
	end

	local function createPCHelp(parent)
		local function createPCGroup(text, list)
			local frame = Create("Frame")(
				{
					Size = UDim2.new(1 / 3, -4, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Name = "PCGroupFrame" .. tostring(text),
				}
			)
			Create("UIListLayout")(
				{
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 2),
					Parent = frame,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}
			)
			local textLabel = Create("TextLabel")(
				{
					Position = UDim2.new(0, 9, 0, 0),
					Size = UDim2.new(1, -9, 0, 30),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = text,
					Font = Theme.font(Enum.Font.SourceSansBold, "HelpTitle"),
					FontSize = Theme.fontSize(Enum.FontSize.Size18, "HelpTitle"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					Name = "PCGroupTitle" .. tostring(text),
					ZIndex = 2,
					LayoutOrder = 1,
					Parent = frame,
				}
			)
			Create("UIPadding")(
				{
					PaddingLeft = UDim.new(0, 9),
					Parent = textLabel,
				}
			)
			local count = 0

			local offset = textLabel.Size.Y.Offset
			for i = 1, #list do
				for text2, text3 in pairs(list[i]) do
					local frame2 = Create("Frame")(
						{
							Size = UDim2.new(1, 0, 0, 42),
							Position = UDim2.new(0, 0, 0, offset + count * 44),
							BackgroundTransparency = Theme.transparency("InputActionBackground", 0.65),
							AutomaticSize = Enum.AutomaticSize.Y,
							LayoutOrder = i + 1,
							BorderSizePixel = 0,
							ZIndex = 2,
							Name = "ActionInputBinding" .. tostring(text2),
							Parent = frame,
						}
					)
					frame2.BackgroundColor3 = Theme.color("InputActionBackground")
					Create("UICorner")(
						{
							CornerRadius = UDim.new(0, 3),
							Parent = frame2,
						}
					)
					local textLabel2 = Create("TextLabel")(
						{
							Size = UDim2.new(0.4, -9, 0, 42),
							AutomaticSize = Enum.AutomaticSize.Y,
							Position = UDim2.new(0, 9, 0, 0),
							BackgroundTransparency = 1,
							Text = text2,
							Font = Theme.font(Enum.Font.SourceSansBold, "HelpTitle"),
							FontSize = Theme.fontSize(Enum.FontSize.Size18, "HelpTitle"),
							TextColor3 = Color3.new(1, 1, 1),
							TextXAlignment = Enum.TextXAlignment.Left,
							Name = text2 .. "Label",
							ZIndex = 2,
							Parent = frame2,
							TextWrapped = true,
						}
					)
					local uiTextSizeConstraint = Instance.new("UITextSizeConstraint", textLabel2)
					uiTextSizeConstraint.MaxTextSize = Theme.textSize(28)

					Create("TextLabel")(
						{
							Size = UDim2.new(0.5, 0, 0, 42),
							Position = UDim2.new(0.5, -4, 0, 0),
							BackgroundTransparency = 1,
							Text = text3,
							Font = Theme.font(Enum.Font.SourceSans, "HelpText"),
							FontSize = Theme.fontSize(Enum.FontSize.Size18, "HelpText"),
							TextColor3 = Color3.new(1, 1, 1),
							TextXAlignment = Enum.TextXAlignment.Left,
							Name = text3 .. "Label",
							ZIndex = 2,
							Parent = frame2,
							TextWrapped = true,
							TextScaled = false,
							AutomaticSize = Enum.AutomaticSize.Y,
						}
					)
					count += 1
				end
			end

			frame.Size = UDim2.new(
				frame.Size.X.Scale,
				frame.Size.X.Offset,
				0,
				offset + count * 44
			)

			return frame
		end

		local isOSX = UserInputService:GetPlatform() == Enum.Platform.OSX

		local pcGroup = createPCGroup("Character Movement", {
			[1] = {
				["Move Forward"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.W) .. "/"
					.. RobloxTranslator:FormatByKey("InGame.HelpMenu.UpArrow"),
			},
			[2] = {
				["Move Backward"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.S) .. "/"
					.. RobloxTranslator:FormatByKey("InGame.HelpMenu.DownArrow"),
			},
			[3] = {
				["Move Left"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.A) .. "/"
					.. RobloxTranslator:FormatByKey("InGame.HelpMenu.LeftArrow"),
			},
			[4] = {
				["Move Right"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.D) .. "/"
					.. RobloxTranslator:FormatByKey("InGame.HelpMenu.RightArrow"),
			},
			[5] = { Jump = "Space" },
		})
		pcGroup.Parent = parent
		pcGroup.LayoutOrder = 1

		local str = UserInputService:GetStringForKeyCode(Enum.KeyCode.One)
		local userInputServiceStr = UserInputService:GetStringForKeyCode(Enum.KeyCode.Two)
		local str2 = UserInputService:GetStringForKeyCode(Enum.KeyCode.Three)
		local text = str .. "," .. userInputServiceStr .. "," .. str2 .. "..."
		local pcGroup2 = createPCGroup("Accessories", {
			[1] = { ["Equip Tools"] = text },
			[2] = { ["Unequip Tools"] = text },
			[3] = { ["Drop Tool"] = "Backspace" },
			[4] = { ["Use Tool"] = "Left Mouse Button" },
		})
		pcGroup2.Position = UDim2.new(1 / 3, 4, 0, 0)
		pcGroup2.Parent = parent
		pcGroup2.LayoutOrder = 2

		local list = {}

		table.insert(list, { ["UI Selection Toggle"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.BackSlash) })

		local flag = not CachedPolicyService:IsSubjectToChinaPolicies()

		if flag then
			table.insert(list, { Screenshot = isOSX and "Opt + 1" or "Alt + 1" })

			if not isOSX then
				table.insert(list, { ["Record Video"] = "F12" })
			end
		end

		if flag then
			table.insert(list, { ["Dev Console"] = isOSX and "F9/fn + F9" or "F9" })
		end
		table.insert(list, { Mouselock = "Shift" })
		if flag then
			table.insert(list, { ["Graphics Level"] = isOSX and "F10/fn + F10" or "F10" })
			table.insert(list, { Fullscreen = isOSX and "Ctrl + Cmd + F" or "F11" })
		end

		if flag then
			table.insert(list, { ["Perf. Stats"] = isOSX and "Fn+Opt+Cmd+F7" or "Ctrl + Shift + F7" })
		end
		local pcGroup3 = createPCGroup("Misc", list)

		pcGroup3.Position = UDim2.new(2 / 3, 8, 0, 0)
		pcGroup3.Parent = parent
		pcGroup3.LayoutOrder = 3

		local pcGroup4 = createPCGroup("Camera Movement", {
			[1] = { Rotate = "Right Mouse Button" },
			[2] = { ["Zoom In/Out"] = "Mouse Wheel" },
			[3] = { ["Zoom In"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.I) },
			[4] = { ["Zoom Out"] = UserInputService:GetStringForKeyCode(Enum.KeyCode.O) },
		})
		pcGroup4.Position = UDim2.new(0, 0, pcGroup.Size.Y.Scale, pcGroup.Size.Y.Offset + 50)
		pcGroup4.Parent = parent
		pcGroup4.LayoutOrder = 4

		local pcGroup5 = createPCGroup("Menu Items", {
			[1] = { ["Roblox Menu"] = "Esc" },
			[2] = { Backpack = UserInputService:GetStringForKeyCode(Enum.KeyCode.Backquote) },
			[3] = { Playerlist = "Tab" },
			[4] = { Chat = UserInputService:GetStringForKeyCode(Enum.KeyCode.Slash) },
		})
		pcGroup5.Position = UDim2.new(1 / 3, 4, pcGroup.Size.Y.Scale, pcGroup.Size.Y.Offset + 50)
		pcGroup5.Parent = parent
		pcGroup5.LayoutOrder = 5

		parent.Size = UDim2.new(
			parent.Size.X.Scale,
			parent.Size.X.Offset,
			0,
			pcGroup5.Size.Y.Offset + pcGroup5.Position.Y.Offset
		)
	end

	local function createGamepadHelp(parent)
		local xOffset = math.max(newPage.Page.AbsoluteSize.X * 0.58, 270)
		local udim = UDim2.new(0, xOffset, 0, xOffset * 0.64)
		local udim_2 = UDim2.new(0.5, -udim.X.Offset / 2 + 30, 0.5, -udim.Y.Offset / 2 + 7)

		local imageLabel = Create("ImageLabel")(
			{
				Name = "GamepadImage",
				Size = udim,
				Position = udim_2,
				Image = "rbxasset://textures/ui/Settings/Help/PlatformController.png",
				BackgroundTransparency = 1,
				ZIndex = 2,
				Parent = parent,
			}
		)
		parent.Size = UDim2.new(parent.Size.X.Scale, parent.Size.X.Offset, 0, imageLabel.Size.Y.Offset + 100)

		local fontSize = v and Theme.fontSize(Enum.FontSize.Size36) or Theme.fontSize(Enum.FontSize.Size24)
		local textSize = fontSize == Theme.fontSize(Enum.FontSize.Size36) and Theme.textSize(36) or Theme.textSize(24)
		local function createGamepadLabel(text, position, size, flag)
			local textLabel = Create("TextLabel")({
				Position = position,
				Size = size,
				BackgroundTransparency = 1,
				Text = text,
				TextXAlignment = flag and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
				AnchorPoint = flag and Vector2.new(1, 0.5) or Vector2.new(0, 0.5),
				Font = Theme.font(Enum.Font.SourceSansBold, "HelpGamepad"),
				FontSize = fontSize,
				TextColor3 = Color3.new(1, 1, 1),
				Name = text .. "Label",
				ZIndex = 2,
				Parent = imageLabel,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})

			textLabel.TextWrapped = true

			local textServiceTextSize = TextService:GetTextSize(
				text,
				textSize,
				Theme.font(Enum.Font.SourceSansBold, "Bold"),
				Vector2.new(0, 0)
			)
			local x = textServiceTextSize.X
			local offset = math.abs(position.X.Offset)
			local parent2 = parent

			local function updateNameLabelSize()
				local xOffset = flag and parent2.AbsoluteSize.X / 2 + 30 - offset
					or parent2.AbsoluteSize.X / 2 - 30 - offset

				textLabel.Size = UDim2.new(textLabel.Size.X.Scale, xOffset, textLabel.Size.Y.Scale, textSize * 2)
				textLabel.TextScaled = false

				if not (xOffset < x) then
					textLabel.FontSize = fontSize
				end
			end

			local _absoluteSizeChangedConnection = parent2:GetPropertyChangedSignal("AbsoluteSize"):connect(function()
				updateNameLabelSize()
			end)

			updateNameLabelSize()
		end

		local xOffset2 = -imageLabel.Size.X.Offset / 2 - 20
		local xOffset3 = imageLabel.Size.X.Offset / 2 - 20
		local xOffset4 = xOffset3 + 40

		createGamepadLabel("Switch Tool", UDim2.new(0.5, xOffset2, 0, 15), UDim2.new(0, 100, 0, textSize), true)
		createGamepadLabel(
			RobloxTranslator:FormatByKey("InGame.HelpMenu.Controls.ToggleGameMenu"),
			UDim2.new(0.5, xOffset2, 0.15, 10),
			UDim2.new(0, 164, 0, textSize),
			true
		)
		createGamepadLabel("Move", UDim2.new(0.5, xOffset2, 0.31, 5), UDim2.new(0, 46, 0, textSize), true)
		createGamepadLabel("Menu Navigation", UDim2.new(0.5, xOffset2, 0.46, 0), UDim2.new(0, 164, 0, textSize), true)

		createGamepadLabel("Use Tool", UDim2.new(0.5, xOffset3, 0, 15), UDim2.new(0, 73, 0, textSize))
		createGamepadLabel("Roblox Menu", UDim2.new(0.5, xOffset3, 0.15, 10), UDim2.new(0, 122, 0, textSize))
		createGamepadLabel("Back", UDim2.new(0.5, xOffset3, 0.31, 5), UDim2.new(0, 43, 0, textSize))
		createGamepadLabel("Jump", UDim2.new(0.5, xOffset3, 0.46, 0), UDim2.new(0, 49, 0, textSize))
		createGamepadLabel("Rotate Camera", UDim2.new(0.5, xOffset4, 0.62, -10), UDim2.new(0, 132, 0, textSize))
		createGamepadLabel("Camera Zoom", UDim2.new(0.5, xOffset4, 0.77, -10), UDim2.new(0, 122, 0, textSize))
	end

	local function updateTouchLayout(activeHelpScheme)
		newPage.ActiveHelpScheme = activeHelpScheme
		local isPortrait = Utility:IsPortrait()
		local touch = newPage.HelpPages.Touch

		if touch then
			local helpPageContentsTouch = newPage.HelpPageContents.Touch

			local function hideUneeded(dict) -- 1 equivalent call inferred from this helper
				if dict then
					for k, guiObject in pairs(helpPageContentsTouch) do
						guiObject.Visible = not dict[k]
					end
				end
			end

			local v

			if
				activeHelpScheme == Enum.TouchMovementMode.DynamicThumbstick
				or activeHelpScheme == Enum.TouchMovementMode.Default
			then
				v = { MoveImageCTM = true }
				helpPageContentsTouch.MoveLabel.Position = isPortrait
					and UDim2.new(0.25, -helpPageContentsTouch.MoveLabel.AbsoluteSize.x / 2, 0.75, -50)
					or UDim2.new(
						0.15,
						-helpPageContentsTouch.MoveLabel.AbsoluteSize.x / 2,
						0.85,
						-helpPageContentsTouch.MoveLabel.AbsoluteSize.y
					)
				helpPageContentsTouch.JumpLabel.Position = isPortrait
					and UDim2.new(0.75, -helpPageContentsTouch.JumpLabel.AbsoluteSize.x / 2, 0.75, -50)
					or UDim2.new(0.85, -60, 0.85, -helpPageContentsTouch.JumpLabel.AbsoluteSize.y)
				helpPageContentsTouch.RotateLabel.Position = isPortrait
					and UDim2.new(1, -helpPageContentsTouch.RotateLabel.AbsoluteSize.x - 20, 0.02, 0)
					or UDim2.new(0.85, -helpPageContentsTouch.RotateLabel.AbsoluteSize.x / 2, 0.02, 0)
				helpPageContentsTouch.UseToolLabel.Position = isPortrait
					and UDim2.new(0.5, -helpPageContentsTouch.UseToolLabel.AbsoluteSize.x / 2, 0.5, -100)
					or UDim2.new(0.5, -helpPageContentsTouch.UseToolLabel.AbsoluteSize.x / 2, 0.5, -60)
			elseif activeHelpScheme == Enum.TouchMovementMode.ClickToMove then
				v = { MoveImageDTS = true, JumpLabel = true }
				helpPageContentsTouch.MoveLabel.Position = isPortrait
					and UDim2.new(0.25, -helpPageContentsTouch.MoveLabel.AbsoluteSize.x / 2, 0.5, 0)
					or UDim2.new(0.25, -helpPageContentsTouch.MoveLabel.AbsoluteSize.x / 2, 0.5, 40)
				helpPageContentsTouch.RotateLabel.Position = isPortrait
					and UDim2.new(1, -helpPageContentsTouch.RotateLabel.AbsoluteSize.x - 20, 0.02, 0)
					or UDim2.new(0.5, -60, 0.02, 0)
				helpPageContentsTouch.UseToolLabel.Position = isPortrait
					and UDim2.new(0.75, -helpPageContentsTouch.UseToolLabel.AbsoluteSize.x / 2, 0.5, 0)
					or UDim2.new(0.85, -60, 0.02, 0)
			else
				v = { MoveImageDTS = true, MoveImageCTM = true, JumpImage = true }
				helpPageContentsTouch.MoveLabel.Position = isPortrait and UDim2.new(0.06, 0, 1, -120)
					or UDim2.new(0.06, 0, 0.58, 0)
				helpPageContentsTouch.JumpLabel.Position = isPortrait
					and UDim2.new(0.94, -helpPageContentsTouch.JumpLabel.AbsoluteSize.x, 1, -120)
					or UDim2.new(0.8, 0, 0.58, 0)
				helpPageContentsTouch.RotateLabel.Position = isPortrait
					and UDim2.new(1, -helpPageContentsTouch.RotateLabel.AbsoluteSize.x - 20, 0.02, 0)
					or UDim2.new(0.5, -60, 0.02, 0)
				helpPageContentsTouch.UseToolLabel.Position = isPortrait
					and UDim2.new(0.5, -helpPageContentsTouch.UseToolLabel.AbsoluteSize.x / 2, 0.25, 50)
					or UDim2.new(0.85, -60, 0.02, 0)
			end
			helpPageContentsTouch.EquipLabel.Position = isPortrait and UDim2.new(0.5, -60, 0.75, 50)
				or UDim2.new(0.5, -60, 0.64, 0)
			helpPageContentsTouch.ZoomLabel.Position = isPortrait and UDim2.new(0, 20, 0.02, 0)
				or UDim2.new(0.15, -60, 0.02, 0)

			hideUneeded(v) -- inferred equivalent call
		end
	end

	local function createTouchHelp(frame)
		local touchHelp = ({})
		local isSmallTouchScreen = Utility:IsSmallTouchScreen()
		local yOffset = GuiService:GetScreenResolution().y - 350
		if isSmallTouchScreen then
			yOffset = GuiService:GetScreenResolution().y - 100
		end
		frame.Size = UDim2.new(1, 0, 0, yOffset)

		local function createTouchLabel(text, position, size, parent)
			local textLabel = Create("TextLabel")(
				{
					Position = position,
					Size = size,
					BackgroundTransparency = 1,
					Name = text .. "Frame",
					Parent = parent,
				}
			)
			local textLabel2 = Create("TextLabel")(
				{
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = text,
					Font = Theme.font(Enum.Font.SourceSansBold, "HelpTouch"),
					FontSize = Theme.fontSize(Enum.FontSize.Size14, "HelpTouch"),
					TextColor3 = Color3.new(1, 1, 1),
					Name = text .. "Label",
					ZIndex = 3,
					Parent = textLabel,
					TextScaled = true,
					TextWrapped = true,
				}
			)
			if not isSmallTouchScreen then
				textLabel2.FontSize = Theme.fontSize(Enum.FontSize.Size18, "HelpTitle")
				textLabel2.Size = UDim2.new(
					textLabel2.Size.X.Scale,
					textLabel2.Size.X.Offset,
					textLabel2.Size.Y.Scale,
					textLabel2.Size.Y.Offset + 4
				)
			end

			Create("ImageLabel")(
				{
					Name = text .. "BackgroundImage",
					Size = UDim2.new(1.25, 0, 1.25, 0),
					Position = UDim2.new(-0.125, 0, -0.065, 0),
					BackgroundTransparency = 1,
					Image = "rbxasset://textures/ui/Settings/Radial/RadialLabel.png",
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(12, 2, 65, 21),
					ZIndex = 2,
					Parent = textLabel,
				}
			)
			local uiTextSizeConstraint = Instance.new("UITextSizeConstraint", textLabel2)
			uiTextSizeConstraint.MaxTextSize = Theme.textSize(18, "HelpText")

			return textLabel
		end

		local function createTouchGestureImage(name, image, position, size, parent) -- 6 equivalent calls inferred from this helper
			local imageLabel = Create("ImageLabel")(
				{
					Name = name,
					Size = size,
					Position = position,
					BackgroundTransparency = 1,
					Image = image,
					ZIndex = 2,
					Parent = parent,
				}
			)
			return imageLabel
		end

		local v = 30

		if isSmallTouchScreen then v = 0 end

		touchHelp.MoveLabel = createTouchLabel("Move", UDim2.new(0.06, 0, 0.58, 0), UDim2.new(0, v + 77, 0, 25), frame)
		touchHelp.MoveImageDTS = createTouchGestureImage( -- inferred equivalent call
			"MoveImageDTS",
			"rbxasset://textures/ui/Settings/Help/RotateCameraGesture.png",
			UDim2.new(0.5, -32, 1, 3),
			UDim2.new(0, 65, 0, 48),
			touchHelp.MoveLabel
		)
		touchHelp.MoveImageCTM = createTouchGestureImage( -- inferred equivalent call
			"MoveImageCTM",
			"rbxasset://textures/ui/Settings/Help/UseToolGesture.png",
			UDim2.new(0.5, -19, 1, 3),
			UDim2.new(0, 38, 0, 52),
			touchHelp.MoveLabel
		)

		touchHelp.JumpLabel = createTouchLabel("Jump", UDim2.new(0.8, 0, 0.58, 0), UDim2.new(0, v + 77, 0, 25), frame)
		touchHelp.JumpImage = createTouchGestureImage( -- inferred equivalent call
			"JumpImage",
			"rbxasset://textures/ui/Settings/Help/UseToolGesture.png",
			UDim2.new(0.5, -19, 1, 3),
			UDim2.new(0, 38, 0, 52),
			touchHelp.JumpLabel
		)

		touchHelp.EquipLabel = createTouchLabel(
			"Equip/Unequip Tools",
			UDim2.new(0.5, -60, 0.64, 0),
			UDim2.new(0, v + 120, 0, 25),
			frame
		)

		touchHelp.ZoomLabel = createTouchLabel(
			"Zoom In/Out",
			UDim2.new(0.15, -60, 0.02, 0),
			UDim2.new(0, 120, 0, 25),
			frame
		)
		touchHelp.ZoomImage = createTouchGestureImage( -- inferred equivalent call
			"ZoomImage",
			"rbxasset://textures/ui/Settings/Help/ZoomGesture.png",
			UDim2.new(0.5, -26, 1, 3),
			UDim2.new(0, 53, 0, 59),
			touchHelp.ZoomLabel
		)
		touchHelp.RotateLabel = createTouchLabel(
			"Rotate Camera",
			UDim2.new(0.5, -60, 0.02, 0),
			UDim2.new(0, 120, 0, 25),
			frame
		)
		touchHelp.RotateImage = createTouchGestureImage( -- inferred equivalent call
			"RotateImage",
			"rbxasset://textures/ui/Settings/Help/RotateCameraGesture.png",
			UDim2.new(0.5, -32, 1, 3),
			UDim2.new(0, 65, 0, 48),
			touchHelp.RotateLabel
		)
		touchHelp.UseToolLabel = createTouchLabel(
			"Use Tool",
			UDim2.new(0.85, -60, 0.02, 0),
			UDim2.new(0, 120, 0, 25),
			frame
		)
		touchHelp.ToolImage = createTouchGestureImage( -- inferred equivalent call
			"ToolImage",
			"rbxasset://textures/ui/Settings/Help/UseToolGesture.png",
			UDim2.new(0.5, -19, 1, 3),
			UDim2.new(0, 38, 0, 52),
			touchHelp.UseToolLabel
		)

		return touchHelp
	end

	local function createSpatialGamepadHelp(parent)
		local gamepadQuest = HelpConstants.Images.GamepadQuest
		local questGamepadLabels = HelpConstants.Labels.QuestGamepadLabels

		local image = gamepadQuest.Image
		local heightRatio = gamepadQuest.HeightRatio
		local localizationKeyPrefix = questGamepadLabels.LocalizationKeyPrefix
		local labelRelativeTextHeight = questGamepadLabels.LabelRelativeTextHeight
		local labelsInfo = questGamepadLabels.LabelsInfo

		local imageLabel = Create("ImageLabel")({
			Name = "SpatialGamepadImage",
			Size = UDim2.new(1, 0, heightRatio, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			Image = image,
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = parent,
		})

		local uiPadding = newPage.Page:FindFirstChildOfClass("UIPadding")
		local v = if uiPadding then uiPadding.PaddingLeft.Offset + uiPadding.PaddingRight.Offset else 0
		parent.Size = UDim2.new(
			parent.Size.X.Scale,
			parent.Size.X.Offset,
			0,
			(newPage.Page.AbsoluteSize.X - v) * heightRatio
		)

		for _, v2 in labelsInfo do
			local text = localizationKeyPrefix .. v2.labelKey
			local text2 = object:Format(text)

			Create("TextLabel")({
				Name = v2.labelKey,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(v2.xPosition, v2.yPosition),
				Size = UDim2.fromScale(v2.width, labelRelativeTextHeight),
				Text = text2,
				TextXAlignment = v2.xAlignment or Enum.TextXAlignment.Right,
				Font = Theme.font(nil, "HelpGamepad"),
				TextColor3 = Theme.color("TextEmphasis"),
				TextTransparency = Theme.transparency("TextEmphasis"),
				ZIndex = 2,
				TextScaled = true,
				Parent = imageLabel,
			})
		end
	end

	local function createHelpDisplay(currentInputType)
		local touchHelp
		local frame = Create("Frame")(
			{
				Size = UDim2.new(1, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Name = "HelpFrame" .. tostring(currentInputType),
			}
		)
		if currentInputType == "KeyboardMouse" then
			Create("UIListLayout")(
				{
					FillDirection = Enum.FillDirection.Horizontal,
					Wraps = true,
					Parent = frame,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4),
				}
			)
		end

		if currentInputType == "KeyboardMouse" then
			createPCHelp(frame)
		elseif currentInputType == "Gamepad" then
			createGamepadHelp(frame)
		elseif currentInputType == "Touch" then
			touchHelp = createTouchHelp(frame)
		elseif isInExperienceUIVREnabled and currentInputType == "SpatialGamepad" then
			createSpatialGamepadHelp(frame)
		end

		return frame, touchHelp
	end

	local function displayHelp(helpPage)
		for _, helpPage2 in pairs(newPage.HelpPages) do
			if helpPage2 == helpPage then
				helpPage2.Parent = newPage.Page
				newPage.Page.Size = helpPage2.Size
				if v then
					newPage.Page.Size = UDim2.new(
						helpPage2.Size.X.Scale,
						helpPage2.Size.X.Offset,
						helpPage2.Size.Y.Scale,
						0
					)
				end
			else
				helpPage2.Parent = nil
			end
		end
		if UserInputService:GetPlatform() == Enum.Platform.XBoxOne then
			newPage.HubRef.PageViewClipper.ClipsDescendants = false
			newPage.HubRef.PageView.ClipsDescendants = false
		end
	end

	local function switchToHelp(currentInputType)
		local helpPage = newPage.HelpPages[currentInputType]
		if helpPage then
			displayHelp(helpPage)
			if currentInputType == "Touch" then
				local touchMovementMode = gameSettings.TouchMovementMode
				if newPage.ActiveHelpScheme ~= touchMovementMode then
					updateTouchLayout(touchMovementMode)
				end
			end
		else
			newPage.HelpPages[currentInputType], newPage.HelpPageContents[currentInputType] = createHelpDisplay(currentInputType)
			switchToHelp(currentInputType)
		end
	end

	local function showTypeOfHelp() -- 2 equivalent calls inferred from this helper
		switchToHelp(newPage:GetCurrentInputType())
	end

	function newPage:PageDisplayed()
		if not newPage.LastInputTypeChangedConnection then
			newPage.LastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType2)
				if lastInputType2 ~= Enum.UserInputType.Focus and lastInputType2 ~= Enum.UserInputType.None then
					lastInputType = lastInputType2
					showTypeOfHelp() -- inferred equivalent call
				end
			end)
		end
		lastInputType = UserInputService:GetLastInputType()
		showTypeOfHelp() -- inferred equivalent call
	end

	function newPage:PageHidden()
		if newPage.LastInputTypeChangedConnection then
			newPage.LastInputTypeChangedConnection:Disconnect()
			newPage.LastInputTypeChangedConnection = nil
		end
	end

	local function adjustForScreenLayout(p)
		if newPage:GetCurrentInputType() == "Touch" then
			local touchMovementMode = gameSettings.TouchMovementMode
			local isSmallTouchScreen = Utility:IsSmallTouchScreen()
			local v = p or GuiService:GetScreenResolution()
			local yOffset = v.y - 350
			if isSmallTouchScreen then
				yOffset = v.y - 120
			end
			newPage.HelpPages.Touch.Size = UDim2.new(1, 0, 0, yOffset)
			updateTouchLayout(touchMovementMode)
		end
	end

	newPage.TabHeader.Name = "HelpTab"
	local iconsmenuhelp = uiblox["icons/menu/help"]
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[iconsmenuhelp.variant]
	newPage.TabHeader.TabLabel.Icon.Text = iconsmenuhelp.name
	newPage.TabHeader.TabLabel.Title.Text = "Help"

	newPage.Page.Name = "Help"

	Utility:OnResized(newPage, function(p, _)
		if newPage.HelpPages.Touch then
			adjustForScreenLayout(p)
		end
	end)

	return newPage
end

local newPage = Initialize()

newPage.Displayed.Event:connect(function()
	newPage:PageDisplayed()
	if newPage.HubRef.VersionContainer then
		newPage.HubRef.VersionContainer.Visible = true
	end
end)

newPage.Hidden.Event:connect(function()
	newPage:PageHidden()
	newPage.HubRef.PageViewClipper.ClipsDescendants = true
	newPage.HubRef.PageView.ClipsDescendants = true

	newPage.HubRef:ShowShield()
	if newPage.HubRef.VersionContainer then
		newPage.HubRef.VersionContainer.Visible = false
	end
end)

return newPage