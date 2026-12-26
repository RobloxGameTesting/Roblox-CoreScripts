local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local DisplayBackground = require(parent.EditProfileBackground).DisplayBackground

local AvatarExperienceInspectAndBuy = require(parent.AvatarExperienceInspectAndBuy)
local BuyActionBar = AvatarExperienceInspectAndBuy.Components.BuyActionBar
local Dash = require(parent.Dash)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav
local FFlagProfileInspectAvatarBuyAll = require(ProfilePlatform.Flags.FFlagProfileInspectAvatarBuyAll)
local FFlagProfileInspectAvatarBackground = require(ProfilePlatform.Flags.FFlagProfileInspectAvatarBackground)
local FFlagProfileInspectAvatarSpin = require(parent.SharedFlags).FFlagProfileInspectAvatarSpin
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn

local View = Foundation.View
local Image = Foundation.Image
local Text = Foundation.Text
local IconButton = Foundation.IconButton
local Divider = Foundation.Divider
local Skeleton = Foundation.Skeleton
local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens

local useLocalization = require(parent.Localization).Hooks.useLocalization

local Types = require(ProfilePlatform.Common.Types)
local ItemDisplayHelpers = require(script.Parent.ItemDisplayHelpers)
local InspectAvatarUtils = require(script.Parent.InspectAvatarUtils)
local CatalogItemRowCardContainer = require(script.Parent.CatalogItemRowCardContainer)

local SpinnableAvatarViewportContainer = if FFlagProfileInspectAvatarSpin
	then require(script.Parent.SpinnableAvatarViewport.SpinnableAvatarViewportContainer)
	else nil

local Types2 = require(script.Parent.SlideIn.Types)
local Types3 = require(script.Parent.SpinnableAvatarViewport.Types)

local isItemPurchasable = InspectAvatarUtils.isItemPurchasable

local function InspectAvatarSheet(props)
	local onBuyItem = if FFlagProfileInspectAvatarSpin then props.onBuyItem else nil
	local localization = useLocalization({
		title = { "Feature.Profile.Header.InspectAndBuy", username = props.username },
		buyHeader = {
			"Feature.Profile.Header.InspectAndBuy.BuySection",
			numberOfSelectedItems = props.purchaseSummary.count,
			totalNumberOfItems = #props.displayItems,
		},
		buyItems = "Feature.Catalog.Label.BuyItems",
		buyWholeLook = "Feature.Profile.Header.BuyWholeLook",
		bundle = "Feature.Catalog.Label.Bundle",
	})

	local priceStatusLocalized = useLocalization(ItemDisplayHelpers.PRICE_STATUS_LOCALIZATION_KEYS)

	local xLarge = if FFlagProfileInspectAvatarBackground then useTokens().Padding.XLarge else nil

	local localization2 = useLocalization(ItemDisplayHelpers.ASSET_TYPE_LOCALIZATION_KEYS)
	local localization3 = useLocalization(ItemDisplayHelpers.BUNDLE_TYPE_LOCALIZATION_KEYS)

	local localizedStrings = React.useMemo(function()
		return {
			bundle = localization.bundle,
			bundleParts = nil,
			assetTypeNames = Dash.join(localization2, localization3),
		}
	end, { localization.bundle, localization2, localization3 })

	local children = {}
	for index, asset in props.displayItems do
		local id = asset.id
		children[`item_{id}`] = React.createElement(CatalogItemRowCardContainer, {
			asset = asset,
			index = index,
			isChecked = props.selectedItems[id] == true,
			isPurchasable = isItemPurchasable(asset),
			rowHeight = 72,
			localizedStrings = localizedStrings,
			priceStatusLocalized = priceStatusLocalized,
			onToggleItem = props.onToggleItem,
			openItemDetails = if FFlagProfileInspectAvatarSpin
				then props.openRowItem or props.openItemDetails
				else props.openItemDetails,
		})
	end

	local handler = if FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav
		then React.useMemo(function()
			return InputHandlers.onRelease(function(object)
				object:cancel()
				props.onClose()
			end)
		end, { props.onClose })
		else nil

	local scrim = React.createElement("TextButton", {
		Size = UDim2.new(1, -props.cardWidth, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Selectable = if FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav then false else nil,
		[React.Event.Activated] = props.onDismiss,
	})
	local createElement = React.createElement
	local props2 = {
		tag = "col position-top-right anchor-top-right margin-bottom-small padding-x-xlarge bg-surface-0",
		Size = UDim2.new(0, props.cardWidth, 1, 0),
	}
	local statusBarSpacer
	if props.topOffset > 0 then
		statusBarSpacer = React.createElement(View, {
			tag = "bg-surface-0",
			Size = UDim2.new(1, 0, 0, props.topOffset),
			LayoutOrder = 0,
		})
	end

	local avatarViewport = React.createElement(View, {
		Size = UDim2.new(1, 0, 0, props.avatarViewportHeight),
		LayoutOrder = 1,
	}, {
		BackgroundClipper = if FFlagProfileInspectAvatarBackground and props.avatarBackgroundImage ~= nil
			then React.createElement(View, {
				ClipsDescendants = true,
				Size = UDim2.new(1, xLarge * 2, 1, 0),
				Position = UDim2.new(0, -xLarge, 0, 0),
				ZIndex = 1,
			}, {
				BackgroundImage = React.createElement(Image, {
					Size = UDim2.fromScale(1.35, 1.35),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Image = props.avatarBackgroundImage,
					ScaleType = Enum.ScaleType.Crop,
				}),
			})
			else nil,

		Background = if FFlagProfileInspectAvatarSpin and onBuyItem
			then React.createElement(SpinnableAvatarViewportContainer, {
				height = props.avatarViewportHeight,
				userId = tonumber(props.profileId),
				userThumbnail = props.avatarThumbnail,
				displayItems = props.displayItems,
				onBuyItem = onBuyItem,
				openItemDetails = props.openItemDetails,
				controllerRef = props.spinControllerRef,
				onSpinStarted = props.onSpinStarted,
				onCalloutsShown = props.onCalloutsShown,
			})
			else React.createElement(DisplayBackground, {
				height = props.avatarViewportHeight,
				userId = tonumber(props.profileId),
				userThumbnail = props.avatarThumbnail,
			}),
		TopBar = React.createElement(View, {
			tag = {
				["row align-y-center"] = FFlagProfileInspectAvatarBackground,
				["row align-y-center size-full-0 auto-y padding-small"] = not FFlagProfileInspectAvatarBackground,
			},
			Size = if FFlagProfileInspectAvatarBackground then UDim2.new(1, 0, 0, 56) else nil,
			Position = if FFlagProfileInspectAvatarBackground then UDim2.new(0, 10 - xLarge, 0, 0) else nil,

			ZIndex = if FFlagProfileInspectAvatarSpin then 3 else 2,
		}, {
			BackButtonCircle = if FFlagProfileInspectAvatarBackground
				then React.createElement(View, {
					tag = "radius-circle bg-over-media-0",

					Size = UDim2.fromOffset(36, 36),
				}, {
					BackButton = React.createElement(IconButton, {
						icon = IconName.ChevronLargeLeft,
						size = IconSize.Small,
						variant = ButtonVariant.Utility,
						onActivated = props.onClose,
						isCircular = true,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}),
				})
				else nil,

			BackButton = if not FFlagProfileInspectAvatarBackground
				then React.createElement(IconButton, {
					icon = IconName.ChevronLargeLeft,
					size = IconSize.Medium,
					variant = ButtonVariant.Utility,
					onActivated = props.onClose,
					isCircular = true,
				})
				else nil,
		}),
	})

	local title = React.createElement(Text, {
		tag = "size-full-0 auto-y padding-y-small text-heading-small text-align-x-left",
		Text = localization.title,
		LayoutOrder = 2,
	})
	local reactCreateElement = React.createElement
	local props3 = {
		tag = "fill size-full-0",
		LayoutOrder = 3,
	}
	local createElement2 = React.createElement
	local props4 = {
		Size = UDim2.fromScale(1, 1),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 0,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}
	local itemList
	if not props.isLoading then
		itemList = React.createElement(
			View,
			{ tag = "col gap-large size-full-0 auto-y padding-bottom-large padding-top-medium" },
			children
		)
	end
	local loadingShimmer

	if props.isLoading then
		local createElement3 = React.createElement

		local props5 = { tag = "col size-full-0 auto-y" }

		local children2 = {}
		for i = 1, 4 do
			children2[`Shimmer{i}`] = React.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, 72),
				LayoutOrder = i,
			})
		end

		loadingShimmer = createElement3(View, props5, children2)
	else
		loadingShimmer = nil
	end

	local children2 = {
		ItemList = itemList,
		LoadingShimmer = loadingShimmer,
	}
	local children3 = {
		ScrollContent = createElement2("ScrollingFrame", props4, children2),
	}
	local children4 = {
		StatusBarSpacer = statusBarSpacer,
		AvatarViewport = avatarViewport,
		Title = title,
		ScrollWrapper = reactCreateElement(View, props3, children3),

		FooterDivider = React.createElement(Divider, {
			Size = UDim2.new(1, 0, 0, 1),
			LayoutOrder = 4,
		}),
		Footer = React.createElement(
			View,
			{ tag = "size-full-2500 bg-surface-0", LayoutOrder = 5 },
			{
				ActionBar = React.createElement(BuyActionBar, {
					priceLabel = {
						leftLabel = localization.buyHeader,
						priceInRobux = tostring(props.purchaseSummary.totalPrice),
					},
					purchaseButtonProps = {
						purchaseButtonText =
							if FFlagProfileInspectAvatarBuyAll then localization.buyWholeLook else localization.buyItems,
						onPurchase = props.onBuyAll,
						isDisabled = props.isLoading or props.purchaseSummary.count == 0,
						variant = ButtonVariant.Emphasis,
					},
				}),
			}
		),
	}

	local children5 = {
		Scrim = scrim,
		Sheet = createElement(View, props2, children4),
	}

	local slideIn = props.slideIn
	if FFlagProfileInspectAvatarSlideIn and slideIn and onBuyItem then
		local title2 = React.createElement(Text, {
			tag = "size-full-0 auto-y padding-y-small text-heading-small text-align-x-left",
			Text = localization.title,
			LayoutOrder = 2,
		})
		local createElement3 = React.createElement
		local props5 = {
			tag = "fill size-full-0",
			LayoutOrder = 3,
		}
		local createElement4 = React.createElement
		local props6 = {
			tag = "size-full",
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(1, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				scrollBarVisibility = ScrollBarVisibility.None,
			},
		}
		local itemList2
		if not props.isLoading then
			itemList2 = React.createElement(
				View,
				{ tag = "col gap-large size-full-0 auto-y padding-bottom-large padding-top-medium" },
				children
			)
		end
		local loadingShimmer2

		if props.isLoading then
			local createElement5 = React.createElement

			local props7 = { tag = "col size-full-0 auto-y" }

			local children6 = {}
			for i = 1, 4 do
				children6[`Shimmer{i}`] = React.createElement(Skeleton, {
					Size = UDim2.new(1, 0, 0, 72),
					LayoutOrder = i,
				})
			end

			loadingShimmer2 = createElement5(View, props7, children6)
		else
			loadingShimmer2 = nil
		end

		local children6 = {
			ItemList = itemList2,
			LoadingShimmer = loadingShimmer2,
		}
		local children7 = {
			ScrollContent = createElement4(ScrollView, props6, children6),
		}
		local v = {
			Title = title2,
			ScrollWrapper = createElement3(View, props5, children7),

			FooterDivider = React.createElement(Divider, {
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = 4,
			}),
			Footer = React.createElement(
				View,
				{ tag = "size-full-2500 bg-surface-0", LayoutOrder = 5 },
				{
					ActionBar = React.createElement(BuyActionBar, {
						priceLabel = {
							leftLabel = localization.buyHeader,
							priceInRobux = tostring(props.purchaseSummary.totalPrice),
						},
						purchaseButtonProps = {
							purchaseButtonText = if FFlagProfileInspectAvatarBuyAll
								then localization.buyWholeLook
								else localization.buyItems,
							onPurchase = props.onBuyAll,
							isDisabled = props.isLoading or props.purchaseSummary.count == 0,
							variant = ButtonVariant.Emphasis,
						},
					}),
				}
			),
		}

		children5 = {
			Scrim = children5.Scrim,
			SlideInRoot = React.createElement(View, {
				tag = "size-full",
				ZIndex = 2,

				ref = slideIn.rootRef,
			}, {
				Hero = React.createElement(View, {
					Position = slideIn.heroPosition,
					Size = slideIn.heroSize,
					ZIndex = 1,
				}, {
					Spin = React.createElement(SpinnableAvatarViewportContainer, {
						height = props.avatarViewportHeight,
						userId = tonumber(props.profileId),
						userThumbnail = props.avatarThumbnail,
						displayItems = props.displayItems,
						onBuyItem = onBuyItem,
						openItemDetails = props.openItemDetails,
						scene = slideIn.scene,
						isClosing = slideIn.isClosing,
						controllerRef = props.spinControllerRef,
						onSpinStarted = props.onSpinStarted,
						onCalloutsShown = props.onCalloutsShown,
					}),

					BackButtonCircle = React.createElement(View, {
						tag = "radius-circle bg-over-media-0",
						Size = UDim2.fromOffset(36, 36),
						Position = UDim2.fromOffset(12, 12),
						ZIndex = 3,

						Visible = not slideIn.isClosing,
					}, {
						BackButton = React.createElement(IconButton, {
							testId = "InspectAvatarHeroBackButton",
							icon = IconName.ChevronLargeLeft,
							size = IconSize.Small,
							variant = ButtonVariant.Utility,
							onActivated = props.onClose,
							isCircular = true,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
						}),
					}),
				}),
				Panel = React.createElement(
					View,
					{
						tag = "col padding-x-xlarge radius-large bg-surface-0",
						Position = slideIn.panelPosition,
						Size = slideIn.panelSize,
						ZIndex = 2,
					},
					Dash.join({
						Handle = React.createElement("Frame", {
							Size = UDim2.new(1, 0, 0, 20),
							BackgroundTransparency = 1,
							Active = true,
							LayoutOrder = 1,
							[React.Event.InputBegan] = slideIn.onHandleInputBegan,
						}, {
							Grabber = React.createElement(View, {
								tag = "position-center-center anchor-center-center radius-circle bg-shift-400",
								Size = UDim2.fromOffset(36, 4),
							}),
						}),
					}, v)
				),
			}),
		}
	end

	if FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav then
		return React.createElement(AppFocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			isAutoFocusRoot = true,
			isIsolated = true,
			customEventHandlers = {
				[FocusNavigationEventNameEnum.NavigateBack] = { handler = handler },
			},
		}, children5)
	end

	return React.createElement(View, { Size = UDim2.fromScale(1, 1) }, children5)
end

return InspectAvatarSheet