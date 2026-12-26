local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local CollectionViews = require(parent.CollectionViews)
local useCollectionLayout = CollectionViews.useCollectionLayout
local maybeForceDarkTheme = CollectionViews.maybeForceDarkTheme

local SduiCoreSystem = require(parent.SduiCoreSystem)

local FFlagLuaAppCompositionAlways = require(parent.SharedFlags).FFlagLuaAppCompositionAlways

local function MuralArtImage(props)
	local tokens = useTokens()
	return React.createElement("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		Image = props.image,
		ScaleType = Enum.ScaleType.Crop,
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_0.Transparency,
		ZIndex = -1,
	}, {
		UICorner = if props.cornerRadius > 0
			then React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			})
			else nil,
	})
end

local function SduiMuralSection(props)
	local appCompositionEnabled = FFlagLuaAppCompositionAlways
		or props.appCompositionEnabled
		or props.sduiContext.appCompositionEnabled
	local collectionLayout = useCollectionLayout()
	local hasStart = props.contentTag ~= nil and string.find(props.contentTag, "padding", 1, true) ~= nil
	local margin = if props.fullBleed and appCompositionEnabled then collectionLayout.margin else 0
	local cornerRadius = props.cornerRadius or 0
	local state, setState = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, {})

	local content = React.useMemo(
		function()
			if not props.content then
				return nil
			end
			return React.cloneElement(props.content, {
				extraLocalProps = {
					appCompositionEnabled = appCompositionEnabled,
					scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = props.verticalScrollingFrameRef,
					startRow = props.startRow,
					numUpdatesToDelayImpressions = props.numUpdatesToDelayImpressions,
					index = props.index,
					selectionOrderBase = props.selectionOrderBase,
					pageSideMargin = props.pageSideMargin,
				},
			})
		end,
		{
			props.content,
			appCompositionEnabled,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			props.startRow,
			props.numUpdatesToDelayImpressions,
			props.index,
			props.selectionOrderBase,
			props.pageSideMargin,
		}
	)

	local children = {
		Art = if props.backgroundMuralUrl
			then React.createElement(View, {
				Position = UDim2.new(0, -margin, 0, 0),
				Size = state:map(function(value: number)
					return UDim2.new(1, 2 * margin, 0, math.ceil(value))
				end),
				ZIndex = -1,
				testId = "--sdui-mural-section-art",
			}, {
				Image = React.createElement(MuralArtImage, {
					image = props.backgroundMuralUrl,
					cornerRadius = cornerRadius,
				}),
			})
			else nil,

		Content = React.createElement(View, {
			tag = {
				["col size-full-0 auto-y"] = true,
				["padding-y-xxlarge"] = props.backgroundMuralUrl ~= nil and not hasStart,
				[props.contentTag or ""] = props.contentTag ~= nil,
			},
			testId = "--sdui-mural-section-content",
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, { Content = content }),
	}

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
		testId = props.testId or "--sdui-mural-section",
	}, {
		Section = maybeForceDarkTheme(
			React.createElement(React.Fragment, nil, children),
			props.colorMode == "Dark"
		),
	})
end

return React.memo(SduiMuralSection)