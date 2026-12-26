local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox

local InGameMenu = script:FindFirstAncestor("InGameMenu")
local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local Array = LuauPolyfill.Array

local ControlLayoutContainer = require(script.Parent.Parent.ControlLayoutContainer)
local ThemedTextLabel = require(InGameMenu.Components.ThemedTextLabel)

local Assets = require(InGameMenu.Resources.Assets)
local Controls = require(InGameMenu.Resources.Controls)
local React = require(CorePackages.Packages.React)

local withLocalization = require(InGameMenu.Localization.withLocalization)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local byLabelKey = {
	ResetCameraLabel = "CoreScripts.InGameMenu.Controls.ResetCameraLabel",
	MenuLabel = "CoreScripts.InGameMenu.Controls.MenuLabel",
	SelectItemLabel = "CoreScripts.InGameMenu.Controls.SelectItemLabel",
	BackExitLabel = "CoreScripts.InGameMenu.Controls.BackExitLabel",
	FirstPersonCameraLabel = "CoreScripts.InGameMenu.Controls.FirstPersonCameraLabel",
	JumpSelectLabel = "CoreScripts.InGameMenu.Controls.JumpSelectLabel",
}

local function GamepadControls(_)
	return Roact.createElement(
		ControlLayoutContainer,
		{ titleText = "CoreScripts.InGameMenu.Controls.GamepadTitle" },
		{
			GamepadImage = Roact.createElement(if FFlagCoreUiMigrateUIBloxToFoundation then Image else ImageSetLabel, {
				BackgroundTransparency = if FFlagCoreUiMigrateUIBloxToFoundation then nil else 1,
				backgroundStyle = if FFlagCoreUiMigrateUIBloxToFoundation then { Transparency = 1 } else nil,
				Image = Assets.Images.GamepadQuest,
				Size = UDim2.new(1, 0, 0.6, 0),
				Position = UDim2.new(0.5, 16.5, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				testId = FFlagCoreUiMigrateUIBloxToFoundation and "VRGamepadInstructions" or nil,
				[React.Tag] = if FFlagCoreUiMigrateUIBloxToFoundation then nil else "data-testid=VRGamepadInstructions",
			}, {
				Array.map(Controls.questGamepadLabels, function(questGamepadLabel, layoutOrder)
					local entry = byLabelKey[questGamepadLabel.labelKey]

					return withLocalization({ entry })(function(texts)
						return Roact.createElement(ThemedTextLabel, {
							key = questGamepadLabel.labelKey,
							fontKey = "Header2",
							themeKey = "TextEmphasis",
							TextXAlignment = questGamepadLabel.xAlignment or Enum.TextXAlignment.Right,
							Size = UDim2.new(questGamepadLabel.width, 0, 0.026, 0),
							Text = texts[1],
							LayoutOrder = layoutOrder,
							Position = UDim2.new(questGamepadLabel.xPosition, 0, questGamepadLabel.yPosition, 0),
							TextScaled = true,
						})
					end)
				end),
			}),
		}
	)
end

return GamepadControls