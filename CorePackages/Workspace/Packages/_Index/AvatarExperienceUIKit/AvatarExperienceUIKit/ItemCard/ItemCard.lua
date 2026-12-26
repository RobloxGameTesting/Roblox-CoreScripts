local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local UIBlox = require(parent.UIBlox)
local useSelectionCursor = UIBlox.App.SelectionImage.useSelectionCursor
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local BackgroundLayers = require(AvatarExperienceUIKit.BackgroundLayers.BackgroundLayers)
local ItemCardBackgroundsWrapper = require(script.Parent.ItemCardBackgroundsWrapper)

local forwardRef = React.forwardRef(function(props, ref)
	local selectionImageObject = useSelectionCursor(CursorKind.RoundedRect)
	local tokens = useTokens()
	local createElement = React.createElement

	local props2 = {
		Selectable = props.Selectable,
		SelectionImageObject = selectionImageObject,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		[React.Event.Activated] = if props.isDisabled then nil else props.onActivated,
		ref = ref,
		Size = props.Size,
		AutomaticSize = props.AutomaticSize,
		LayoutOrder = props.LayoutOrder,
		SelectionGroup = true,
		[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged,
		[React.Tag] = props.tag,
	}
	local children

	if props.backgroundLayers ~= nil and #props.backgroundLayers > 0 then
		children = {
			BackgroundsWrapper = React.createElement(ItemCardBackgroundsWrapper, {
				backgroundLayers = props.backgroundLayers,
				imageScaleType = props.imageScaleType,
				headerSlot = props.headerSlot,
				footerSlot = props.footerSlot,
			}),
			SelectedBorder = if props.showSelectionBorderWithBackground
				then React.createElement(View, {
					tag = "size-full stroke-standard stroke-system-contrast radius-medium",
					testId = "card-selection-stroke",
					ZIndex = 2,
				})
				else nil,
		}
	else
		children = {
			ItemCardListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, tokens.Gap.Small),
			}),
			ItemCardHeaderSlot = props.headerSlot,
			ItemCardFooterSlot = props.footerSlot,
		}
	end

	return createElement("TextButton", props2, children)
end)

return forwardRef