local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local t = InGameMenuDependencies.t
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local Images = UIBlox.App.ImageSet.Images
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Image = Foundation.Image

local v2 = FFlagCoreUiMigrateUIBloxToFoundation and "icons/menu/home_on" or Images["icons/menu/home_on"]

local v3 = FFlagCoreUiMigrateUIBloxToFoundation and "icons/menu/home_off" or Images["icons/menu/home_off"]

local HomeButton = Roact.PureComponent:extend("HomeButton")

HomeButton.validateProps = t.strictInterface({
	on = t.optional(t.boolean),
	anchorPoint = t.optional(t.Vector2),
	position = t.optional(t.UDim2),
	layoutOrder = t.optional(t.integer),
	onActivated = t.callback,
})

HomeButton.defaultProps = { on = false }

function HomeButton:renderWithSelectionCursor(callback)
	local image = self.props.on and v2 or v3
	return Roact.createElement("Frame", {
		AnchorPoint = self.props.anchorPoint,
		BackgroundTransparency = 1,
		Position = self.props.position,
		Size = UDim2.fromOffset(64, 64),
		LayoutOrder = self.props.layoutOrder,
	}, {
		HomeButton = if FFlagCoreUiMigrateUIBloxToFoundation
			then Roact.createElement(Image, {
				Image = image,
				tag = "position-center-center anchor-center-center size-800",
				backgroundStyle = { Transparency = 1 },
				selection = { SelectionImageObject = callback(v.RoundedRect) },
				onActivated = self.props.onActivated,
			})
			else Roact.createElement(ImageSetButton, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = image,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(32, 32),
				SelectionImageObject = callback(v.RoundedRect),
				[Roact.Event.Activated] = self.props.onActivated,
			}),
	})
end

function HomeButton:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return HomeButton