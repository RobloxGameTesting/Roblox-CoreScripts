local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local core = parent5.Core
local parent6 = parent5.Parent

local Cryo = require(parent6.Cryo)
local React = require(parent6.React)

local ReactUtils = require(parent6.ReactUtils)
local useDebouncedState = ReactUtils.useDebouncedState

local useStyle = require(core.Style.useStyle)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local Images = require(parent4.ImageSet.Images)
local TileOverlay = require(parent3.SplitTile.TileOverlay)
local StyleTypes = require(parent4.Style.StyleTypes)

local udim = UDim.new(0, 8)

local function useIsHoveredState(hoverDelay: number?, onHoverChanged)
	local debouncedState, v = useDebouncedState(false, hoverDelay)

	React.useLayoutEffect(function()
		if onHoverChanged ~= nil then
			onHoverChanged(debouncedState)
		end
	end, { onHoverChanged, debouncedState })

	return debouncedState, v
end

local function VerticalTile(p)
	local style = useStyle()
	local theme = style.Theme
	local joined = Cryo.Dictionary.join({
		hasBackground = true,
		hasOutline = true,
		isHoverEnabled = true,
		isOverlayVisible = true,
		isActive = true,
		backgroundColor = {
			Color = theme.BackgroundUIDefault.Color,
			Transparency = theme.BackgroundUIDefault.Transparency,
		},
		border = {
			BorderColor = {
				Color = theme.Divider.Color,
				Transparency = theme.Divider.Transparency,
			},
			CornerRadius = udim,
			Width = 1,
		},
		dropShadow = {
			Position = UDim2.new(0.5, 0, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 10, 1, 12),
			ImageColor = {
				Color = theme.DropShadow.Color,
				Transparency = theme.DropShadow.Transparency,
			},
			ImageAssetName = "component_assets/dropshadow_24_6",
			SliceCenter = Rect.new(18, 18, 18, 18),
		},
	}, p)
	local hasBackground = joined.hasBackground
	local isHoverEnabled = joined.isHoverEnabled
	local isHoveredState, fn = useIsHoveredState(joined.hoverDelay, joined.onHoverChanged)
	local callback = React.useCallback(function(flag: boolean)
		return function()
			fn(flag)
		end
	end, {})
	local v = isHoveredState and isHoverEnabled
	local color = if hasBackground then joined.backgroundColor.Color else nil
	local transparency = if hasBackground then joined.backgroundColor.Transparency else 1
	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		UISizeConstraint = if joined.minTileSize
			then React.createElement("UISizeConstraint", { MinSize = joined.minTileSize })
			else nil,

		TileContent = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = color,
			BackgroundTransparency = transparency,
			[React.Event.MouseEnter] = if isHoverEnabled then callback(true) else nil,
			[React.Event.MouseLeave] = if isHoverEnabled then callback(false) else nil,
			ClipsDescendants = false,
			ZIndex = 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = joined.border.CornerRadius }),
			Panel = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.Name,
				}),

				Content1 = if joined.renderTopContent then joined.renderTopContent(v) else nil,
				Content2 = if joined.renderBottomContent then joined.renderBottomContent(v) else nil,
			}),

			FooterRow = if joined.renderFooterRow then joined.renderFooterRow(v) else nil,
			Overlay = React.createElement(TileOverlay, {
				reservedBottomHeight = joined.reservedBottomHeight,
				isVisible = joined.isOverlayVisible,
				isActive = joined.isActive,
				onActivated = joined.onActivated,
				zIndex = 3,
			}),
		}),
		BorderFrame = if joined.hasOutline
			then React.createElement("Frame", {
				Size = UDim2.new(1, -2 * joined.border.Width, 1, -2 * joined.border.Width),
				AnchorPoint = if hasBackground then Vector2.new(0.5, 0.5) else nil,
				Position = if hasBackground
					then UDim2.fromScale(0.5, 0.5)
					else UDim2.fromOffset(joined.border.Width, joined.border.Width),
				BackgroundTransparency = 1,
				SizeConstraint = if not hasBackground then Enum.SizeConstraint.RelativeXX else nil,
				ZIndex = 4,
			}, {
				UIStroke = React.createElement("UIStroke", {
					Color = joined.border.BorderColor.Color,
					Transparency = joined.border.BorderColor.Transparency,
					Thickness = joined.border.Width,
				}),
				UICorner = React.createElement("UICorner", {
					CornerRadius = joined.border.CornerRadius,
				}),
			})
			else nil,

		HoverShadow = if v and hasBackground
			then React.createElement(ImageSetComponent.Label, {
				ZIndex = 0,
				Position = joined.dropShadow.Position,
				AnchorPoint = joined.dropShadow.AnchorPoint,
				BackgroundTransparency = 1,
				Size = joined.dropShadow.Size,
				Image = Images[joined.dropShadow.ImageAssetName],
				ImageColor3 = joined.dropShadow.ImageColor.Color,
				ImageTransparency = joined.dropShadow.ImageColor.Transparency,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = joined.dropShadow.SliceCenter,
			})
			else nil,
	})
end

return VerticalTile