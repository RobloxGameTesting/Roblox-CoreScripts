local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local React = require(CorePackages.Packages.React)

local VerifiedBadges = require(CorePackages.Workspace.Packages.VerifiedBadges)

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo
local t = InGameMenuDependencies.t

local Cell = UIBlox.App.Table.Cell
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation
local LoadableImage = UIBlox.App.Loading.LoadableImage
local LoadingStrategy = UIBlox.App.Loading.Enum.LoadingStrategy
local Images = UIBlox.App.ImageSet.Images
local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local Package = script.Parent.Parent
local Assets = require(Package.Resources.Assets)
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local udim = UDim.new(0, 24)

local PlayerCell = Roact.PureComponent:extend("PlayerCell")

PlayerCell.validateProps = t.strictInterface({
	userId = t.number,
	username = t.string,
	displayName = t.optional(t.string),
	hasVerifiedBadge = t.optional(t.boolean),
	isOnline = t.optional(t.boolean),
	isSelected = t.optional(t.boolean),
	LayoutOrder = t.union(t.integer, t.table),
	Visible = t.optional(t.boolean),
	loadingStrategy = t.optional(LoadingStrategy.isEnumValue),

	onActivated = t.optional(t.callback),
	memoKey = t.optional(t.number),
	[Roact.Children] = t.optional(t.table),
	[Roact.Change.AbsolutePosition] = t.optional(t.callback),
	forwardRef = t.optional(t.union(t.callback, t.table)),
	UserInputService = t.optional(t.union(t.Instance, t.table)),
})

PlayerCell.defaultProps = {
	Visible = true,
	UserInputService = UserInputService,
}

function PlayerCell:init()
	function self.onActivated()
		if self.props.onActivated and self.props.userId then
			self.props.onActivated(self.props.userId)
		end
	end
end

function PlayerCell:renderButtons()
	local v = self.props[Roact.Children] or {}
	local joined = Cryo.Dictionary.join(v, {
		List = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
		}),
	})

	return joined
end

function PlayerCell:renderWithSelectionCursor(_)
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
				OnlineStatus = {
					Color = p.Color.System.Success.Color3,
					Transparency = p.Color.System.Success.Transparency,
				},
			},
		}
	end, function(p)
		local v = p.Theme.BackgroundContrast
		local v2 = 1.1
		if self.props.isSelected then
			v = p.Theme.BackgroundOnHover
			v2 = 0.23
		end
		local color = v.Color

		local children = {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 3) }),
			Border = Roact.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.new(
					color.R * v2,
					color.G * v2,
					color.B * v2
				),
				Transparency = 0,
				Thickness = 2,
			}),
		}

		local children2 = {
			BorderRadius = Roact.createElement("UICorner", { CornerRadius = udim }),
			PlayerIcon = Roact.createElement(LoadableImage, {
				loadingStrategy = self.props.loadingStrategy,
				Size = UDim2.fromScale(1, 1),
				ImageColor3 = props.isOnline and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(115, 115, 115),
				BackgroundTransparency = 1,
				Image = props.userId > 0 and "rbxthumb://type=AvatarHeadShot&id=" .. props.userId .. "&w=60&h=60" or "",
				ZIndex = 2,
				LayoutOrder = 1,
				useShimmerAnimationWhileLoading = true,

				renderOnFailed = function()
					if FFlagCoreUiMigrateUIBloxToFoundation then
						return Roact.createElement(Image, {
							Size = UDim2.fromScale(1, 1),
							Image = "icons/common/user",
							ZIndex = 2,
							LayoutOrder = 1,
							cornerRadius = udim,
						})
					end
					return Roact.createElement(ImageSetLabel, {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Image = Images["icons/common/user"],
						ZIndex = 2,
						LayoutOrder = 1,
					}, {
						Corner = Roact.createElement("UICorner", { CornerRadius = udim }),
					})
				end,

				cornerRadius = udim,
			}),
			OnlineIndicator = self.props.isOnline
				and (if FFlagCoreUiMigrateUIBloxToFoundation then Roact.createElement(Image, {
					AnchorPoint = Vector2.new(1, 1),
					Image = Assets.Images.Circle,
					imageStyle = { Color3 = props.isOnline and p.Theme.OnlineStatus.Color or nil, Transparency = 0 },
					Position = UDim2.new(1, -3, 1, -3),
					Size = UDim2.new(0, 6, 0, 6),
					ZIndex = 3,
				}, children) else Roact.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(1, 1),
					Image = Assets.Images.Circle,
					ImageColor3 = props.isOnline and p.Theme.OnlineStatus.Color or nil,
					Position = UDim2.new(1, -3, 1, -3),
					Size = UDim2.new(0, 6, 0, 6),
					ZIndex = 3,
				}, children))
				or nil,
		}

		return Roact.createElement(Cell, {
			background = self.props.isSelected and Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = color,
				BackgroundTransparency = v.Transparency,
			}) or nil,
			onActivated = self.onActivated,
			[Roact.Change.AbsolutePosition] = self.props[Roact.Change.AbsolutePosition],
			[Roact.Ref] = self.props.forwardRef or nil,

			layoutOrder = props.LayoutOrder,
			size = UDim2.new(1, 0, 0, 72),
			head = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0, 0),
				Size = UDim2.new(1, -20, 0, 72),
				AutomaticSize = Enum.AutomaticSize.XY,
			}, {
				HeadListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				AvatarBackground = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Image, {
						Image = "component_assets/userBG_dark",
						Size = UDim2.new(0, 48, 0, 48),
					}, children2)
					else Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Image = Images["component_assets/userBG_dark"],
						Size = UDim2.new(0, 48, 0, 48),
					}, children2),

				NameContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -68, 0, 72),
					Position = UDim2.fromOffset(48, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					LayoutOrder = 2,
				}, {
					NameListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					NamePadding = Roact.createElement("UIPadding", { PaddingLeft = UDim.new(0, 6) }),
					DisplayNameLabel = Roact.createElement(VerifiedBadges.EmojiWrapper, {
						emoji = if props.hasVerifiedBadge then VerifiedBadges.emoji.verified else "",
						automaticSize = Enum.AutomaticSize.None,
						size = UDim2.new(1, -40, 0, 20),
					}, {
						DisplayNameLabel = Roact.createElement(ThemedTextLabel, {
							fontKey = "CaptionHeader",
							themeKey = "TextEmphasis",
							BackgroundTransparency = 1,
							Text = text or props.username,
							Size = UDim2.new(1, 0, 0, 20),
							AutomaticSize =
								if props.hasVerifiedBadge then Enum.AutomaticSize.XY else Enum.AutomaticSize.None,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							LayoutOrder = 1,
						}),
					}),
					UsernameLabel = Roact.createElement(ThemedTextLabel, {
						fontKey = "Footer",
						themeKey = "TextDefault",
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0, 0.5),
						Size = UDim2.new(1, 0, 0, 14),
						Text = "@" .. props.username,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						LayoutOrder = 2,
					}),
				}),
			}),
			tail = Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 0, 1, 0),
			}, self:renderButtons()),
		})
	end)
end

function PlayerCell:render()
	return fn(function(p)
		return self:renderWithSelectionCursor(p)
	end)
end

return React.memo(PlayerCell, function(a, b)
	return a.isSelected == b.isSelected
		and a.isOnline == b.isOnline
		and a[Roact.Change.AbsolutePosition] == b[Roact.Change.AbsolutePosition]
		and a.forwardRef == b.forwardRef
		and a.memoKey == b.memoKey
		and a.loadingStrategy == b.loadingStrategy
end)