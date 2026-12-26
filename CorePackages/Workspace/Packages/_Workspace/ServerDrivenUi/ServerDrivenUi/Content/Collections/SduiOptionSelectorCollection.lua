local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local SduiPlaceholderWrapper = require(parent.SduiSharedContent).SduiPlaceholderWrapper
local FFlagSduiOptionSelectorFeed = require(parent.SharedFlags).FFlagSduiOptionSelectorFeed
local useOptionSelectorRow = require(script.Parent.useOptionSelectorRow)

local function SduiOptionSelectorCollection(props)
	local tokens = useTokens()
	local paddingBetweenOptionSelectorAndCollection = props.paddingBetweenOptionSelectorAndCollection
		or tokens.Size.Size_400

	local v = if FFlagSduiOptionSelectorFeed then Cryo.Dictionary.join(props, { layoutOrder = Cryo.None }) else props

	local optionSelector, isPlaceholder = useOptionSelectorRow(v)

	local real = React.useMemo(
		function()
			local extraLocalProps = props.collectionComponent.props and props.collectionComponent.props.extraLocalProps
				or {}

			return React.cloneElement(props.collectionComponent, {
				extraLocalProps = Cryo.Dictionary.join(extraLocalProps, {
					index = props.index,
					scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = props.verticalScrollingFrameRef,
					selectionOrderBase = props.selectionOrderBase,
					startRow = props.startRow,
					numUpdatesToDelayImpressions = props.numUpdatesToDelayImpressions,
					appCompositionEnabled = props.appCompositionEnabled,
				}),
			})
		end,
		{
			props.collectionComponent,
			props.index,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			props.selectionOrderBase,
			props.startRow,
			props.numUpdatesToDelayImpressions,
			props.appCompositionEnabled,
		}
	)

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromScale(1, 0),
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, paddingBetweenOptionSelectorAndCollection),
		}),
		OptionSelector = optionSelector,
		Collection = React.createElement(SduiPlaceholderWrapper, {
			isPlaceholder = isPlaceholder,
			layoutOrder = 2,
			transitionDurationSeconds = props.placeholderTransitionDurationSeconds,
			mountRealDuringPlaceholder = false,
			real = real,
			placeholder = props.placeholderCollectionComponent,
		}),
	})
end

return React.memo(SduiOptionSelectorCollection)