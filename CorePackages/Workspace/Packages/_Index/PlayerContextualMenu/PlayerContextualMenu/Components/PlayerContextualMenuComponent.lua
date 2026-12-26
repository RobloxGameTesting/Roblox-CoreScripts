local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Dash = require(parent2.Dash)
local Foundation = require(parent2.Foundation)
local ScrollView = Foundation.ScrollView
local View = Foundation.View
local Style = require(parent2.Style)
local useDesignTokens = Style.useDesignTokens
local UIBlox = require(parent2.UIBlox)
local BaseMenu = UIBlox.App.Menu.BaseMenu
local useCursor = UIBlox.App.SelectionCursor.useCursor

local PlayerContextualMenuHeader = require(script.Parent.PlayerContextualMenuHeader)

local FFlagPlayerContextualMenuFitToViewport = require(parent.Flags.FFlagPlayerContextualMenuFitToViewport)

local function noop() end

local v = { width = UDim.new(1, 0) }

local function getCardLayout(data, data2)
	local v = if data.scaleReference > 0 then data.scaleReference / 100 else 1
	local ratio = data.container / v
	local ratio2 = data.content / v

	local sum = data2.minScrollHeight + data2.cornerRadius * 2
	local v2 = if ratio > 0 then math.max(ratio - data2.viewportMargin * 2, sum) else math.huge

	local isOverflowing = ratio2 > v2
	return {
		isContentMeasured = ratio2 > 0,
		isOverflowing = isOverflowing,
		height = if isOverflowing then v2 else ratio2,

		inset = if isOverflowing then data2.cornerRadius else 0,
	}
end

local function useFitToViewport(viewportMargin: number, cornerRadius: number, minScrollHeight: number)
	local data = React.useMemo(function()
		return {
			viewportMargin = viewportMargin,
			cornerRadius = cornerRadius,
			minScrollHeight = minScrollHeight,
		}
	end, { viewportMargin, cornerRadius, minScrollHeight })

	local state, setState = React.useBinding({
		container = 0,
		content = 0,
		scaleReference = 0,
	})

	local isOverflowing, setIsOverflowing = React.useState(false)

	local callback = React.useCallback(function(p)
		local joined = Dash.join(state:getValue(), p)
		setState(joined)
		setIsOverflowing(getCardLayout(joined, data).isOverflowing)
	end, { state, data })

	local onContainerAbsoluteSizeChanged = React.useCallback(function(guiObject)
		callback({ container = guiObject.AbsoluteSize.Y })
	end, { callback })

	local onContentAbsoluteSizeChanged = React.useCallback(function(guiObject)
		callback({ content = guiObject.AbsoluteSize.Y })
	end, { callback })

	local onScaleReferenceAbsoluteSizeChanged = React.useCallback(function(guiObject)
		callback({ scaleReference = guiObject.AbsoluteSize.Y })
	end, { callback })

	local result = React.useMemo(function()
		return state:map(function(data2)
			return getCardLayout(data2, data)
		end)
	end, { state, data })

	local automaticSize = React.useMemo(function()
		return result:map(function(value)
			return if value.isContentMeasured then Enum.AutomaticSize.None else Enum.AutomaticSize.Y
		end)
	end, { result })

	local scrollViewSize = React.useMemo(function()
		return result:map(function(data)
			return UDim2.new(1, 0, 0, if data.isContentMeasured then data.height - data.inset * 2 else 0)
		end)
	end, { result })

	local inset = React.useMemo(function()
		return result:map(function(value)
			return UDim.new(0, value.inset)
		end)
	end, { result })

	return {
		isOverflowing = isOverflowing,
		automaticSize = automaticSize,
		scrollViewSize = scrollViewSize,
		inset = inset,
		onContainerAbsoluteSizeChanged = onContainerAbsoluteSizeChanged,
		onContentAbsoluteSizeChanged = onContentAbsoluteSizeChanged,
		onScaleReferenceAbsoluteSizeChanged = onScaleReferenceAbsoluteSizeChanged,
	}
end

local function PlayerContextualMenuComponent(player)
	local joined = Dash.join(v, player)
	local selectionImageObject = useCursor()
	local designTokens = useDesignTokens(function(data)
		return {
			overlayBackgroundColor3 = data.Color.Common.Scrim.Color3,
			overlayBackgroundTransparency = data.Color.Common.Scrim.Transparency,
			backgroundColor = data.Color.Surface.Surface_0.Color3,
			backgroundTransparency = data.Color.Surface.Surface_0.Transparency,
			menuCornerRadius = data.Radius.Medium,
			viewportMargin = data.Size.Size_400,
			minScrollHeight = data.Size.Size_1400,
		}
	end)

	local headerHeight, setHeaderHeight = React.useState(0)

	local fitToViewport
	if FFlagPlayerContextualMenuFitToViewport then
		fitToViewport = useFitToViewport(
			designTokens.viewportMargin,
			designTokens.menuCornerRadius,
			designTokens.minScrollHeight
		)
	end

	local renderHeader = React.useCallback(function()
		return React.createElement(
			PlayerContextualMenuHeader,
			Dash.join(joined.headerProps, { onHeaderHeightChanged = setHeaderHeight })
		)
	end, { joined.headerProps })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = designTokens.overlayBackgroundColor3,
		BackgroundTransparency = designTokens.overlayBackgroundTransparency,
		ZIndex = -1,
		[React.Change.AbsoluteSize] = if fitToViewport then fitToViewport.onContainerAbsoluteSizeChanged else nil,
	}, {
		ScaleReference = if fitToViewport
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 100),
				[React.Change.AbsoluteSize] = fitToViewport.onScaleReferenceAbsoluteSizeChanged,
			})
			else nil,

		PositionFrame = React.createElement("TextButton", {
			AutomaticSize = Enum.AutomaticSize.Y,
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutoButtonColor = false,
			BackgroundColor3 = designTokens.backgroundColor,
			BackgroundTransparency = designTokens.backgroundTransparency,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Selectable = #joined.buttonProps == 0,
			SelectionImageObject = selectionImageObject,
			Size = UDim2.new(joined.width, UDim.new(0, 0)),
			Text = "",
			ZIndex = 0,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, designTokens.menuCornerRadius),
			}),
			CardPadding = if fitToViewport
				then React.createElement("UIPadding", {
					PaddingTop = fitToViewport.inset,
					PaddingBottom = fitToViewport.inset,
				})
				else nil,

			BaseMenu = if fitToViewport
				then nil
				else React.createElement(BaseMenu, {
					topElementRounded = false,
					buttonProps = joined.buttonProps,
					width = joined.width,
					enableTokenOverride = true,
					renderHeader = renderHeader,
					headerHeight = headerHeight,
				}),

			CardScrollView = if fitToViewport
				then React.createElement(
					ScrollView,
					{
						AutomaticSize = fitToViewport.automaticSize,
						Size = fitToViewport.scrollViewSize,
						scroll = {
							AutomaticSize = fitToViewport.automaticSize,
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							CanvasSize = UDim2.new(),
							ScrollingDirection = Enum.ScrollingDirection.Y,
						},
						selection = { Selectable = false },
					},
					{
						Content = React.createElement(View, {
							tag = "col size-full-0 auto-y",
							onAbsoluteSizeChanged = fitToViewport.onContentAbsoluteSizeChanged,
						}, {
							HeaderFrame = React.createElement(
								View,
								{ LayoutOrder = 1, tag = "size-full-0 auto-y" },
								{
									Header = React.createElement(
										PlayerContextualMenuHeader,
										Dash.join(joined.headerProps, {
											onHeaderHeightChanged = noop,
										})
									),
								}
							),
							BaseMenu = React.createElement(BaseMenu, {
								topElementRounded = false,

								bottomElementRounded = not fitToViewport.isOverflowing,
								buttonProps = joined.buttonProps,
								width = joined.width,
								enableTokenOverride = true,
								layoutOrder = 2,
							}),
						}),
					}
				)
				else nil,
		}),
	})
end

return PlayerContextualMenuComponent