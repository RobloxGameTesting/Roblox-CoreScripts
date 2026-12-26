local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent

local Assets = require(Package.Resources.Assets)
local divideTransparency = require(Package.Utility.divideTransparency)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local ThemedButton = Roact.PureComponent:extend("ThemedButton")

ThemedButton.validateProps = t.strictInterface({
	normalThemeKey = t.string,
	hoverThemeKey = t.string,

	imageProps = t.strictInterface({
		Image = t.union(t.string, t.table),
		ScaleType = t.enum(Enum.ScaleType),
		SliceCenter = t.Rect,
	}),

	enabled = t.optional(t.boolean),
	renderChildren = t.callback,
	onActivated = t.callback,

	AnchorPoint = t.optional(t.Vector2),
	LayoutOrder = t.optional(t.integer),
	Position = t.optional(t.UDim2),
	Size = t.optional(t.UDim2),
	Visible = t.optional(t.boolean),
	ButtonRef = t.optional(t.union(t.callback, t.table)),
})

ThemedButton.defaultProps = {
	imageProps = Assets.Images.RoundedRect,
	enabled = true,
}

function ThemedButton:init()
	self:setState({ hover = false, press = false })
end

function ThemedButton:renderWithSelectionCursor(callback)
	local props = self.props
	local themeKey = props.normalThemeKey

	if props.enabled and self.state.hover then
		themeKey = props.hoverThemeKey
	end

	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				BackgroundDefault = {
					Color = p.Color.Surface.Surface_0.Color3,
					Transparency = p.Color.Surface.Surface_0.Transparency,
				},
				BackgroundContrast = {
					Color = p.Color.Surface.Surface_100.Color3,
					Transparency = p.Color.Surface.Surface_100.Transparency,
				},
				BackgroundMuted = {
					Color = p.Color.Surface.Surface_200.Color3,
					Transparency = p.Color.Surface.Surface_200.Transparency,
				},
				BackgroundUIDefault = {
					Color = p.Color.Surface.Surface_300.Color3,
					Transparency = p.Color.Surface.Surface_300.Transparency,
				},
				BackgroundUIContrast = {
					Color = p.Color.OverMedia.OverMedia_0.Color3,
					Transparency = p.Color.OverMedia.OverMedia_0.Transparency,
				},
				BackgroundOnHover = {
					Color = p.Color.State.Hover.Color3,
					Transparency = p.Color.State.Hover.Transparency,
				},
				BackgroundOnPress = {
					Color = p.Color.State.Press.Color3,
					Transparency = p.Color.State.Press.Transparency,
				},
				UIDefault = {
					Color = p.Color.Shift.Shift_200.Color3,
					Transparency = p.Color.Shift.Shift_200.Transparency,
				},
				UIMuted = {
					Color = p.Color.Shift.Shift_100.Color3,
					Transparency = p.Color.Shift.Shift_100.Transparency,
				},
				UIEmphasis = {
					Color = p.Color.Shift.Shift_400.Color3,
					Transparency = p.Color.Shift.Shift_400.Transparency,
				},
				ContextualPrimaryDefault = {
					Color = p.Color.ActionEmphasis.Background.Color3,
					Transparency = p.Color.ActionEmphasis.Background.Transparency,
				},
				ContextualPrimaryContent = {
					Color = p.Color.ActionEmphasis.Foreground.Color3,
					Transparency = p.Color.ActionEmphasis.Foreground.Transparency,
				},
				SystemPrimaryDefault = {
					Color = p.Color.ActionSubEmphasis.Background.Color3,
					Transparency = p.Color.ActionSubEmphasis.Background.Transparency,
				},
				SystemPrimaryContent = {
					Color = p.Color.ActionSubEmphasis.Foreground.Color3,
					Transparency = p.Color.ActionSubEmphasis.Foreground.Transparency,
				},
				IconDefault = {
					Color = p.Color.Content.Default.Color3,
					Transparency = p.Color.Content.Default.Transparency,
				},
				IconEmphasis = {
					Color = p.Color.Content.Emphasis.Color3,
					Transparency = p.Color.Content.Emphasis.Transparency,
				},
				IconOnHover = {
					Color = p.Color.Content.Emphasis.Color3,
					Transparency = p.Color.Content.Emphasis.Transparency,
				},
				TextEmphasis = {
					Color = p.Color.Content.Emphasis.Color3,
					Transparency = p.Color.Content.Emphasis.Transparency,
				},
				TextDefault = {
					Color = p.Color.Content.Default.Color3,
					Transparency = p.Color.Content.Default.Transparency,
				},
				TextMuted = {
					Color = p.Color.Content.Muted.Color3,
					Transparency = p.Color.Content.Muted.Transparency,
				},
				TextLink = {
					Color = p.Color.Content.Link.Color3,
					Transparency = p.Color.Content.Link.Transparency,
				},
				Divider = {
					Color = p.Color.Stroke.Emphasis.Color3,
					Transparency = p.Color.Stroke.Emphasis.Transparency,
				},
				Overlay = {
					Color = p.Color.Common.Scrim.Color3,
					Transparency = p.Color.Common.Scrim.Transparency,
				},
				DropShadow = {
					Color = p.Color.Common.Shadow.Color3,
					Transparency = p.Color.Common.Shadow.Transparency,
				},
				NavigationBar = {
					Color = p.Color.Common.NavigationBar.Color3,
					Transparency = p.Color.Common.NavigationBar.Transparency,
				},
				PlaceHolder = {
					Color = p.Color.Common.Shimmer.Color3,
					Transparency = p.Color.Common.Shimmer.Transparency,
				},
				OnlineStatus = {
					Color = p.Color.System.Success.Color3,
					Transparency = p.Color.System.Success.Transparency,
				},
				OfflineStatus = {
					Color = p.Color.System.Neutral.Color3,
					Transparency = p.Color.System.Neutral.Transparency,
				},
				Success = {
					Color = p.Color.System.Success.Color3,
					Transparency = p.Color.System.Success.Transparency,
				},
				Alert = {
					Color = p.Color.System.Alert.Color3,
					Transparency = p.Color.System.Alert.Transparency,
				},
				Badge = {
					Color = p.Color.System.Contrast.Color3,
					Transparency = p.Color.System.Contrast.Transparency,
				},
				BadgeContent = {
					Color = p.Inverse.Content.Emphasis.Color3,
					Transparency = p.Inverse.Content.Emphasis.Transparency,
				},
				SecondaryDefault = {
					Color = p.Color.Extended.White.White_70.Color3,
					Transparency = p.Color.Extended.White.White_70.Transparency,
				},
				SecondaryOnHover = {
					Color = p.Color.Extended.White.White_100.Color3,
					Transparency = p.Color.Extended.White.White_100.Transparency,
				},
			},
		}
	end, function(p)
		local entry = p.Theme[themeKey]
		assert(entry ~= nil, "theme key " .. themeKey .. " is nil")
		local imageTransparency = divideTransparency(entry.Transparency, if self.state.press then 2 else 1)
		if not props.enabled then
			imageTransparency = 0.5
		end
		return Roact.createElement(ImageSetButton, {
			Visible = props.Visible,
			BackgroundTransparency = 1,
			ImageColor3 = entry.Color,
			Position = props.Position,
			Size = props.Size,
			AnchorPoint = props.AnchorPoint,
			ImageTransparency = imageTransparency,
			LayoutOrder = props.LayoutOrder,
			ScaleType = props.imageProps.ScaleType,
			SliceCenter = props.imageProps.SliceCenter,
			Image = props.imageProps.Image,
			SelectionImageObject = callback(v.RoundedRectNoInset),
			[Roact.Event.Activated] = function()
				if props.enabled then
					props.onActivated()
				end
			end,
			[Roact.Event.MouseEnter] = function()
				self:setState({ hover = true })
			end,
			[Roact.Event.MouseLeave] = function()
				self:setState({ hover = false, press = false })
			end,
			[Roact.Event.InputBegan] = function(_, input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					self:setState({ press = true })
				end
			end,
			[Roact.Event.InputEnded] = function(_, input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					self:setState({ press = false })
				end
			end,
			[Roact.Ref] = self.props.ButtonRef,
		}, props.renderChildren(
			imageTransparency,
			props.enabled and self.state.hover,
			props.enabled and self.state.press
		))
	end)
end

function ThemedButton:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return ThemedButton