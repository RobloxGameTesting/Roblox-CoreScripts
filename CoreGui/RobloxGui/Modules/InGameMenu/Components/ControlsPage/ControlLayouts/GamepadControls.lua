local UserInputService = game:GetService("UserInputService")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox

local Package = script.Parent.Parent.Parent.Parent

local ControlLayoutContainer = require(script.Parent.Parent.ControlLayoutContainer)
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local Assets = require(Package.Resources.Assets)
local Controls = require(Package.Resources.Controls)
local React = require(CorePackages.Packages.React)

local withLocalization = require(Package.Localization.withLocalization)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local v = #Controls.gamepadLabels.right * 43
local yOffset = v + 62

local function verticalControlsList(props)
	return withLocalization(props.controls)(function(texts)
		local children = {
			ListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 21),
			}),
		}
		for layoutOrder, text in ipairs(texts) do
			children["controlLabel_" .. layoutOrder] = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header2",
				themeKey = "TextEmphasis",
				TextXAlignment = props.TextXAlignment,
				Size = UDim2.new(0, 1, 0, 22),
				Text = text,
				LayoutOrder = layoutOrder,
			})
		end

		return Roact.createElement("Frame", {
			Position = props.Position,

			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
		}, children)
	end)
end

local function GamepadControls(props)
	local platform = UserInputService:GetPlatform()
	local isXBox360 = platform == Enum.Platform.XBox360 or platform == Enum.Platform.XBoxOne

	return Roact.createElement(ControlLayoutContainer, {
		titleText = "CoreScripts.InGameMenu.Controls.GamepadTitle",
		closeButtonRef = props.closeButtonRef,
	}, {
		GamepadImage = Roact.createElement(if FFlagCoreUiMigrateUIBloxToFoundation then Image else ImageSetLabel, {
			BackgroundTransparency = if FFlagCoreUiMigrateUIBloxToFoundation then nil else 1,
			backgroundStyle = if FFlagCoreUiMigrateUIBloxToFoundation then { Transparency = 1 } else nil,
			Image = isXBox360 and Assets.Images.GamepadXbox or Assets.Images.Gamepad,
			Size = UDim2.new(0, 473, 0, 465),
			Position = UDim2.new(0.5, 16.5, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			testId = FFlagCoreUiMigrateUIBloxToFoundation and "GamepadInstructions" or nil,
			[React.Tag] = if FFlagCoreUiMigrateUIBloxToFoundation then nil else "data-testid=GamepadInstructions",
		}, {
			LeftControlsList = Roact.createElement(verticalControlsList, {
				TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.new(0, -26, 0, 62),
				controls = Controls.gamepadLabels.left,
			}),
			RightControlsList = Roact.createElement(verticalControlsList, {
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(1, -7, 0, 62),
				controls = Controls.gamepadLabels.right,
			}),
			RightIconsControlslIst = Roact.createElement(verticalControlsList, {
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(1, 26, 0, yOffset),
				controls = Controls.gamepadLabels.camera,
			}),
		}),
	})
end

return GamepadControls