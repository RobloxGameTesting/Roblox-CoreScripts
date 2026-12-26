local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local UIBlox = require(parent.UIBlox)
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useCursor = UIBlox.App.SelectionCursor.useCursor
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local useStyle = require(parent.UIBlox).Core.Style.useStyle

local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEdpConsoleMediaGalleryVideo = SharedFlags.FFlagLuaAppEdpConsoleMediaGalleryVideo
local FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon = SharedFlags.FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon

local Constants = require(script.Parent.Constants)
local MediaGalleryTypes = require(script.Parent.MediaGalleryTypes)

local v = {
	titleText = "Media",
	numItemsShown = 4,
	itemAspectRatio = 16 / 9,
	animationConfig = {
		dampingRatio = 1,
		frequency = 20 / 3,
	},
	onActivated = function() end,
	onSelectionGained = function() end,
	exitFullscreen = function() end,
}

local function MediaGalleryExpandableView(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local tokens = if FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon then useTokens() else nil
	local defaultStyleProps = Constants.getDefaultStyleProps(style)
	local joined2 = Cryo.Dictionary.join(defaultStyleProps, joined.styleProps or {})
	local borderRadius = joined2.borderRadius
	local gutter = joined2.gutter
	local contentGap = joined2.contentGap
	local titleFont = joined2.titleFont
	local titleTextColor = joined2.titleTextColor

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	local state, setState = React.useState(Vector2.zero)
	local callback = React.useCallback(
		function(guiObject, _: boolean, _, _)
			local product = gutter * (joined.numItemsShown - 1)
			local x = (guiObject.AbsoluteSize.X - product) / joined.numItemsShown
			setState(Vector2.new(x, x / joined.itemAspectRatio))
		end,
		{
			gutter,
			joined.itemAspectRatio,
			joined.numItemsShown,
		}
	)

	local callback2 = React.useCallback(
		function(ancestor, _: boolean, instance, instance2)
			if not ancestor then
				return nil
			end

			local isDescendant = instance2 ~= nil and instance2:IsDescendantOf(ancestor)
			local isDescendant2 = instance ~= nil and instance:IsDescendantOf(ancestor)

			local v = not isDescendant and isDescendant2

			if isDescendant and not isDescendant2 then
				fn(ReactOtter.spring(joined.expandableAreaHeightOffset, joined.animationConfig))
				joined.mediaGalleryGainFocused(true)
				return nil
			end

			if v then
				local flag = instance2 ~= nil and instance2.AbsolutePosition.Y > instance.AbsolutePosition.Y
				if not flag then
					fn(ReactOtter.spring(0, joined.animationConfig))
				end
				joined.exitFullscreen()
				joined.mediaGalleryGainFocused(false)
				return nil
			end

			return nil
		end,
		{
			joined.expandableAreaHeightOffset,
			joined.animationConfig,
			joined.exitFullscreen,
			joined.mediaGalleryGainFocused,
		}
	)

	local cursor = useCursor(borderRadius)
	local selectionCursor = useSelectionCursor(CursorKind.Invisible)
	local selectionImageObject = if joined.showCursor then cursor else selectionCursor

	local children = React.useMemo(
		function()
			local children = {}
			for layoutOrder, item in joined.items do
				children["Item" .. layoutOrder] = React.createElement("ImageButton", {
					LayoutOrder = layoutOrder,
					Size = UDim2.fromOffset(state.X, state.Y),
					Image = item.imageId,
					ScaleType = Enum.ScaleType.Crop,
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					SelectionImageObject = selectionImageObject,
					[React.Event.Activated] = function()
						joined.onActivated(layoutOrder)
					end,
					[React.Event.SelectionGained] = function()
						joined.onSelectionGained(layoutOrder)
					end,
				}, {
					Corner = React.createElement("UICorner", { CornerRadius = borderRadius }),
					PlayIcon = if FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon and item.videoId
						then React.createElement(View, {
							tag = "auto-xy padding-medium radius-circle bg-over-media-100",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							ZIndex = 2,
							selection = { Selectable = false },
						}, {
							Icon = React.createElement(Icon, {
								name = "play-large",
								size = IconSize.Medium,
								style = tokens.Color.Content.Emphasis,
							}),
						})
						else nil,
				})
			end

			return children
		end,
		{
			state,
			joined.items,
			joined.onActivated,
			joined.onSelectionGained,
			selectionImageObject,
			borderRadius,
			if FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon then tokens else nil,
		}
	)

	local yOffset
	if titleFont.RelativeSize then
		yOffset = titleFont.RelativeSize * style.Font.BaseSize
	else
		yOffset = titleFont.FontSize
	end

	return React.createElement("CanvasGroup", {
		GroupTransparency = joined.groupTransparency,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ref = if FFlagLuaAppEdpConsoleMediaGalleryVideo then joined.rootRef else nil,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, contentGap),
		}),
		ExpandableArea = React.createElement("Frame", {
			Size = animatedBinding:map(function(yOffset)
				return UDim2.new(1, 0, 0, yOffset)
			end),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}),
		Title = React.createElement(StyledTextLabel, {
			text = joined.titleText,
			fontStyle = titleFont,
			colorStyle = titleTextColor,
			textXAlignment = Enum.TextXAlignment.Left,
			size = UDim2.new(1, 0, 0, yOffset),
			layoutOrder = 2,
		}),
		MediaGallery = React.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 0, state.Y),
			BackgroundTransparency = 1,
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ScrollBarImageTransparency = 1,
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.X,
			Selectable = false,
			LayoutOrder = 3,
			[React.Change.AbsoluteSize] = callback,
			[React.Event.SelectionChanged] = callback2,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, gutter),
			}),
			Items = React.createElement(React.Fragment, {}, children),
		}),
	})
end

return MediaGalleryExpandableView