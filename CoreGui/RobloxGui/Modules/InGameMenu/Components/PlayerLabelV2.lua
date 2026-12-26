local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local Package = script.Parent.Parent

local FFlagLuaMenuPerfImprovements = require(Package.Flags.FFlagLuaMenuPerfImprovements)

local GetFFlagLuaAppEnableOpenTypeSupport = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport

local GetFFlagLuaAppEnableOpenTypeIGMFix = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagLuaAppEnableOpenTypeIGMFix

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Image = Foundation.Image

local v2 = {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 24, 1, 1),
	Size = UDim2.new(0, 56, 0, 56),
}

local validatePropsWithForwardRef = require(CorePackages.Workspace.Packages.RoactUtils).validatePropsWithForwardRef

local PlayerLabelV2 = Roact.PureComponent:extend("PlayerLabelV2")

PlayerLabelV2.validateProps = t.strictInterface(validatePropsWithForwardRef({
	userId = t.number,
	username = t.string,
	displayName = t.string,
	isOnline = t.boolean,
	isSelected = t.boolean,
	LayoutOrder = t.integer,
	Visible = t.optional(t.boolean),

	onActivated = t.optional(t.callback),

	[Roact.Children] = t.optional(t.table),
	[Roact.Change.AbsolutePosition] = t.optional(t.callback),
	[Roact.Ref] = t.optional(t.union(t.callback, t.table)),
}))

PlayerLabelV2.defaultProps = { Visible = true }

if FFlagLuaMenuPerfImprovements then
	function PlayerLabelV2:init()
		function self.onActivated()
			self.props.onActivated(self.props.userId)
		end
	end
end

function PlayerLabelV2:renderButtons()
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

function PlayerLabelV2:renderWithSelectionCursor(callback)
	local props = self.props
	local text = props.displayName ~= "" and props.displayName or props.username

	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				BackgroundContrast = {
					Color = p.Color.Surface.Surface_100.Color3,
					Transparency = p.Color.Surface.Surface_100.Transparency,
				},
				BackgroundOnHover = {
					Color = p.Color.State.Hover.Color3,
					Transparency = p.Color.State.Hover.Transparency,
				},
			},
		}
	end, function(p)
		local v3 = p.Theme.BackgroundContrast
		if self.props.isSelected then
			v3 = p.Theme.BackgroundOnHover
		end

		local onActivated = self.props.onActivated
		if FFlagLuaMenuPerfImprovements then
			onActivated = self.props.onActivated and self.onActivated or nil
		end

		local forwardRef = self.props.forwardRef

		return Roact.createElement("TextButton", {
			BackgroundTransparency = v3.Transparency,
			BackgroundColor3 = v3.Color,
			BorderSizePixel = 0,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, 71),
			Visible = props.Visible,
			Text = "",
			AutoButtonColor = false,

			[Roact.Event.Activated] = onActivated,
			[Roact.Change.AbsolutePosition] = self.props[Roact.Change.AbsolutePosition],
			[Roact.Ref] = forwardRef,
			SelectionImageObject = callback(v.Square),
		}, {
			PlayerIcon = if FFlagCoreUiMigrateUIBloxToFoundation
				then Roact.createElement(Image, Cryo.Dictionary.join(v2, {
					Image = props.userId > 0 and "rbxthumb://type=AvatarHeadShot&id=" .. props.userId .. "&w=60&h=60"
						or "",

					imageStyle = {
						Color3 = props.isOnline and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(115, 115, 115),
						Transparency = 0,
					},
					ZIndex = 2,
				}))
				else Roact.createElement(ImageSetLabel, Cryo.Dictionary.join(v2, {
					ImageColor3 = props.isOnline and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(115, 115, 115),
					BackgroundTransparency = 1,
					Image = props.userId > 0 and "rbxthumb://type=AvatarHeadShot&id=" .. props.userId .. "&w=60&h=60"
						or "",
					ZIndex = 2,
				})),

			DisplayNameLabel = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header2",
				themeKey = "TextEmphasis",

				Position = UDim2.new(0, 104, 0, 14),
				AnchorPoint = Vector2.new(0, 0),
				Size = UDim2.new(0, 219, 0, 22),
				Text = text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),

			UsernameLabel = Roact.createElement(ThemedTextLabel, {
				fontKey = "Header2",
				themeKey = "TextDefault",

				Position = UDim2.new(0, 104, 0, 36),
				Size = UDim2.new(0, 219, 0, 22),
				Text = "@" .. props.username,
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

function PlayerLabelV2:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		PlayerLabelV2,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)