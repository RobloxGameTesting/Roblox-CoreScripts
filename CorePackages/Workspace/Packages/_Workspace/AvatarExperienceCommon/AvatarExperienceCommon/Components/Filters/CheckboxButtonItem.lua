local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox
local Text = Foundation.Text
local View = Foundation.View
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local RoactGamepad = require(parent.RoactGamepad)
local Focusable = RoactGamepad.Focusable

local ExpandingFrame = require(script.Parent.ExpandingFrame)
local FFlagAXCatalogSpecialFeaturesFilter = require(parent.AvatarExperienceFlags).FFlagAXCatalogSpecialFeaturesFilter

local function CheckboxButtonItem(props)
	local tokens = useTokens()
	local style = useStyle()
	local onActivated = React.useCallback(function()
		if props.onActivated then
			props.onActivated(props.id)
		end
	end, { props.onActivated, props.id })

	local itemHeight = props.itemHeight or tokens.Size.Size_900

	local ref = React.useRef(nil)

	local state, setState = React.useBinding(itemHeight)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local currentItemHeight = itemHeight
		if guiObject then
			currentItemHeight += guiObject.AbsoluteSize.Y
		end
		if not props.hideDivider then
			currentItemHeight += FFlagAXCatalogSpecialFeaturesFilter and 1 or tokens.Size.Size_50
		end
		setState(currentItemHeight)
		if props.onHeightChanged then
			props.onHeightChanged(currentItemHeight)
		end
	end, { itemHeight, props.hideDivider, setState, props.onHeightChanged })

	React.useEffect(function()
		onAbsoluteSizeChanged(ref.current)
	end, {})

	local isSelected = props.expandedView and props.isSelected == true
	local divider
	if FFlagAXCatalogSpecialFeaturesFilter and not props.hideDivider then
		divider = React.createElement("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Line = React.createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 0),
				Size = UDim2.new(1, -24, 1, 0),
				BackgroundColor3 = tokens.Color.Stroke.Emphasis.Color3,
				BackgroundTransparency = tokens.Color.Stroke.Emphasis.Transparency,
				BorderSizePixel = 0,
			}),
		})
	end

	return React.createElement("Frame", {
		Size = state:map(function(yOffset)
			return UDim2.new(1, 0, 0, yOffset)
		end),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		ref = props.frameRef,
		NextSelectionLeft = props.NextSelectionLeft,
		NextSelectionRight = props.NextSelectionRight,
		NextSelectionUp = props.NextSelectionUp,
		NextSelectionDown = props.NextSelectionDown,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),
		Contents = React.createElement(View, {
			Size = if FFlagAXCatalogSpecialFeaturesFilter then UDim2.new(1, 0, 0, itemHeight) else nil,
			tag = FFlagAXCatalogSpecialFeaturesFilter and "row items-center"
				or "size-full row items-center padding-left-large padding-y-medium padding-right-none",

			padding = if FFlagAXCatalogSpecialFeaturesFilter
				then {
					left = UDim.new(0, 24),
					top = UDim.new(0, 12),
					bottom = UDim.new(0, 12),
					right = UDim.new(0, 12),
				}
				else nil,
			LayoutOrder = 1,

			ref = props.defaultChildRef,
			NextSelectionDown = if isSelected then ref else nil,
			SelectionImageObject = props.SelectionImageObject,
		}, {
			ClickableTextArea = React.createElement("TextButton", {
				Size = if FFlagAXCatalogSpecialFeaturesFilter
					then UDim2.new(1, -24, 1, 0)
					else UDim2.new(1, -tokens.Size.Size_400 - tokens.Size.Size_400, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				Active = not props.isDisabled,
				[React.Event.Activated] = if not props.isDisabled then onActivated else nil,
				LayoutOrder = 1,
			}, {
				CustomViewFrame = props.customView and React.createElement(View, {
					Size = UDim2.new(1, 0, 1, 0),
					tag = "gui-object-defaults",
					LayoutOrder = 1,
				}, { CustomView = props.customView }),
				TitleText = props.text
					and not props.customView
					and (if FFlagAXCatalogSpecialFeaturesFilter then React.createElement(StyledTextLabel, {
						size = UDim2.new(1, 0, 1, 0),
						colorStyle = if props.isSelected then style.Theme.TextEmphasis else style.Theme.TextDefault,
						fontStyle = style.Font.Header2,
						text = props.text,
						layoutOrder = 1,
						textXAlignment = Enum.TextXAlignment.Left,
					}) else React.createElement(Text, {
						Size = UDim2.new(1, 0, 1, 0),
						Text = props.text,
						LayoutOrder = 1,
						tag = "text-title-medium content-default text-align-x-left auto-y",
					})),
			}),
			RightContent = if FFlagAXCatalogSpecialFeaturesFilter
				then React.createElement("Frame", {
					Size = UDim2.fromOffset(tokens.Size.Size_600, tokens.Size.Size_600),
					BackgroundTransparency = 1,
					LayoutOrder = 3,
				}, {
					UIScale = React.createElement("UIScale", {
						Scale = 24 / tokens.Size.Size_600,
					}),
					Checkbox = React.createElement(Focusable[Checkbox], {
						label = "",
						isChecked = props.isSelected,
						isDisabled = props.isDisabled,
						onActivated = onActivated,
						size = InputSize.Medium,
					}),
				})
				else React.createElement(Focusable[Checkbox], {
					label = "",
					isChecked = props.isSelected,
					isDisabled = props.isDisabled,
					onActivated = onActivated,
					size = InputSize.Medium,
					LayoutOrder = 3,
				}),
		}),
		ExpandingFrame = props.expandedView and React.createElement(Focusable[ExpandingFrame], {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, props.expandedViewHeight or 0),
			isExpanded = props.isSelected == true,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			ref = ref,
			NextSelectionUp = props.defaultChildRef,
		}, { ExpandedView = props.expandedView }),

		Divider = divider,
	})
end

return React.forwardRef(function(p, frameRef)
	return React.createElement(
		CheckboxButtonItem,
		Cryo.Dictionary.join(p, { frameRef = frameRef })
	)
end)