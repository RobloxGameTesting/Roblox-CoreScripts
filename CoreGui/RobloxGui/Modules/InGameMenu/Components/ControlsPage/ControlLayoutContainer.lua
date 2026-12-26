local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)

local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Package = script.Parent.Parent.Parent

local GlobalConfig = require(Package.GlobalConfig)

local ThemedTextLabel = require(script.Parent.Parent.ThemedTextLabel)
local Divider = require(script.Parent.Parent.Divider)

local NavigateBack = require(Package.Actions.NavigateBack)

local withLocalization = require(Package.Localization.withLocalization)

local Assets = require(Package.Resources.Assets)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Image = Foundation.Image

local strictInterface = t.strictInterface({
	titleText = t.string,
	[Roact.Children] = t.optional(t.table),
	onClosed = t.callback,
	closeButtonRef = t.optional(t.table),
})

local function ControlLayoutContainerWithSelectionCursor(data, callback)
	if GlobalConfig.propValidation then
		assert(strictInterface(data))
	end

	return withLocalization({ titleText = data.titleText })(function(p)
		return withFoundationOrUIBloxStyle(function(p)
			return {
				Theme = {
					Overlay = {
						Color = p.Color.Common.Scrim.Color3,
						Transparency = p.Color.Common.Scrim.Transparency,
					},
				},
			}
		end, function(p2)
			return Roact.createElement(
				"Frame",
				{
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundColor3 = p2.Theme.Overlay.Color,
					BackgroundTransparency = 0,
					Active = true,
				},
				{
					PageContent = Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, -132),
						Position = UDim2.new(0, 0, 0, 132),
						ClipsDescendants = true,
					}, data[Roact.Children]),

					HeaderContainer = Roact.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, 132),
						BackgroundTransparency = 1,
					}, {
						Padding = Roact.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, 95),
							PaddingRight = UDim.new(0, 95),
						}),
						CloseButton = if FFlagCoreUiMigrateUIBloxToFoundation
							then Roact.createElement(Image, {
								AnchorPoint = Vector2.new(0, 0.5),
								Position = UDim2.new(0, 0, 0, 100),
								Size = UDim2.new(0, 36, 0, 36),
								backgroundStyle = { Transparency = 1 },
								Image = Assets.Images.CloseModal,
								selection = { SelectionImageObject = callback(v.RoundedRect) },
								onActivated = data.onClosed,
								ref = data.closeButtonRef,
							})
							else Roact.createElement(ImageSetButton, {
								AnchorPoint = Vector2.new(0, 0.5),
								Position = UDim2.new(0, 0, 0, 100),
								Size = UDim2.new(0, 36, 0, 36),
								Image = Assets.Images.CloseModal,
								BackgroundTransparency = 1,
								SelectionImageObject = callback(v.RoundedRect),
								[Roact.Event.Activated] = data.onClosed,
								[Roact.Ref] = data.closeButtonRef,
							}),
						HeaderTextLabel = Roact.createElement(ThemedTextLabel, {
							fontKey = "Header1",
							themeKey = "TextEmphasis",
							Size = UDim2.new(0, 250, 0, 28),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0, 100),
							Text = p.titleText,
						}),
						HeaderDivider = Roact.createElement(Divider, {
							Size = UDim2.new(1, 0, 0, 2),
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.new(0.5, 0, 1, 0),
						}),
					}),

					RadialGlowBig = if FFlagCoreUiMigrateUIBloxToFoundation
						then Roact.createElement(Image, {
							Image = Assets.Images.RadialGlow,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							backgroundStyle = { Transparency = 1 },
							SizeConstraint = Enum.SizeConstraint.RelativeXX,
							Size = UDim2.new(1, 0, 1, 0),
						})
						else Roact.createElement(ImageSetLabel, {
							BackgroundTransparency = 1,
							Image = Assets.Images.RadialGlow,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),

							SizeConstraint = Enum.SizeConstraint.RelativeXX,
							Size = UDim2.new(1, 0, 1, 0),
						}),
					RadialGlowSquashed = if FFlagCoreUiMigrateUIBloxToFoundation
						then Roact.createElement(Image, {
							Image = Assets.Images.RadialGlow,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 1, 0),
							backgroundStyle = { Transparency = 1 },
							SizeConstraint = Enum.SizeConstraint.RelativeXX,
							Size = UDim2.new(1, 0, 0.6, 0),
						})
						else Roact.createElement(ImageSetLabel, {
							BackgroundTransparency = 1,
							Image = Assets.Images.RadialGlow,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 1, 0),

							SizeConstraint = Enum.SizeConstraint.RelativeXX,
							Size = UDim2.new(1, 0, 0.6, 0),
						}),
				}
			)
		end)
	end)
end

local function ControlLayoutContainer(data)
	return fn(function(callback)
		return ControlLayoutContainerWithSelectionCursor(data, callback)
	end)
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		onClosed = function()
			callback(NavigateBack())
		end,
	}
end)(ControlLayoutContainer)