local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t
local Package = script.Parent.Parent

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Images = UIBlox.App.ImageSet.Images
local AssetImage = require(Package.Components.AssetImage)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local getGameIconRequestSize = require(Package.Components.getGameIconRequestSize)

local GameIcon = Roact.PureComponent:extend("GameIcon")

GameIcon.validateProps = t.strictInterface({
	gameId = t.number,
	iconSize = t.numberMin(0),
	layoutOrder = t.optional(t.number),
	cornerRadius = t.optional(t.UDim),
	Position = t.optional(t.UDim2),
	AnchorPoint = t.optional(t.Vector2),
})

function GameIcon:render()
	local iconSize = self.props.iconSize
	local gameIconRequestSize = getGameIconRequestSize(iconSize)
	local gameId = self.props.gameId
	local cornerRadius = self.props.cornerRadius

	local image = ("rbxthumb://type=GameIcon&id=%d&w=%d&h=%d"):format(gameId, gameIconRequestSize, gameIconRequestSize)

	if gameId == 0 then
		local v = 44
		if iconSize <= 44 then
			v = iconSize
		end
		return withFoundationOrUIBloxStyle(function(p)
			return {
				Theme = {
					PlaceHolder = {
						Color = p.Color.Common.Shimmer.Color3,
						Transparency = p.Color.Common.Shimmer.Transparency,
					},
					UIDefault = {
						Color = p.Color.Shift.Shift_200.Color3,
						Transparency = p.Color.Shift.Shift_200.Transparency,
					},
				},
			}
		end, function(p)
			return Roact.createElement(AssetImage.Label, {
				imageKey = "RoundedRect",
				Size = UDim2.fromOffset(iconSize, iconSize),
				ImageColor3 = p.Theme.PlaceHolder.Color,
				ImageTransparency = p.Theme.PlaceHolder.Transparency,
				LayoutOrder = self.props.layoutOrder,
				Position = self.props.Position,
				AnchorPoint = self.props.AnchorPoint,
			}, {
				PlaceholderIcon = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Image, {
						Size = UDim2.fromOffset(v, v),
						Position = UDim2.fromScale(0.5, 0.5),
						Image = "icons/imageUnavailable",
						imageStyle = { Color3 = p.Theme.UIDefault.Color, Transparency = p.Theme.UIDefault.Transparency },
						AnchorPoint = Vector2.new(0.5, 0.5),
						cornerRadius = cornerRadius,
					})
					else Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Size = UDim2.fromOffset(v, v),
						Position = UDim2.fromScale(0.5, 0.5),
						Image = Images["icons/imageUnavailable"],
						ImageColor3 = p.Theme.UIDefault.Color,
						ImageTransparency = p.Theme.UIDefault.Transparency,
						AnchorPoint = Vector2.new(0.5, 0.5),
					}, {
						UICorner = cornerRadius
							and cornerRadius ~= UDim.new(0, 0)
							and Roact.createElement("UICorner", { CornerRadius = cornerRadius })
							or nil,
					}),
			})
		end)
	end
	return Roact.createElement("ImageLabel", {
		Image = image,
		Size = UDim2.fromOffset(iconSize, iconSize),
		BackgroundTransparency = 1,
		LayoutOrder = self.props.layoutOrder,
		Position = self.props.Position,
		AnchorPoint = self.props.AnchorPoint,
	}, {
		UICorner = cornerRadius
			and cornerRadius ~= UDim.new(0, 0)
			and Roact.createElement("UICorner", { CornerRadius = cornerRadius })
			or nil,
	})
end

return GameIcon