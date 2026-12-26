local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)
local tutils = require(parent.tutils)

local useNavigation = require(parent.Navigation).useNavigation
local useMultiItemShoppingFtux = require(AvatarExperienceCatalog.Hooks.useMultiItemShoppingFtux)
local CheckoutActionBar = require(AvatarExperienceCatalog.Components.Checkout.CheckoutActionBar)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local clearTryOns = require(parent.AvatarExperienceRodux).Actions.ClearTryOns

local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local defineFastInt = game:DefineFastInt("AXCheckoutButtonTooltipFtuxDelay", 500)
local defineFastInt2 = game:DefineFastInt("AXCheckoutButtonTooltipExpireTime", 5000)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local FFlagStackedBottomNavMarketplaceCTA = require(parent.SharedFlags).FFlagStackedBottomNavMarketplaceCTA

local function selectTryOnItems(p)
	return p.AvatarExperience.AvatarScene.OutfitTryOn.TryOnItems
end

local function useCheckoutActionBarProps(data, ref)
	local navigation = useNavigation()
	local dispatch = useDispatch()

	local multiItemShoppingFtux = useMultiItemShoppingFtux()
	local avatarRoute = useAvatarRoute()
	local name = avatarRoute and avatarRoute.opaque and avatarRoute.opaque.name
	local routeName = navigation.state.routeName

	local showCheckoutButtonTooltip, setShowCheckoutButtonTooltip = React.useState(false)

	local ref2 = React.useRef(nil)

	local result = useSelector(selectTryOnItems, tutils.deepEqual)

	local itemCount = tutils.fieldCount(result)

	local onClearButtonActivated = React.useCallback(function()
		if data.onClearButtonActivated then
			data.onClearButtonActivated()
		end

		if multiItemShoppingFtux.shouldShowClearAllItemsPrompt() then
			navigation.navigate(AvatarScreen.ClearAllItemsOnAvatarPrompt, {
				onConfirm = function(flag)
					dispatch(clearTryOns())

					if flag then
						multiItemShoppingFtux.hideClearAllItemsPrompt()
					end
				end,
			})
		else
			dispatch(clearTryOns())
		end
	end, { data.onClearButtonActivated, navigation, multiItemShoppingFtux, dispatch })

	local onCheckoutButtonActivated = React.useCallback(
		function()
			navigation.navigate("Checkout")
			if data.onCheckoutButtonActivated then
				data.onCheckoutButtonActivated()
			end

			multiItemShoppingFtux.setSeenTooltipOnCheckoutButton()
			if ref2.current then
				task.cancel(ref2.current)
			end

			setShowCheckoutButtonTooltip(false)
		end,
		{ data.onCheckoutButtonActivated, setShowCheckoutButtonTooltip, navigation, multiItemShoppingFtux }
	)

	local onTooltipButtonActivated = React.useCallback(function()
		multiItemShoppingFtux.setSeenTooltipOnCheckoutButton()
		if ref2.current then
			task.cancel(ref2.current)
		end

		setShowCheckoutButtonTooltip(false)
	end, {})

	local callback = React.useCallback(function()
		return task.delay(defineFastInt / 1000, function()
			setShowCheckoutButtonTooltip(true)

			task.delay(defineFastInt2 / 1000, function()
				multiItemShoppingFtux.setSeenTooltipOnCheckoutButton()
				setShowCheckoutButtonTooltip(false)
			end)
		end)
	end, { multiItemShoppingFtux })

	React.useEffect(
		function()
			if
				multiItemShoppingFtux.shouldShowTooltipOnCheckoutButton()
				and avatarRoute.isVisible
				and (name == AvatarScreen.Catalog or name == AvatarScreen.CatalogSearch)
				and routeName == name
			then
				ref2.current = callback()
			end
		end,
		{
			multiItemShoppingFtux,
			name,
			routeName,
			avatarRoute,
		}
	)

	React.useEffect(
		function()
			if not data.Visible or routeName ~= name or not avatarRoute.isVisible then
				setShowCheckoutButtonTooltip(false)
			end
		end,
		{ data.Visible, setShowCheckoutButtonTooltip, avatarRoute, routeName, name }
	)

	return {
		onCheckoutButtonActivated = onCheckoutButtonActivated,
		onClearButtonActivated = onClearButtonActivated,
		itemCount = itemCount,
		ref = ref,
		Visible = data.Visible,
		showCheckoutButtonTooltip = showCheckoutButtonTooltip,
		onTooltipButtonActivated = onTooltipButtonActivated,
		onAbsoluteSizeChanged = data.onAbsoluteSizeChanged,
		footerVisibilityBinding = if FFlagStackedBottomNavMarketplaceCTA then data.footerVisibilityBinding else nil,
	}
end

return useCheckoutActionBarProps