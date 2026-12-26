local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local UIBlox = InGameMenuDependencies.UIBlox

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind
local Package = script.Parent.Parent
local NavigateUp = require(Package.Thunks.NavigateUp)
local Assets = require(Package.Resources.Assets)
local Constants = require(Package.Resources.Constants)

local ZonePortal = require(Package.Components.ZonePortal)
local Direction = require(Package.Enums.Direction)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton

local Image = Foundation.Image

local ThemedTextLabel = require(script.Parent.ThemedTextLabel)

local function renderWithSelectionCursor(data, callback)
	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				IconEmphasis = {
					Color = p.Color.Content.Emphasis.Color3,
					Transparency = p.Color.Content.Emphasis.Transparency,
				},
				BackgroundContrast = {
					Color = p.Color.Surface.Surface_100.Color3,
					Transparency = p.Color.Surface.Surface_100.Transparency,
				},
			},
		}
	end, function(p)
		local children = {
			ExtraChildren = data.titleChildren,
			BackButton = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Image, {
					Image = Assets.Images.NavigateBack,
					tag = "content-emphasis anchor-center-left size-900",
					backgroundStyle = { Transparency = 1 },
					Position = UDim2.new(0, 4, 0.5, 0),
					selection = {
						NextSelectionDown = data.NextSelectionDown,
						SelectionImageObject = callback(v.RoundedRect),
					},
					onActivated = data.navigateUp,
					ref = data.buttonRef,
				})
				else Roact.createElement(ImageSetButton, {
					BackgroundTransparency = 1,
					Image = Assets.Images.NavigateBack,
					AnchorPoint = Vector2.new(0, 0.5),
					ImageColor3 = p.Theme.IconEmphasis.Color,
					ImageTransparency = p.Theme.IconEmphasis.Transparency,
					Position = UDim2.new(0, 4, 0.5, 0),
					Size = UDim2.new(0, 36, 0, 36),
					NextSelectionDown = data.NextSelectionDown,
					[Roact.Event.Activated] = data.navigateUp,
					[Roact.Ref] = data.buttonRef,
					SelectionImageObject = callback(v.RoundedRect),
				}),
		}

		return Roact.createElement("TextButton", {
			AutoButtonColor = false,
			Text = "",
			BackgroundColor3 = p.Theme.BackgroundContrast.Color,
			BackgroundTransparency = p.Theme.BackgroundContrast.Transparency,
			BorderSizePixel = 0,
			Position = data.position,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = data.visible and not data.pageIsModal,
			ZIndex = data.zIndex,
			Selectable = false,
		}, {
			PageTitle = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header1",
				themeKey = "TextEmphasis",

				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 28),
				Size = UDim2.new(1, -48, 0, 28),
				Text = data.pageTitle,
			}, children),
			PageContainer = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, Constants.Zone.ContentOffset, 1, 0),
				Size = UDim2.new(1, -Constants.Zone.ContentOffset, 1, -68),
			}, data[Roact.Children]),
			ZonePortal = Roact.createElement(ZonePortal, {
				targetZone = 0,
				direction = Direction.Left,
			}),
		})
	end)
end

local function Page(data)
	return fn(function(callback)
		return renderWithSelectionCursor(data, callback)
	end)
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		navigateUp = function()
			callback(NavigateUp)
		end,
	}
end)(Page)