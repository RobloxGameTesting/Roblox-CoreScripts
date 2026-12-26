local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local DialogSize = Foundation.Enums.DialogSize
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local FFlagAccountUpgradeOAuthDialogFitsContent = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthDialogFitsContent)

local function useFitHeights(fitsContent: boolean)
	local overlay = Foundation.Hooks.useOverlay()
	local overlayHeight, setOverlayHeight = React.useBinding(math.huge)
	local headerHeight, setHeaderHeight = React.useBinding(0)
	local contentHeight, setContentHeight = React.useBinding(0)
	React.useEffect(function()
		if not fitsContent or overlay == nil then
			return
		end
		local overlay2 = overlay
		local function updateOverlayHeight() -- 1 equivalent call inferred from this helper
			setOverlayHeight(overlay2.AbsoluteSize.Y)
		end
		updateOverlayHeight() -- inferred equivalent call
		local absoluteSizeChangedConnection = overlay2:GetPropertyChangedSignal("AbsoluteSize")
			:Connect(updateOverlayHeight)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { fitsContent, overlay })

	return {
		overlayHeight = overlayHeight,
		headerHeight = headerHeight,
		setHeaderHeight = setHeaderHeight,
		contentHeight = contentHeight,
		setContentHeight = setContentHeight,
	}
end

local function AccountUpgradeDialog(props)
	local tokens = Foundation.Hooks.useTokens()
	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isFocusable = props.isFocusable,
		isAutoFocusRoot = true,
	})

	local testId = props.testId or "account-upgrade-dialog"
	local fitsContent = FFlagAccountUpgradeOAuthDialogFitsContent and props.fitsContent == true
	local fitHeights = if FFlagAccountUpgradeOAuthDialogFitsContent then useFitHeights(fitsContent) else nil

	local element
	if props.title and fitsContent then
		element = React.createElement(View, {
			tag = "size-full-0 auto-y",
			padding = {
				top = UDim.new(0, tokens.Size.Size_500),
				right = UDim.new(0, tokens.Size.Size_400 + tokens.Size.Size_1000),
			},
			LayoutOrder = 1,
			testId = `{testId}--title`,
		}, {
			Title = React.createElement(Text, {
				Text = props.title,
				tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-left content-emphasis",
			}),
		})
	elseif props.title then
		element = React.createElement(Dialog.Title, { text = props.title })
	end

	if props.subtitle then
		element = React.createElement(View, {
			tag = "col gap-xsmall size-full-0 auto-y",
			LayoutOrder = 1,
			testId = `{testId}--header`,
		}, {
			Title = element,
			Subtitle = React.createElement(Text, {
				Text = props.subtitle,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
				LayoutOrder = 2,
				testId = `{testId}--subtitle`,
			}),
		})
	end

	if props.onCloseActivated then
		local xLarge = tokens.Padding.XLarge
		local size_400 = tokens.Size.Size_400

		element = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y", LayoutOrder = 1 },
			{
				Title = element,
				CloseButtonAnchor = React.createElement("Frame", {
					Size = UDim2.fromScale(1, 0),
					BackgroundTransparency = 1,
					LayoutOrder = -2147483648,
				}, {
					CloseButton = React.createElement(View, {
						tag = "row align-x-center align-y-center anchor-top-right clip",
						Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
						padding = UDim.new(0, tokens.Size.Size_200),
						cornerRadius = UDim.new(0, tokens.Radius.Medium),
						cursor = {
							radius = UDim.new(0, tokens.Radius.Medium),
							offset = tokens.Size.Size_150,
							borderWidth = tokens.Stroke.Thicker,
						},
						onActivated = props.onCloseActivated,
						Position = UDim2.new(1, xLarge - size_400, 0, size_400),
						testId = `{testId}--close-button`,
					}, {
						Icon = React.createElement(Icon, {
							name = IconName.X,
							size = IconSize.Large,
							style = tokens.Color.Content.Emphasis,
						}),
					}),
				}),
			}
		)
	end

	local content

	if fitsContent and fitHeights then
		local setHeaderHeight = fitHeights.setHeaderHeight
		local setContentHeight = fitHeights.setContentHeight
		if element then
			element = React.createElement(View, {
				tag = "col size-full-0 auto-y",
				LayoutOrder = 1,
				onAbsoluteSizeChanged = function(guiObject)
					setHeaderHeight(guiObject.AbsoluteSize.Y)
				end,
			}, { Header = element })
		end

		local size = React.joinBindings({
			fitHeights.overlayHeight,
			fitHeights.headerHeight,
			fitHeights.contentHeight,
		}):map(function(list): UDim2
			local item = list[2]
			local sum = tokens.Padding.XLarge * 3 + item + (if item > 0 then tokens.Gap.XLarge else 0)
			return UDim2.new(1, 0, 0, math.min(math.ceil(list[3]), math.max(0, list[1] - sum)))
		end)

		content = React.createElement(View, {
			tag = "size-full-0 auto-y",
			LayoutOrder = 2,
			testId = `{testId}--content`,
		}, {
			ScrollingFrame = React.createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				Size = size,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
				ScrollBarThickness = tokens.Size.Size_150,
				ScrollBarImageColor3 = tokens.Color.Shift.Shift_400.Color3,
				ScrollBarImageTransparency = tokens.Color.Shift.Shift_400.Transparency,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Selectable = false,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					SortOrder = Enum.SortOrder.LayoutOrder,
					[React.Change.AbsoluteContentSize] = function(p)
						setContentHeight(p.AbsoluteContentSize.Y)
					end,
				}),
				Children = React.createElement(React.Fragment, nil, props.children),
			}),
		})
	else
		content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			props.children
		)
	end

	return React.createElement(Dialog.Root, {
		ref = ref,
		size = DialogSize.Medium,
		disablePortal = false,

		hasBackdrop = props.hasBackdrop,
		onClose = if props.onCloseActivated then nil else props.onClose,
		testId = testId,
	}, {
		Title = element,
		Content = content,
		Actions = props.actions,
	})
end

return AccountUpgradeDialog