local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local tutils = require(parent.tutils)
local Cryo = require(parent.Cryo)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local getTryOnItemReducerKey = AvatarExperienceCommon.Utils.getTryOnItemReducerKey
local Constants = AvatarExperienceCommon.Constants

local CheckoutRowItemCard = require(AvatarExperienceCatalog.Components.Checkout.CheckoutRowItemCard)
local CheckoutErrorBanner = require(AvatarExperienceCatalog.Components.Checkout.CheckoutErrorBanner)
local useTimedOptionsFtux = require(AvatarExperienceCatalog.Hooks.useTimedOptionsFtux)

local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option

local function filterCartItems(cartItems, callback)
	local children = {}
	local layoutOrder = 0
	for _, cartItem in cartItems do
		if callback(cartItem) then
			layoutOrder += 1
			children[`{getTryOnItemReducerKey(cartItem.itemId, cartItem.itemType)}`] = React.createElement(
				CheckoutRowItemCard,
				Cryo.Dictionary.join(cartItem, { LayoutOrder = layoutOrder })
			)
		end
	end
	return children
end

local function CheckoutPageBody(props)
	local tokens = if FFlagAXDurables2Option then useTokens() else nil
	local localization = useLocalization({
		makeupTitle = "Feature.Catalog.Label.Makeup",
		makeupCartDescriptionText = "Feature.Catalog.Label.MakeupCartDescriptionText",
		rentalFtuxText = FFlagAXDurables2Option and "Feature.Catalog.Title.RentalFtuxText" or nil,
	})

	local state, onActivated
	if FFlagAXDurables2Option then
		local setState
		local timedOptionsFtux = useTimedOptionsFtux()

		state, setState = React.useState(timedOptionsFtux.shouldShow2OptionToolTipInCheckoutPage())

		onActivated = React.useCallback(function()
			timedOptionsFtux.hide2OptionToolTipInCheckoutPage()
			setState(false)
		end, { timedOptionsFtux })
	end

	local children = React.useMemo(function()
		return filterCartItems(props.cartItems, function(p)
			return Constants.MAKEUP_LOOK_ASSET_TYPES[p.itemSubType] ~= nil
		end)
	end, { props.cartItems })

	local children2 = React.useMemo(function()
		return filterCartItems(props.cartItems, function(p)
			return not Constants.MAKEUP_LOOK_ASSET_TYPES[p.itemSubType]
		end)
	end, { props.cartItems })

	local flag = tutils.fieldCount(children) > 0
	local flag2 = tutils.fieldCount(children2) > 0
	local result = React.useMemo(function(): boolean
		for _, cartItem in props.cartItems do
			if cartItem.timedOptions and (not cartItem.isOwned or cartItem.expirationTime ~= nil) then
				return true
			end
		end
		return false
	end, { props.cartItems })

	return React.createElement(Foundation.View, {
		tag = FFlagAXMISWithBlackbird and "col auto-y" or "col",
		Size = if FFlagAXMISWithBlackbird then UDim2.fromScale(1, 0) else UDim2.fromScale(1, 1),
	}, {
		CheckoutErrorBannerView = if props.erroredItemCount and props.erroredItemCount > 0
			then React.createElement(Foundation.View, {
				tag = "auto-xy padding-x-xxlarge padding-y-medium",
				Size = UDim2.fromScale(1, 0),
				LayoutOrder = 1,
			}, {
				CheckoutErrorBanner = React.createElement(CheckoutErrorBanner, {
					erroredItemCount = props.erroredItemCount,
				}),
			})
			else nil,

		Tooltip2OptionBanner = if FFlagAXDurables2Option and state and result
			then React.createElement(Foundation.View, {
				tag = "size-full-0 auto-y padding-x-xxlarge",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, -tokens.Size.Size_1800),
			}, {
				Banner = React.createElement(
					Foundation.View,
					{
						tag = "row align-y-center gap-medium size-full-0 auto-y padding-left-xlarge padding-right-xsmall padding-y-xsmall radius-medium bg-surface-300",
					},
					{
						Description = React.createElement(Foundation.Text, {
							tag = "fill auto-y text-caption-large text-align-x-left text-truncate-end content-emphasis",
							Text = localization.rentalFtuxText,
							LayoutOrder = 1,
						}),
						DismissIcon = React.createElement(Foundation.IconButton, {
							icon = "icons/navigation/close",
							size = Foundation.Enums.IconSize.Small,
							onActivated = onActivated,
							LayoutOrder = 2,
							testId = "Checkout2OptionFtuxDismiss",
						}),
					}
				),
			})
			else nil,

		AllItemsView = if flag2
			then React.createElement(Foundation.View, {
				tag = "col auto-y gap-medium padding-x-xxlarge padding-y-medium",
				Size = UDim2.fromScale(1, 0),
				LayoutOrder = 2,
			}, children2)
			else nil,

		MakeupText = if flag
			then React.createElement(Foundation.Text, {
				tag = "auto-xy padding-x-xxlarge padding-top-medium text-title-medium content-emphasis",
				Text = localization.makeupTitle .. " (" .. tutils.fieldCount(children) .. "/8)",
				LayoutOrder = 3,
			})
			else nil,

		MakeupDescriptionText = if flag
			then React.createElement(Foundation.Text, {
				tag = "auto-xy padding-x-xxlarge padding-top-xxsmall padding-bottom-medium text-body-small",
				Text = localization.makeupCartDescriptionText,
				LayoutOrder = 4,
			})
			else nil,

		MakeupItemsView = if flag
			then React.createElement(Foundation.View, {
				tag = "col auto-y gap-medium padding-x-xxlarge padding-y-medium",
				Size = UDim2.fromScale(1, 0),
				LayoutOrder = 5,
			}, children)
			else nil,
	})
end

return React.memo(CheckoutPageBody, tutils.deepEqual)