local DiscoveryAvailability = script:FindFirstAncestor("DiscoveryAvailability")
local parent = DiscoveryAvailability.Parent
local AppBlox = require(parent.AppBlox)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local CollectionViews = require(parent.CollectionViews)
local UIBlox = require(parent.UIBlox)
local LuauPolyfill = require(parent.LuauPolyfill)
local NotificationModalsManager = require(parent.NotificationModalsManager)
local usePageSideMargin = CollectionViews.usePageSideMargin

local Banner = AppBlox.Banner
local View = Foundation.View
local Enums = Foundation.Enums
local useTokens = Foundation.Hooks.useTokens

local function ClientCacheFallbackBanner(p)
	local tokens = useTokens()
	local localization = useLocalization({
		errorTitle = "Feature.Home.ClientCacheFallbackBanner.Label.Error",
		errorMessage = "Feature.Home.ClientCacheFallbackBanner.Label.RefreshPageToLoadContents",
		refreshButton = "Feature.Home.ClientCacheFallbackBanner.Action.Refresh",
		errorRefreshingToastTitle = "Feature.Home.ClientCacheFallbackBanner.Label.ErrorRefreshingToastTitle",
	})

	local ref = React.useRef(nil)

	local pageSideMargin = usePageSideMargin(ref.current)

	local breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)

	local isLoading, setIsLoading = React.useState(false)

	local onActivated = React.useCallback(function()
		setIsLoading(true)
		local result = p.onRefreshButtonClick()

		result:andThen(function(_)
			setIsLoading(false)
		end)
			:catch(function(_)
				setIsLoading(false)
				NotificationModalsManager.SetUIBloxToast({
					iconImage = UIBlox.App.ImageSet.Images["icons/status/alert"],
					toastTitle = localization.errorRefreshingToastTitle,
					sequenceNumber = DateTime.now().UnixTimestamp,
				})
			end)
	end, { p.onRefreshButtonClick, localization.errorRefreshingToastTitle })

	return React.createElement(View, {
		position = p.Position,
		[React.Change.AbsoluteSize] = p[React.Change.AbsoluteSize],
		ref = ref,
		tag = "size-full-0 auto-y",
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, pageSideMargin),
			PaddingRight = UDim.new(0, pageSideMargin),
			PaddingTop = UDim.new(0, tokens.Padding.Large),
			PaddingBottom = UDim.new(0, if breakpointXOrSmaller then 0 else tokens.Padding.Large),
		}),
		BannerContent = React.createElement(Banner, {
			icon = Enums.IconName.CircleX,
			iconVariant = Enums.IconVariant.Filled,
			iconStyle = tokens.Color.System.Alert,
			title = localization.errorTitle,
			body = localization.errorMessage,
			buttons = {
				{
					text = localization.refreshButton,
					isLoading = isLoading,
					onActivated = onActivated,
				},
			},
		}),
	})
end

return ClientCacheFallbackBanner