local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Responsive = require(parent.Responsive)
local Localization = require(parent.Localization)

local useLocalization = Localization.Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local Constants = AvatarExperienceCommon.Constants
local SharedFlags = require(parent.SharedFlags)
local FFlagStackedBottomNavMarketplaceCTA = SharedFlags.FFlagStackedBottomNavMarketplaceCTA
local FFlagAXFixBottomNavCTAHeight = SharedFlags.FFlagAXFixBottomNavCTAHeight
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane
local Constants2 = require(parent.AppSystemBar).Constants
local useNavBarSize = require(parent.AppNavBar).useNavBarSize
local splitPaneStore = if FFlagEnableSplitPane then require(parent.SplitPane).SplitPaneStore else nil
local useSignalState = if FFlagEnableSplitPane then require(parent.SignalsReact).useSignalState else nil

local function selectDeviceOrientation(p)
	return p.DeviceOrientation
end

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = Foundation.Hooks.useTokens()

	local navBarSize =
		if FFlagStackedBottomNavMarketplaceCTA and not FFlagAXFixBottomNavCTAHeight then useNavBarSize() else nil

	local signalState =
		if FFlagEnableSplitPane then useSignalState(splitPaneStore.getStore().getIsBreakpointEnabled) else false

	local signalState2 =
		if FFlagEnableSplitPane then useSignalState(splitPaneStore.getStore().getSupportWidthFraction) else nil

	local result = useSelector(selectDeviceOrientation)

	local v = if FFlagEnableSplitPane and signalState then Responsive.Keys.Landscape else result

	local isPortrait = v == Responsive.Keys.Portrait

	local localization = useLocalization({
		checkoutItemSingular = "Feature.Catalog.Action.CheckoutSingular",
		checkoutItemPlural = { "Feature.Catalog.Action.CheckoutPlural", count = props.itemCount },
		checkoutButtonFtuxTooltip = "Feature.Catalog.Label.Checkout.CheckoutButtonFtuxTooltip",
	})

	local ref2 = React.useRef(nil)

	local udim = React.useMemo(function(): UDim2
		if isPortrait then
			return UDim2.fromScale(1, 0)
		elseif FFlagEnableSplitPane then
			local xScale = if signalState then signalState2 else Constants.LANDSCAPE_SCENE_WIDTH_PERCENTAGE
			return UDim2.fromScale(xScale, 0)
		end
		return UDim2.fromScale(Constants.LANDSCAPE_SCENE_WIDTH_PERCENTAGE, 0)
	end, { isPortrait, signalState, signalState2 })

	local udim_2 = React.useMemo(function(): UDim2
		if isPortrait then
			return UDim2.fromScale(0, 1)
		elseif FFlagEnableSplitPane then
			local xScale
			if signalState then
				xScale = 1 - signalState2
			else
				xScale = Constants.LANDSCAPE_UI_WIDTH_PERCENTAGE
			end
			return UDim2.fromScale(xScale, 1)
		end
		return UDim2.fromScale(Constants.LANDSCAPE_UI_WIDTH_PERCENTAGE, 1)
	end, { isPortrait, signalState, signalState2 })

	local position = if FFlagStackedBottomNavMarketplaceCTA
		then React.useMemo(function()
			if props.footerVisibilityBinding then
				return (props.footerVisibilityBinding:map(function(value)
					if FFlagAXFixBottomNavCTAHeight then
						local clamped = math.max(0, Constants2.BOTTOM_BAR_SIZE * value - 8)
						return udim_2 + UDim2.new(0, 0, 0, -clamped)
					end
					return udim_2 + UDim2.new(0, 0, 0, -(navBarSize - 8) * value)
				end))
			end
			return udim_2
		end, { udim_2, props.footerVisibilityBinding, navBarSize })
		else udim_2

	return React.createElement(Foundation.View, {
		tag = "row items-center gap-medium auto-y padding-y-large padding-x-xlarge bg-surface-0 anchor-bottom-left",
		testId = FFlagEnableSplitPane and "CheckoutActionBar" or nil,
		ref = ref,
		Visible = props.Visible,
		Size = udim,
		Position = position,
		ZIndex = 3,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
	}, {
		ActionButton = React.createElement(Foundation.Button, {
			text = if props.itemCount <= 1 then localization.checkoutItemSingular else localization.checkoutItemPlural,
			onActivated = props.onCheckoutButtonActivated,
			variant = Foundation.Enums.ButtonVariant.Emphasis,
			size = Foundation.Enums.ButtonSize.Medium,
			fillBehavior = Foundation.Enums.FillBehavior.Fill,
			LayoutOrder = 1,
			ref = ref2,
		}),
		ActionButtonPopover = React.createElement(
			Foundation.Popover.Root,
			{ isOpen = props.showCheckoutButtonTooltip },
			{
				Anchor = React.createElement(Foundation.Popover.Anchor, { anchorRef = ref2 }),
				Content = React.createElement(Foundation.Popover.Content, {
					align = Foundation.Enums.PopoverAlign.Center,
					side = Foundation.Enums.PopoverSide.Top,
					radius = Foundation.Enums.Radius.Medium,
					backgroundStyle = tokens.Color.System.Contrast,
				}, {
					PopCoverContent = React.createElement(
						Foundation.View,
						{ tag = "col gap-xsmall padding-y-small padding-x-medium auto-xy" },
						{
							CategoryButtonTooltipTitle = React.createElement(Foundation.Text, {
								Text = localization.checkoutButtonFtuxTooltip,
								tag = "auto-xy text-title-medium text-truncate-end content-inverse-emphasis",
							}, {
								TooltipOverlayButton = React.createElement("TextButton", {
									Transparency = 1,
									[React.Event.Activated] = props.onTooltipButtonActivated,
									Size = UDim2.fromScale(1, 1),
								}),
							}),
						}
					),
				}),
			}
		),
		ClearButton = React.createElement(Foundation.Button, {
			icon = "trash-can",
			onActivated = props.onClearButtonActivated,
			variant = Foundation.Enums.ButtonVariant.Standard,
			size = Foundation.Enums.ButtonSize.Medium,
			LayoutOrder = 2,
		}),
	})
end)

return React.memo(forwardRef)