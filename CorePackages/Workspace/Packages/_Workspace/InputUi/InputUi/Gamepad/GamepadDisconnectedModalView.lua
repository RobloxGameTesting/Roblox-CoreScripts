local MemStorageService = game:GetService("MemStorageService")
local UserInputService = game:GetService("UserInputService")
local InputUi = script:FindFirstAncestor("InputUi")
local parent = InputUi.Parent
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useDesignTokens = require(parent.Style).useDesignTokens
local GamepadDisconnectTokenMapper = require(script.Parent.GamepadDisconnectTokenMapper)

local gamepadMessageKeyEngineFeature = game:GetEngineFeature("GamepadMessageKeyEngineFeature")

return function(p)
	local designTokens = useDesignTokens()
	local color3 = designTokens.Color.Content.Emphasis.Color3
	local transparency = designTokens.Color.Content.Emphasis.Transparency

	local gamepadDisconnect = designTokens.LuaApps.GamepadDisconnect
	local designWidth = gamepadDisconnect.designWidth
	local imageWidth = gamepadDisconnect.imageWidth
	local imageHeight = gamepadDisconnect.imageHeight
	local textContainerWidth = gamepadDisconnect.textContainerWidth
	local horizontalInnerPadding = gamepadDisconnect.horizontalInnerPadding
	local verticalPadding = gamepadDisconnect.verticalPadding

	local gamepadDisconnectMessageKey

	if gamepadMessageKeyEngineFeature then
		gamepadDisconnectMessageKey = MemStorageService:GetItem("GamepadDisconnectMessageKey")
		if gamepadDisconnectMessageKey == "" then
			gamepadDisconnectMessageKey = "Feature.GamepadDisconnect.Label.MessageGeneric"
		end
	else
		gamepadDisconnectMessageKey = "Feature.GamepadDisconnect.Label.Message"
	end

	local localization = useLocalization({
		title = "Feature.GamepadDisconnect.Label.Title",
		message = gamepadDisconnectMessageKey,
	})

	local text = string.format(localization.message, p.username, UserInputService:GetStringForKeyCode(Enum.KeyCode.A))

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
	}, {
		Modal = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, -verticalPadding * 2),
			BackgroundTransparency = designTokens.Color.OverMedia.OverMedia_0.Transparency,
			BackgroundColor3 = designTokens.Color.OverMedia.OverMedia_0.Color3,
			BorderSizePixel = 0,
		}, {
			Content = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, imageHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(horizontalInnerPadding / designWidth, 0),
				}),
				ControllerImage = React.createElement("ImageLabel", {
					Image = "rbxasset://textures/ui/Gamepad/Controller.png",
					Size = UDim2.new(imageWidth / designWidth, 0, 0, imageHeight),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					ScaleType = Enum.ScaleType.Fit,
				}, {
					UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
						AspectRatio = imageWidth / imageHeight,
					}),
					UISizeConstraint = React.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(imageWidth, imageHeight),
						MinSize = Vector2.new(imageWidth * 0.5, imageHeight * 0.5),
					}),
				}),

				TextContainer = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(textContainerWidth / designWidth, 0, 0, imageHeight),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, designTokens.Size.Size_800),
					}),
					TitleRow = React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.fromScale(1, 0),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							Padding = UDim.new(24 / textContainerWidth, 0),
						}),
						Icon = React.createElement(ImageSetLabel, {
							Image = Images["icons/menu/about_large"],
							BackgroundTransparency = 1,
							LayoutOrder = 1,
							Size = UDim2.fromOffset(designTokens.Size.Size_1200, designTokens.Size.Size_1200),
						}),
						Title = React.createElement("TextLabel", {
							Text = localization.title,
							BackgroundTransparency = 1,
							TextColor3 = color3,
							TextTransparency = transparency,
							TextSize = designTokens.Typography.HeadingLarge.FontSize,
							FontFace = normalizeFontFace(designTokens.Typography.HeadingLarge.Font),
							LayoutOrder = 2,
							TextXAlignment = Enum.TextXAlignment.Left,
						}),
					}),
					Message = React.createElement("TextLabel", {
						Text = text,
						AutomaticSize = Enum.AutomaticSize.XY,
						Size = UDim2.fromOffset(0, 0),
						BackgroundTransparency = 1,
						TextColor3 = color3,
						TextTransparency = transparency,
						TextSize = designTokens.Typography.TitleLarge.FontSize,
						FontFace = normalizeFontFace(designTokens.Typography.TitleLarge.Font),
						LayoutOrder = 2,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				}),
			}),
		}),
	})
end