local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")

local parent = AvatarExperienceSearch.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local RoactGamepad = require(parent.RoactGamepad)
local useDesignTokens = require(parent.Style).useDesignTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization
local wasLastInputGamepad = require(parent.RoactUtils).wasLastInputGamepad
local AXCommon = require(parent.AXCommon)

local FlexLayout = require(AvatarExperienceSearch.Components.FlexLayout)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local useStyle = UIBlox.Core.Style.useStyle
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local Focusable = RoactGamepad.Focusable

local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local defineFastFlag = game:DefineFastFlag("AXFixConditionalUseRefSearchBar", false)
local FFlagAXEnableInventorySearch = require(parent.AvatarExperienceFlags).FFlagAXEnableInventorySearch

local smalls = {
	clear = Images["icons/actions/edit/clear_small"],
	search = Images["icons/common/search_small"],
}

local options = {
	cancelButtonText = "Feature.Catalog.Action.Cancel",
	placeholder = "Feature.Catalog.Search.Placeholder",
}

local function mapTokens(data)
	return {
		borderRadius = data.Radius.Medium,
		cancelButtonPadding = data.Size.Size_200,
		defaultHeight = data.Size.Size_1000,
		font = data.Typography.BodyLarge.Font,
		iconAndTextInputMargin = data.Size.Size_400,
		iconOffsetX = data.Size.Size_300,
		iconSize = data.Size.Size_400,
		inputAndCancelButtonMargin = data.Size.Size_200,
		inputBackgroundColor = data.Color.Surface.Surface_100.Color3,
		textIconColor = data.Color.Content.Emphasis.Color3,
		textIconTransparency = data.Color.Content.Emphasis.Transparency,
		textSize = data.Typography.BodyLarge.FontSize,
	}
end

local function SearchBar(props, p)
	local localization = useLocalization(options)
	local designTokens = useDesignTokens(mapTokens)
	local theme = if FFlagAXEnableInventorySearch then useStyle().Theme else nil

	local uiDefault
	if FFlagAXEnableInventorySearch and theme and props.useTopBarInputBackground then
		uiDefault = theme.UIDefault
	end

	local selectionImageObject = useSelectionCursor(CursorKind.InputFields)
	local selectionImageObject2 = useSelectionCursor(CursorKind.RoundedRect)
	local selectionImageObject3 = useSelectionCursor(CursorKind.RoundedRectNoInset)

	local state, setState = React.useState(props.text and props.text ~= "")
	local v = if AXRecentlyViewedSearchItemsIXPTest.isEnabled() or defineFastFlag then p else p or React.useRef(nil)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)

	local height = props.height or designTokens.defaultHeight
	local placeholder = props.placeholder or localization.placeholder

	local xOffset = designTokens.iconSize + 2 * designTokens.iconOffsetX
	local xOffset2 = -xOffset + (if state then -xOffset else 0)
	local xOffset3 = -(designTokens.iconSize + designTokens.iconOffsetX)

	React.useEffect(function()
		if
			props.autofocus
			and (not defineFastFlag or v)
			and v.current
			and not ref3.current
			and not wasLastInputGamepad()
		then
			ref3.current = true
			v.current:CaptureFocus()
		end
	end, { props.autofocus })

	local function fn()
		if (not defineFastFlag or v) and v.current then
			if props.onClear then
				props.onClear(v.current.Text or "")
			end
			v.current.Text = ""

			v.current:CaptureFocus()
		end
	end

	local function fn2(guiObject)
		if props.onChange then
			props.onChange(guiObject.Text or "")
		end

		setState(guiObject.Text ~= "")
	end

	local function fn3(p)
		if props.onFocus then
			props.onFocus(p)
		end
	end

	local function fn4(guiObject, flag, _)
		if flag and props.onSubmit then
			props.onSubmit(guiObject.Text or "")
		end
	end

	local function fn5(guiObject)
		if props.onSubmit then
			props.onSubmit(guiObject.Text or "")
		end
	end

	return React.createElement(FlexLayout, {
		margin = designTokens.inputAndCancelButtonMargin,
		flexSlot = React.createElement("Frame", {
			BackgroundColor3 = if FFlagAXEnableInventorySearch and uiDefault
				then uiDefault.Color
				else designTokens.inputBackgroundColor,
			BackgroundTransparency = if FFlagAXEnableInventorySearch and uiDefault then uiDefault.Transparency else 0,
			BorderSizePixel = 0,

			Size = UDim2.new(1, 0, 0, height),
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, designTokens.borderRadius),
			}),
			SearchIcon = React.createElement(ImageSetLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Image = smalls.search,
				ImageColor3 = designTokens.textIconColor,
				ImageTransparency = designTokens.textIconTransparency,
				Position = UDim2.new(0, designTokens.iconOffsetX, 0.5, 0),
				Size = UDim2.fromOffset(designTokens.iconSize, designTokens.iconSize),
			}),
			SearchBox = React.createElement(Focusable.TextBox, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				ClipsDescendants = true,
				FontFace = normalizeFontFace(designTokens.font),
				OverlayNativeInput = true,
				PlaceholderColor3 = designTokens.textIconColor,
				PlaceholderText = placeholder,
				Position = UDim2.new(0, xOffset, 0.5, 0),
				ReturnKeyType = Enum.ReturnKeyType.Search,
				RichText = false,
				Size = UDim2.new(1, xOffset2, 1, 0),
				Text = props.text or "",
				TextColor3 = designTokens.textIconColor,
				TextInputType = Enum.TextInputType.NoSuggestions,
				TextSize = designTokens.textSize,
				TextTransparency = designTokens.textIconTransparency,
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				[React.Change.Text] = fn2,
				[React.Event.Focused] = fn3,
				[React.Event.FocusLost] = fn4,
				[React.Event.ReturnPressedFromOnScreenKeyboard] = fn5,
				[React.Tag] = "data-testid=AvatarExperienceSearch_SearchBar_TextBox",
				ref = v,
				SelectionImageObject = selectionImageObject,
				NextSelectionDown = props.nextSelectionDown,
				NextSelectionUp = props.nextSelectionUp,
				NextSelectionRight = if state then ref elseif props.showCancelButton then ref2 else nil,
			}),

			ClearSearchButton = state and React.createElement(Focusable[ImageSetButton], {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Image = smalls.clear,
				ImageColor3 = designTokens.textIconColor,
				ImageTransparency = designTokens.textIconTransparency,
				Position = UDim2.new(1, xOffset3, 0.5, 0),
				Size = UDim2.fromOffset(designTokens.iconSize, designTokens.iconSize),
				[React.Event.Activated] = fn,
				[React.Tag] = "data-testid=AvatarExperienceSearch_SearchBar_ClearButton",
				SelectionImageObject = selectionImageObject2,
				NextSelectionDown = props.nextSelectionDown,
				NextSelectionUp = props.nextSelectionUp,
				NextSelectionLeft = v,
				NextSelectionRight = if props.showCancelButton then ref2 else nil,
			}),
		}),
		rigidSlot = if props.showCancelButton
			then React.createElement(Focusable.TextButton, {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = normalizeFontFace(designTokens.font),
				Size = UDim2.new(0, 0, 0, height),
				Text = localization.cancelButtonText,
				TextColor3 = designTokens.textIconColor,
				TextSize = designTokens.textSize,
				TextTransparency = designTokens.textIconTransparency,
				TextXAlignment = Enum.TextXAlignment.Center,
				[React.Event.Activated] = props.onCancel,
				[React.Tag] = "data-testid=AvatarExperienceSearch_SearchBar_CancelButton",
				SelectionImageObject = selectionImageObject3,
				NextSelectionDown = props.nextSelectionDown,
				NextSelectionUp = props.nextSelectionUp,
				NextSelectionLeft = if state then ref else v,
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingRight = UDim.new(0, designTokens.cancelButtonPadding),
					PaddingLeft = UDim.new(0, designTokens.cancelButtonPadding),
				}),
			})
			else nil,
	})
end

return React.forwardRef(SearchBar)