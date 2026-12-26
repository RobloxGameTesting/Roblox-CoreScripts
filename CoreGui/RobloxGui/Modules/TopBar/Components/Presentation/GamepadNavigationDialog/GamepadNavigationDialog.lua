local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local LocalizationService = game:GetService("LocalizationService")
local ContextActionService = game:GetService("ContextActionService")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useDesignTokens = require(CorePackages.Workspace.Packages.Style).useDesignTokens
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local TopBar = script:FindFirstAncestor("TopBar")
local default = require(TopBar.Analytics).default

local MenuNavigationPromptTokenMapper = require(TopBar.TokenMappers.MenuNavigationPromptTokenMapper)

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local buttonLabelTexts = {
	ButtonSelect = "CoreScripts.InGameMenu.Label.ViewButton",
	ButtonTouchpad = "CoreScripts.InGameMenu.Label.TouchpadButton",
	ButtonShare = "CoreScripts.InGameMenu.Label.ShareButton",
}

local function HeaderArea()
	local designTokens = useDesignTokens()
	local menuNavigationPrompt = designTokens.LuaApps.MenuNavigationPrompt
	local typography = menuNavigationPrompt.Typography
	local color = menuNavigationPrompt.Color
	local space = menuNavigationPrompt.Space

	local localization = useLocalization({ HeaderText = "CoreScripts.InGameMenu.EducationalPopup.UINavigation.Title" })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		LayoutOrder = 0,
		BackgroundTransparency = 1,
	}, {
		Header = React.createElement("TextLabel", {
			Text = localization.HeaderText,
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(typography.header.Font),
			TextSize = typography.header.FontSize,
			TextColor3 = color.textColor.Color3,
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, space.titlePadding),
			PaddingBottom = UDim.new(0, space.titlePadding),
			PaddingLeft = UDim.new(0, space.bodyPadding),
			PaddingRight = UDim.new(0, space.bodyPadding),
		}),
	})
end

local function GamepadImageArea()
	local designTokens = useDesignTokens()
	local menuNavigationPrompt = designTokens.LuaApps.MenuNavigationPrompt
	local typography = menuNavigationPrompt.Typography
	local color = menuNavigationPrompt.Color
	local size = menuNavigationPrompt.Size
	local space = menuNavigationPrompt.Space

	local str = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonSelect)
	local localization = useLocalization({
		ButtonLabelText = buttonLabelTexts[str] or "CoreScripts.InGameMenu.Label.ViewButton",
	})

	local image = UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonSelect)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, space.iconPadding),
		}),
		ButtonLabelGroup = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 0,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, space.iconPadding),
			}),
			Icon = React.createElement("ImageLabel", {
				LayoutOrder = 0,
				BackgroundTransparency = 1,
				Image = image,
				Size = UDim2.fromOffset(size.iconSize, size.iconSize),
			}),
			ControllerButtonLabel = React.createElement("TextLabel", {
				Text = localization.ButtonLabelText,
				LayoutOrder = 100,
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(typography.label.Font),
				TextSize = typography.label.FontSize,
				TextColor3 = color.textColor.Color3,
				Size = UDim2.fromOffset(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),
		}),
		ControllerImage = React.createElement("ImageLabel", {
			Image = "rbxasset://textures/ui/Gamepad/ControllerSelect.png",
			Size = UDim2.fromScale(1, 1),
			LayoutOrder = 100,
			BackgroundTransparency = 1,
		}, {
			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = size.imageWidth / size.imageHeight,
			}),
			UISizeConstraint = React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(size.imageWidth, size.imageHeight),
				MinSize = Vector2.new(size.imageWidth * 0.5, size.imageHeight * 0.5),
			}),
		}),
	})
end

local function Body(props)
	local designTokens = useDesignTokens()
	local menuNavigationPrompt = designTokens.LuaApps.MenuNavigationPrompt
	local typography = menuNavigationPrompt.Typography
	local color = menuNavigationPrompt.Color
	local size = menuNavigationPrompt.Size
	local space = menuNavigationPrompt.Space

	local str = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonSelect)
	local _ = buttonLabelTexts[str]

	local localization = useLocalization({
		OkText = "CoreScripts.InGameMenu.Ok",
		Description = "CoreScripts.InGameMenu.EducationalPopup.UINavigation.Description",
	})

	return React.createElement("Frame", {
		LayoutOrder = 200,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, space.bodyPadding),
		}),
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, space.bodyPadding),
			PaddingRight = UDim.new(0, space.bodyPadding),
			PaddingTop = UDim.new(0, space.bodyPadding),
			PaddingBottom = UDim.new(0, space.bodyPadding),
		}),
		GamepadImageArea = React.createElement(GamepadImageArea),
		ImageDescription = React.createElement("TextLabel", {
			Text = localization.Description,
			LayoutOrder = 100,
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(typography.caption.Font),
			TextSize = typography.caption.FontSize,
			TextColor3 = color.textColor.Color3,
			TextWrapped = true,
			LineHeight = typography.caption.LineHeight,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
		}),
		ConfirmationButton = React.createElement(Button, {
			buttonType = ButtonType.PrimarySystem,
			layoutOrder = 200,
			size = UDim2.new(1, 0, 0, size.buttonHeight),
			text = localization.OkText,
			onActivated = props.onDismissed,
			icon = if props.selectButtonDismissesGamepadNavigationDialog
				then UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonSelect)
				else nil,
		}),
	})
end

local function GamepadNavigationDialog(props)
	local designTokens = useDesignTokens()
	local menuNavigationPrompt = designTokens.LuaApps.MenuNavigationPrompt
	local color = menuNavigationPrompt.Color
	local size = menuNavigationPrompt.Size
	local space = menuNavigationPrompt.Space
	local radius = menuNavigationPrompt.Radius

	React.useEffect(function()
		default:onShowGamepadNavigationDialog()
		ContextActionService:BindCoreAction(
			"ConfirmBindComponentMapperTokenModule",
			function(_, userInputState, _)
				if userInputState == Enum.UserInputState.End then
					props.onDismissed()
				end
			end,
			false,
			if props.selectButtonDismissesGamepadNavigationDialog then Enum.KeyCode.ButtonSelect else Enum.KeyCode.ButtonA
		)

		return function()
			default:onDismissGamepadNavigationDialog()
			ContextActionService:UnbindCoreAction("ConfirmBindComponentMapperTokenModule")
		end
	end)

	return React.createElement("Frame", {
		BackgroundColor3 = color.backgroundUiColor.Color3,
		BackgroundTransparency = color.backgroundUiColor.Transparency,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(size.promptWidth / size.displayWidth, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, radius.cornerRadius),
		}),
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		HeaderArea = React.createElement(HeaderArea),
		Separator = React.createElement("Frame", {
			LayoutOrder = 100,
			Size = UDim2.new(1, -2 * space.bodyPadding, 0, 1),
			BackgroundColor3 = color.separatorColor.Color3,
			BackgroundTransparency = color.separatorColor.Transparency,
			BorderSizePixel = 0,
		}),
		Body = React.createElement(Body, props),
		UISizeConstraint = React.createElement("UISizeConstraint", {
			MaxSize = Vector2.new(math.huge, math.huge),
			MinSize = Vector2.new(size.imageWidth + 2 * space.bodyPadding, 1),
		}),
	})
end

return GamepadNavigationDialog