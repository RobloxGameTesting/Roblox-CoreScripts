local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local ScrollView = Foundation.ScrollView

local ItemGrid = require(InExperienceShop.Components.ItemGrid)
local ItemRow = require(InExperienceShop.Components.ItemRow)
local FFlagShopRobuxTermsDisclosure = require(InExperienceShop.Flags.FFlagShopRobuxTermsDisclosure)

local RobuxTermsDisclosure =
	if FFlagShopRobuxTermsDisclosure then require(InExperienceShop.Components.RobuxTermsDisclosure) else nil

local isSubjectToDesktopPolicies = require(parent.SharedFlags).isSubjectToDesktopPolicies
local Analytics = require(InExperienceShop.Analytics)
local shopPageType = if Analytics then Analytics.Constants.ShopPageType else nil
local useShopImpressionsDetector = require(InExperienceShop.Hooks.useShopImpressionsDetector)

local Types = require(InExperienceShop.Types)

local function CategoryPageView(props)
	local showRobuxTermsDisclosure = props.showRobuxTermsDisclosure == true
	local isMobile = not isSubjectToDesktopPolicies()

	local shopImpressionsDetector = useShopImpressionsDetector({
		pageType = if shopPageType then shopPageType.Category else "",
		isPageActive = true,
		externalScrollSignal = nil,
	})

	local onCanvasPositionChanged = React.useCallback(function(_)
		shopImpressionsDetector.onLayoutChange()
	end, { shopImpressionsDetector.onLayoutChange })

	return React.createElement(View, {
		tag = "fill size-full-0",
		testId = "CategoryPageView",
		LayoutOrder = props.LayoutOrder,
	}, {
		Scroll = React.createElement(ScrollView, {
			Size = UDim2.fromScale(1, 1),
			onCanvasPositionChanged = onCanvasPositionChanged,
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,

				CanvasSize = UDim2.fromScale(1, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				scrollBarVisibility = Foundation.Enums.Visibility.None,
			},
		}, {
			Content = React.createElement(View, {
				tag = showRobuxTermsDisclosure
					and "col gap-medium size-full-0 auto-y padding-x-xlarge padding-bottom-xlarge"
					or "size-full-0 auto-y padding-x-xlarge padding-bottom-xlarge padding-top-medium",

				ref = shopImpressionsDetector.gridRef,
				onAbsoluteSizeChanged = function(_)
					shopImpressionsDetector.onLayoutChange()
				end,
			}, {
				Disclosure = if showRobuxTermsDisclosure and RobuxTermsDisclosure
					then React.createElement(RobuxTermsDisclosure, { isMobile = isMobile, LayoutOrder = 1 })
					else nil,

				Grid = React.createElement(ItemGrid, {
					LayoutOrder = if showRobuxTermsDisclosure then 2 else nil,
					items = props.items,
					itemsPerRow = props.itemsPerRow,
					sectionId = props.sectionId,
					onItemActivated = props.onItemActivated,
					renderTile = props.renderTile,
					isFeaturedDoubleWidthRobux = props.isFeaturedDoubleWidthRobux,
					gap = "gap-large",
					onGridLayoutChange = shopImpressionsDetector.onLayoutChange,
				}),
			}),
		}),
		ImpressionsDetector = shopImpressionsDetector.impressionsDetector,
	})
end

return CategoryPageView