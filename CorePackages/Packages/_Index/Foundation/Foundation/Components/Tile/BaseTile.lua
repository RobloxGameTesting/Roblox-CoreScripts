local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BaseTileContent = require(script.Parent.BaseTileContent)
local BaseTileMedia = require(script.Parent.BaseTileMedia)
local BaseTileMediaClipping = require(Foundation.Enums.BaseTileMediaClipping)
local TileAspectRatio = require(Foundation.Enums.TileAspectRatio)
local Types = require(Foundation.Components.Types)
local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local joinBindables = require(Foundation.Utility.joinBindables)
local mapBindable = require(Foundation.Utility.mapBindable)
local useCursor = require(Foundation.Providers.Cursor.useCursor)
local useGuiControlState = require(Foundation.Utility.Control.useGuiControlState)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withDefaults = require(Foundation.Utility.withDefaults)

local function isHeightBounded(udim: UDim2): boolean -- 3 equivalent calls inferred from this helper
	return udim.Y.Scale ~= 0 or udim.Y.Offset ~= 0
end

local v = {
	mediaAspectRatio = TileAspectRatio.Ratio16x9,
	mediaClippingStyle = BaseTileMediaClipping.Default,
	isContained = false,
	testId = "--foundation-base-tile",
}

local function BaseTile(p, p2)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local result2 = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.Medium),
			offset = tokens.Size.Size_200,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })
	local selectionImageObject = useCursor(result2)
	local size = result.Size or UDim2.fromOffset(250 * tokens.Config.UI.Scale, 0)
	local automaticSize = mapBindable(size, function(udim: UDim2)
		if isHeightBounded(udim) then -- inferred equivalent call
			return Enum.AutomaticSize.None
		end
		return Enum.AutomaticSize.Y
	end)

	local v2 = typeof(size) ~= "UDim2" or isHeightBounded(size) -- inferred equivalent call

	local ref = React.useRef(nil)
	if v2 and ref.current == nil then
		local binding, setTileHeight = React.createBinding(0)
		local binding2, setContentHeight = React.createBinding(0)
		ref.current = {
			tileHeight = binding,
			setTileHeight = setTileHeight,
			contentHeight = binding2,
			setContentHeight = setContentHeight,
		}
	end

	local onAbsoluteSizeChanged = result.onAbsoluteSizeChanged
	local result3 = React.useMemo(function()
		local current = ref.current
		if not v2 or current == nil then
			return nil
		end
		return {
			mediaMaxHeight = joinBindables({
				size = size,
				tileHeight = current.tileHeight,
				contentHeight = current.contentHeight,
			}, function(data): number?
				if isHeightBounded(data.size) then -- inferred equivalent call
					return math.max(data.tileHeight - data.contentHeight, 0)
				end
				return nil
			end),
			onTileAbsoluteSizeChanged = function(guiObject)
				current.setTileHeight(guiObject.AbsoluteSize.Y)
				if onAbsoluteSizeChanged ~= nil then
					onAbsoluteSizeChanged(guiObject)
				end
			end,
			onContentAbsoluteSizeChanged = function(guiObject)
				current.setContentHeight(guiObject.AbsoluteSize.Y)
			end,
		}
	end, { size, v2, onAbsoluteSizeChanged })

	local onActivated = result.onActivated
	local onSecondaryActivated = result.onSecondaryActivated
	local onStateChanged = result.onStateChanged
	local flag = onActivated ~= nil or onSecondaryActivated ~= nil
	local isSizeConstrained = result.minSize ~= nil or result.maxSize ~= nil

	local flag2 = onStateChanged ~= nil
	local containedBackgroundStyle
	if result.isContained then
		containedBackgroundStyle = result.containedBackgroundStyle or tokens.Color.Shift.Shift_200
	end

	local guiControlState = useGuiControlState(if flag2 then p2 else nil, onStateChanged)

	local v3 = flag or flag2
	local props = {
		AnchorPoint = result.AnchorPoint,
		AutomaticSize = automaticSize,
		BackgroundColor3 = if containedBackgroundStyle ~= nil
			then mapBindable(containedBackgroundStyle, function(p)
				return p.Color3
			end)
			else nil,

		BackgroundTransparency = if containedBackgroundStyle ~= nil
			then mapBindable(containedBackgroundStyle, function(p)
				return p.Transparency
			end)
			else 1,

		BorderSizePixel = 0,
		LayoutOrder = result.LayoutOrder,
		Position = result.Position,
		Size = size,
		Visible = result.Visible,
		ZIndex = result.ZIndex,
		ref = if flag2 then guiControlState else p2,
		[React.Change.AbsoluteSize] =
			if result3 ~= nil then result3.onTileAbsoluteSizeChanged else onAbsoluteSizeChanged,

		[React.Change.AbsolutePosition] = result.onAbsolutePositionChanged,
		[React.Tag] = getTestIdTag(result.testId),
	}

	if v3 then
		props.Active = flag
		props.AutoButtonColor = false
		props.Selectable = flag
		props.SelectionImageObject = selectionImageObject
		props.Text = ""
		props[React.Event.Activated] = onActivated
		props[React.Event.SecondaryActivated] = onSecondaryActivated
	end

	return React.createElement(v3 and "TextButton" or "Frame", props, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, tokens.Radius.Medium),
		}),
		SizeConstraint = if isSizeConstrained
			then React.createElement("UISizeConstraint", {
				MinSize = result.minSize,
				MaxSize = result.maxSize,
			})
			else nil,

		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Media = React.createElement(BaseTileMedia, {
			content = result.mediaContent,
			clippingStyle = result.mediaClippingStyle,
			aspectRatio = result.mediaAspectRatio,
			backgroundStyle = result.mediaBackgroundStyle or tokens.Color.Shift.Shift_200,
			isSizeConstrained = isSizeConstrained,
			isContained = result.isContained,
			tileSize = size,
			maxHeight = if result3 ~= nil then result3.mediaMaxHeight else nil,
			LayoutOrder = 1,
			testId = `{result.testId}--media`,
		}),
		Content = React.createElement(BaseTileContent, {
			title = result.title,
			metadata = result.metadata,
			contentAction = result.contentAction,
			footer = result.footer,
			isContained = result.isContained,
			onAbsoluteSizeChanged = if result3 ~= nil then result3.onContentAbsoluteSizeChanged else nil,
			LayoutOrder = 2,
			testId = result.testId,
		}),
	})
end

return React.memo(React.forwardRef(BaseTile))