local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local Package = script.Parent.Parent

local FFlagLuaMenuPerfImprovements = require(Package.Flags.FFlagLuaMenuPerfImprovements)

local Assets = require(Package.Resources.Assets)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local v2 = {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 24, 0.5, 0),
	Size = UDim2.new(0, 44, 0, 44),
}

local validatePropsWithForwardRef = require(CorePackages.Workspace.Packages.RoactUtils).validatePropsWithForwardRef

local GetFFlagLuaAppEnableOpenTypeSupport = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport

local GetFFlagLuaAppEnableOpenTypeIGMFix = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagLuaAppEnableOpenTypeIGMFix

local PlayerLabel = Roact.PureComponent:extend("PlayerLabel")

PlayerLabel.validateProps = t.strictInterface(validatePropsWithForwardRef({
	userId = t.number,
	username = t.string,
	isOnline = t.boolean,
	isSelected = t.boolean,
	LayoutOrder = t.integer,
	Visible = t.optional(t.boolean),

	onActivated = t.optional(t.callback),

	[Roact.Children] = t.optional(t.table),
	[Roact.Change.AbsolutePosition] = t.optional(t.callback),
	[Roact.Ref] = t.optional(t.union(t.callback, t.table)),
}))

PlayerLabel.defaultProps = { Visible = true }

if FFlagLuaMenuPerfImprovements then
	function PlayerLabel:init()
		function self.onActivated()
			self.props.onActivated(self.props.userId)
		end
	end
end

function PlayerLabel:renderButtons()
	local v = self.props[Roact.Children] or {}
	local joined = Cryo.Dictionary.join(v, {
		List = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),
	})

	return joined
end

function PlayerLabel:renderWithSelectionCursor(callback)
	local props = self.props

	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				BackgroundContrast = {
					Color = p.Color.Surface.Surface_100.Color3,
					Transparency = p.Color.Surface.Surface_100.Transparency,
				},
				UIDefault = {
					Color = p.Color.Shift.Shift_200.Color3,
					Transparency = p.Color.Shift.Shift_200.Transparency,
				},
				OnlineStatus = {
					Color = p.Color.System.Success.Color3,
					Transparency = p.Color.System.Success.Transparency,
				},
			},
		}
	end, function(p)
		local backgroundContrast = p.Theme.BackgroundContrast
		if self.props.isSelected then
			backgroundContrast = {
				Color = Color3.fromRGB(48, 50, 52),
				Transparency = 0,
			}
		end

		local onActivated = self.props.onActivated
		if FFlagLuaMenuPerfImprovements then
			onActivated = self.props.onActivated and self.onActivated or nil
		end

		local forwardRef = self.props.forwardRef

		return Roact.createElement("TextButton", {
			BackgroundTransparency = backgroundContrast.Transparency,
			BackgroundColor3 = backgroundContrast.Color,
			BorderSizePixel = 0,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, 70),
			Visible = props.Visible,
			Text = "",
			AutoButtonColor = false,

			[Roact.Event.Activated] = onActivated,
			[Roact.Change.AbsolutePosition] = self.props[Roact.Change.AbsolutePosition],
			[Roact.Ref] = forwardRef,
			SelectionImageObject = callback(v.Square),
		}, {
			PlayerCutout = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(
					Image,
					Cryo.Dictionary.join(v2, {
						Image = Assets.Images.CircleCutout,
						imageStyle = { Color3 = backgroundContrast.Color, Transparency = 0 },
						ZIndex = 3,
					})
				)
				else Roact.createElement(
					ImageSetLabel,
					Cryo.Dictionary.join(v2, {
						BackgroundTransparency = 1,
						Image = Assets.Images.CircleCutout,
						ImageColor3 = backgroundContrast.Color,
						ZIndex = 3,
					})
				),
			PlayerIcon = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(
					Image,
					Cryo.Dictionary.join(v2, {
						Image = props.userId > 0
							and "rbxthumb://type=AvatarHeadShot&id=" .. props.userId .. "&w=48&h=48"
							or "",
						ZIndex = 2,
					})
				)
				else Roact.createElement(
					ImageSetLabel,
					Cryo.Dictionary.join(v2, {
						BackgroundTransparency = 1,
						Image = props.userId > 0
							and "rbxthumb://type=AvatarHeadShot&id=" .. props.userId .. "&w=48&h=48"
							or "",
						ZIndex = 2,
					})
				),

			PlayerBackground = Roact.createElement(
				"Frame",
				Cryo.Dictionary.join(v2, {
					BackgroundColor3 = p.Theme.UIDefault.Color,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
				})
			),

			OnlineIndicator = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Image, {
					AnchorPoint = Vector2.new(0, 0.5),
					Image = Assets.Images.Circle,
					imageStyle = {
						Color3 = props.isOnline and p.Theme.OnlineStatus.Color or p.Theme.UIDefault.Color,
						Transparency = 0,
					},
					Position = UDim2.new(0, 80, 0.5, 0),
					Size = UDim2.new(0, 16, 0, 16),
				})
				else Roact.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = Assets.Images.Circle,
					ImageColor3 = props.isOnline and p.Theme.OnlineStatus.Color or p.Theme.UIDefault.Color,
					Position = UDim2.new(0, 80, 0.5, 0),
					Size = UDim2.new(0, 16, 0, 16),
				}),
			UsernameLabel = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header2",
				themeKey = "TextEmphasis",

				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 100, 0.5, 0),
				Size = UDim2.new(0, 219, 0, 22),
				Text = props.username,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				OpenTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport() and GetFFlagLuaAppEnableOpenTypeIGMFix()
					then OpenTypeSupport:getUserNameStylisticAlternative()
					else nil,
			}),

			ButtonContainer = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -24, 0, 0),
				Size = UDim2.new(0, 0, 1, 0),
			}, self:renderButtons()),
		})
	end)
end

function PlayerLabel:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		PlayerLabel,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)