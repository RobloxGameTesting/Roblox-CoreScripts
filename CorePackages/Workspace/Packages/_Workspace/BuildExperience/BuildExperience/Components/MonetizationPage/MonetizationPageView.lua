local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local OverflowMenuPageShell = require(BuildExperience.Components.BuildPillMenu.OverflowMenuPageShell)
local ChatActions = require(BuildExperience.Components.Chat.ChatActions)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildExperienceMonetizationMultiKind = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationMultiKind)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceDeveloperProductContext = require(BuildExperience.Flags.FFlagBuildExperienceDeveloperProductContext)
local FFlagBuildExperienceMonetizationPageFixes = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationPageFixes)

local Badge = Foundation.Badge
local Button = Foundation.Button
local Dialog = Foundation.Dialog
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Image = Foundation.Image
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local TextArea = Foundation.TextArea
local TextInput = Foundation.TextInput
local Toggle = Foundation.Toggle
local View = Foundation.View
local Menu = Foundation.Menu
local Skeleton = Foundation.Skeleton

local BadgeShape = Foundation.Enums.BadgeShape
local BadgeSize = Foundation.Enums.BadgeSize
local BadgeVariant = Foundation.Enums.BadgeVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Radius = Foundation.Enums.Radius
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens

local assetId =
	if FFlagBuildExperienceMonetizationNativeUI then FoundationCloudAssets.Assets["pictograms/robux"].assetId else nil

local udim = UDim2.new(1 / 3, -8, 0, 0)

local function ProductActionsMenu(props)
	local isOpen, setIsOpen = React.useState(false)
	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
	end, {})
	local localization = useLocalization({ archive = LocalizationStrings.ARCHIVE_GAME_ARCHIVE })
	local items = React.useMemo(function()
		return {
			{
				id = "edit",
				text = props.editLabel,
				icon = IconName.Pencil,
				isDisabled = props.isDisabled,
			},
			{ id = "archive", text = localization.archive, icon = IconName.TrashCan, isDisabled = true },
		}
	end, { localization.archive, props.editLabel, props.isDisabled })
	return React.createElement(Menu, {
		align = Foundation.Enums.PopoverAlign.End,
		isOpen = isOpen,
		items = items,
		onActivated = function(kind: string)
			onPressedOutside()
			if kind == "edit" and not props.isDisabled then
				props.onEdit()
			end
		end,
		onPressedOutside = onPressedOutside,
		side = Foundation.Enums.PopoverSide.Bottom,
		testId = "monetization-product-actions-menu",
	}, {
		Trigger = React.createElement(IconButton, {
			icon = IconName.ThreeDotsHorizontal,
			isCircular = true,
			isDisabled = props.isDisabled,
			onActivated = function()
				setIsOpen(not isOpen)
			end,
			size = InputSize.Medium,
			testId = "monetization-product-actions",
			variant = ButtonVariant.Utility,
		}),
	})
end

local function ProductCard(props)
	local product = props.product
	local tokens = useTokens()
	local image = product.image or (if FFlagBuildExperienceMonetizationNativeUI then assetId else nil)
	local identity = product.identity or product.id

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		selection = { Selectable = true },
		Size = if props.tileWidth ~= nil then UDim2.new(0, props.tileWidth, 0, 0) else udim,
		stateLayer = { affordance = StateLayerAffordance.None },
		tag = "col auto-y radius-medium",
		testId = `monetization-product-{identity}`,
	}, {
		Media = React.createElement(
			View,
			{
				LayoutOrder = 1,
				Size = if props.tileWidth ~= nil
					then UDim2.fromOffset(props.tileWidth, props.tileWidth)
					elseif FFlagBuildExperienceMonetizationNativeUI and not FFlagBuildExperienceMonetizationMultiKind
					then UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_2800)
					elseif FFlagBuildExperienceMonetizationMultiKind then UDim2.fromScale(1, 0)
					else UDim2.new(1, 0, 0, 109),
				aspectRatio = 1,
				tag = props.tileWidth ~= nil and "radius-medium clip bg-shift-200"
					or "radius-medium clip bg-surface-200",
			},
			{
				SaleStatus = if product.saleStatus ~= nil and (FFlagBuildExperienceMonetizationMultiKind or not FFlagBuildExperienceMonetizationNativeUI or product.isForSale == true)
					then React.createElement(Badge, {
						Position = UDim2.fromOffset(tokens.Gap.Small, tokens.Gap.Small),
						shape = BadgeShape.Pill,
						size = BadgeSize.Small,
						text = product.saleStatus,
						testId = `monetization-product-sale-status-{identity}`,
						variant = BadgeVariant.OverMedia,
						ZIndex = 2,
					})
					else nil,

				Image = if image ~= nil
					then React.createElement(Image, {
						Image = image,
						imageStyle = if FFlagBuildExperienceMonetizationNativeUI and product.image == nil
							then tokens.Color.Content.Emphasis
							else nil,

						ScaleType = Enum.ScaleType.Fit,
						tag = FFlagBuildExperienceMonetizationNativeUI and "size-full radius-medium" or "size-full",
						testId = `monetization-product-image-{identity}`,
					})
					else nil,
			}
		),

		Title = React.createElement(Text, {
			LayoutOrder = 2,
			Text = product.name,
			sizeConstraint = if FFlagBuildExperienceMonetizationNativeUI
				then {
					MaxSize = Vector2.new(tokens.Size.Size_2800, tokens.Size.Size_1000 + tokens.Gap.Small),
				}
				else nil,

			tag = {
				["size-full-0 auto-y padding-top-small text-title-medium text-align-x-left text-truncate-end content-emphasis"] = true,
				["text-wrap"] = FFlagBuildExperienceMonetizationNativeUI,
			},
			testId = if FFlagBuildExperienceMonetizationNativeUI then `monetization-product-title-{identity}` else nil,
		}),

		Kind = if FFlagBuildExperienceMonetizationMultiKind and product.kind ~= nil and props.tileWidth == nil
			then React.createElement(Text, {
				LayoutOrder = 3,
				Text = product.kind,
				tag = "size-full-0 auto-y padding-top-xsmall text-body-small text-wrap text-align-x-left content-muted",
				testId = `monetization-product-kind-{identity}`,
			})
			else nil,

		Metadata = React.createElement(View, {
			LayoutOrder = 4,
			sizeConstraint = if FFlagBuildExperienceMonetizationNativeUI
				then { MaxSize = Vector2.new(tokens.Size.Size_2800, math.huge) }
				else nil,

			tag = {
				["row align-y-center gap-xsmall size-full-0 auto-y"] = true,
				["padding-top-xsmall"] = FFlagBuildExperienceMonetizationNativeUI,
			},
		}, {
			Kind = if not FFlagBuildExperienceMonetizationNativeUI and product.kind ~= nil
				then React.createElement(Text, {
					LayoutOrder = 1,
					Text = product.kind,
					tag = "auto-xy text-body-medium content-default",
				})
				else nil,

			PriceIcon = if not FFlagBuildExperienceMonetizationMultiKind or product.showRobuxIcon ~= false
				then React.createElement(Icon, {
					LayoutOrder = 2,
					name = IconName.Robux,
					size = IconSize.Small,
				})
				else nil,

			Price = React.createElement(Text, {
				LayoutOrder = 3,
				Text = product.price,
				tag = FFlagBuildExperienceMonetizationNativeUI
					and "fill auto-y text-body-medium text-wrap text-align-x-left content-default"
					or "auto-xy text-body-medium content-default",
			}),

			Spacer = if not FFlagBuildExperienceMonetizationNativeUI
				then React.createElement(View, {
					LayoutOrder = 4,
					tag = "fill",
				})
				else nil,

			Age = if not FFlagBuildExperienceMonetizationNativeUI and product.age ~= nil
				then React.createElement(Text, {
					LayoutOrder = 5,
					Text = product.age,
					tag = "auto-xy text-body-medium content-default",
				})
				else nil,
		}),
	})
end

local function ProductRow(props)
	local children = {}
	for i = props.startIndex, math.min(props.startIndex + 2, #props.products) do
		local product = props.products[i]
		local identity = product.identity or product.id
		children[identity] = React.createElement(ProductCard, {
			LayoutOrder = i - props.startIndex + 1,
			product = product,
			onActivated = function()
				props.onProductActivated(identity)
			end,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row gap-medium size-full-0 auto-y",
	}, children)
end

local function OptionRow(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-y-center gap-large size-full-0 auto-y padding-x-large padding-y-medium",
	}, {
		Copy = React.createElement(
			View,
			{
				LayoutOrder = 1,
				tag = FFlagBuildExperienceMonetizationNativeUI and "col fill gap-xsmall auto-y"
					or "col fill gap-xxsmall auto-y",
			},
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.title,
					tag = {
						["size-full-0 auto-y text-title-medium text-align-x-left content-emphasis"] = true,
						["text-wrap"] = FFlagBuildExperienceMonetizationNativeUI,
					},
				}),
				Description = React.createElement(Text, {
					LayoutOrder = 2,
					Text = props.description,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
				}),
				Supporting = if props.supportingText ~= nil
					then React.createElement(Text, {
						LayoutOrder = 3,
						Text = props.supportingText,
						tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-muted",
					})
					else nil,
			}
		),

		Toggle = React.createElement(Toggle, {
			LayoutOrder = 2,
			isChecked = props.isChecked,
			isDisabled = props.isDisabled,
			label = "",
			onActivated = props.onActivated,
			size = InputSize.Medium,
			testId = props.testId,
		}),
	})
end

local function OptionsStatusContent(props)
	if props.optionsLoadStatus == "NotReady" then
		return React.createElement(Text, {
			Text = props.labels.loading,
			tag = "size-full-0 auto-y padding-large text-body-medium text-align-x-center content-muted",
			testId = "monetization-options-loading",
		})
	elseif props.optionsLoadStatus == "Failed" then
		return React.createElement(
			View,
			{
				tag = "col align-x-center gap-medium size-full-0 auto-y padding-large",
				testId = "monetization-options-error",
			},
			{
				Message = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.labels.optionsLoadError,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
				}),
				Retry = React.createElement(Button, {
					LayoutOrder = 2,
					onActivated = props.onRetryOptions,
					size = InputSize.Medium,
					text = props.labels.retry,
					variant = ButtonVariant.Standard,
				}),
			}
		)
	end

	return nil
end

local function OptionsContent(props)
	local optionsStatusContent = OptionsStatusContent(props)
	if optionsStatusContent ~= nil then
		return optionsStatusContent
	end

	local supportingText = props.managedPricingSupportingText
	if not supportingText then
		if props.managedPricingState == "Mixed" then
			supportingText = props.labels.mixed
		else
			supportingText = if props.managedPricingState == "Unavailable" then props.labels.unavailable else nil
		end
	end
	local props2 = {
		actions = {
			{
				text = props.labels.agree,
				variant = ButtonVariant.Emphasis,
				onActivated = props.onConfirmManagedPricing,
				isDisabled = false,
				isLoading = props.isOptionsManagedPricingPending,
			},
			{
				text = props.labels.cancel,
				variant = ButtonVariant.Standard,
				onActivated = props.onCancelManagedPricing,
				isDisabled = props.isOptionsManagedPricingPending,
				isLoading = false,
			},
		},
	}

	return React.createElement(
		View,
		{ tag = "col gap-xxlarge size-full-0 auto-y padding-y-medium", testId = "monetization-options" },
		{
			Permission = if not props.canMonetize
				then React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.labels.permissionDenied,
					tag = "size-full-0 auto-y padding-medium text-body-medium text-wrap radius-medium bg-surface-100 content-default",
				})
				else nil,

			Pricing = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col gap-large size-full-0 auto-y" },
				{
					Header = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y" },
						{
							Title = React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.labels.pricingOptions,
								tag = {
									["size-full-0 auto-y text-title-large text-align-x-left content-emphasis"] = true,
									["text-wrap"] = FFlagBuildExperienceMonetizationNativeUI,
								},
							}),
							Description = React.createElement(Text, {
								LayoutOrder = 2,
								Text = props.labels.pricingOptionsDescription,
								tag = {
									["size-full-0 auto-y text-body-small text-align-x-left content-default"] = true,
									["text-wrap"] = FFlagBuildExperienceMonetizationNativeUI,
								},
							}),
						}
					),
					Rows = React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "col size-full-0 auto-y stroke-standard stroke-default radius-large clip",
						},
						{
							ManagedPricing = React.createElement(OptionRow, {
								LayoutOrder = 1,
								description = props.labels.managedPricingDescription,
								isChecked = props.managedPricingState == "AllOn",
								isDisabled = not props.canChangeManagedPricing or props.isOptionsManagedPricingPending,
								onActivated = props.onManagedPricingChanged,
								supportingText = supportingText,
								testId = "monetization-managed-pricing",
								title = props.labels.managedPricing,
							}),
							Error = if props.managedPricingError ~= nil
								then React.createElement(Text, {
									LayoutOrder = 2,
									Text = props.managedPricingError,
									tag = "size-full-0 auto-y padding-x-large padding-bottom-medium text-body-small text-wrap content-alert",
								})
								else nil,
						}
					),
				}
			),

			Shop = React.createElement(
				View,
				{ LayoutOrder = 3, tag = "col gap-large size-full-0 auto-y" },
				{
					Header = React.createElement(Text, {
						LayoutOrder = 1,
						Text = props.labels.shopUI,
						tag = {
							["size-full-0 auto-y text-title-large text-align-x-left content-emphasis"] = true,
							["text-wrap"] = FFlagBuildExperienceMonetizationNativeUI,
						},
					}),
					Rows = React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "col size-full-0 auto-y stroke-standard stroke-default radius-large clip",
						},
						{
							ShopButton = React.createElement(OptionRow, {
								LayoutOrder = 1,
								description = props.labels.shopButtonDescription,
								isChecked = props.shopButtonEnabled,
								isDisabled = not props.canMonetize or props.isShopButtonPending,
								onActivated = props.onShopButtonChanged,
								testId = "monetization-shop-button",
								title = props.labels.shopButton,
							}),
							Error = if props.shopButtonError ~= nil
								then React.createElement(Text, {
									LayoutOrder = 2,
									Text = props.shopButtonError,
									tag = "size-full-0 auto-y padding-x-large padding-bottom-medium text-body-small text-wrap content-alert",
								})
								else nil,
						}
					),
				}
			),

			Acknowledgement = if props.showManagedPricingAcknowledgement
				then React.createElement(Dialog.Root, {
					disablePortal = props.disableDialogPortal == true,
					hasBackdrop = props.disableDialogPortal ~= true,
					size = DialogSize.Small,
				}, {
					Title = React.createElement(Dialog.Title, {
						LayoutOrder = 1,
						text = props.labels.acknowledgementTitle,
					}),
					Content = React.createElement(
						Dialog.Content,
						{ LayoutOrder = 2 },
						{
							Description = React.createElement(Dialog.Text, {
								Text = props.labels.acknowledgementDescription,
							}),
						}
					),
					Actions = React.createElement(Dialog.Actions, props2),
				})
				else nil,
		}
	)
end

local function ProductCarousel(props)
	local tokens = useTokens()
	local size_2800 = tokens.Size.Size_2800

	local children = {}
	for layoutOrder, product in props.products do
		local identity = product.identity or product.id
		children[identity] = React.createElement(ProductCard, {
			LayoutOrder = layoutOrder,
			product = product,
			tileWidth = size_2800,
			onActivated = function()
				props.onProductActivated(identity)
			end,
		})
	end

	return React.createElement(ScrollView, {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		testId = props.testId,
		scroll = {
			AutomaticSize = Enum.AutomaticSize.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			CanvasSize = UDim2.new(),
			ScrollingDirection = Enum.ScrollingDirection.X,
			scrollBarVisibility = Foundation.Enums.Visibility.None,
		},
	}, {
		Row = React.createElement(
			View,
			{ tag = "row gap-medium auto-xy" },
			children
		),
	})
end

local byKind = {
	GamePass = {
		icon = IconName.Tag,
		title = LocalizationStrings.MONETIZATION_EMPTY_PASSES_TITLE,
		description = LocalizationStrings.MONETIZATION_EMPTY_PASSES_DESCRIPTION,
	},
	DeveloperProduct = {
		icon = IconName.ShoppingCart,
		title = LocalizationStrings.MONETIZATION_EMPTY_DEVELOPER_PRODUCTS_TITLE,
		description = LocalizationStrings.MONETIZATION_EMPTY_DEVELOPER_PRODUCTS_DESCRIPTION,
	},
	Subscription = {
		icon = IconName.CircleStar,
		title = LocalizationStrings.MONETIZATION_EMPTY_SUBSCRIPTIONS_TITLE,
		description = LocalizationStrings.MONETIZATION_EMPTY_SUBSCRIPTIONS_DESCRIPTION,
	},
}

local function EmptyKindCard(props)
	local entry = byKind[props.kind]
	local localization = useLocalization({
		title = entry.title,
		description = entry.description,
	})
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-center gap-small size-full-0 auto-y padding-large bg-surface-0 stroke-standard stroke-default radius-large",
		testId = `monetization-empty-{props.kind}`,
	}, {
		Icon = React.createElement(Icon, {
			LayoutOrder = 1,
			name = entry.icon,
			size = IconSize.XLarge,
		}),
		Title = React.createElement(Text, {
			LayoutOrder = 2,
			Text = localization.title,
			tag = "size-full-0 auto-y text-title-small text-wrap text-align-x-center content-emphasis",
		}),
		Description = React.createElement(Text, {
			LayoutOrder = 3,
			Text = localization.description,
			tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-center content-default",
		}),
	})
end

local function KindLoadingTiles(props)
	local tokens = useTokens()
	local size_2800 = tokens.Size.Size_2800
	local children = {}
	for i = 1, 3 do
		children[`tile-{i}`] = React.createElement(View, {
			LayoutOrder = i,
			Size = UDim2.fromOffset(size_2800, 0),
			tag = "col gap-small auto-y",
		}, {
			Media = React.createElement(Skeleton, {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(size_2800, size_2800),
				radius = Radius.Medium,
			}),
			Title = React.createElement(Skeleton, {
				LayoutOrder = 2,
				Size = UDim2.new(0.7, 0, 0, tokens.Size.Size_400),
				radius = Radius.Small,
			}),
			Price = React.createElement(Skeleton, {
				LayoutOrder = 3,
				Size = UDim2.new(0.4, 0, 0, tokens.Size.Size_300),
				radius = Radius.Small,
			}),
		})
	end
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row gap-medium size-full-0 auto-y clip",
		testId = `monetization-section-loading-{props.kind}`,
	}, children)
end

local function getKindProducts(products, kind: string)
	local products2 = {}
	for _, product in products do
		if product.productKind == kind then
			table.insert(products2, product)
		end
	end
	return products2
end

local function EmptyKindSection(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-medium size-full-0 auto-y",
		testId = `monetization-empty-section-{props.kind}`,
	}, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.label,
			tag = "size-full-0 auto-y text-title-large text-align-x-left content-emphasis",
			testId = `monetization-section-title-{props.kind}`,
		}),
		Card = React.createElement(EmptyKindCard, {
			kind = props.kind,
			LayoutOrder = 2,
		}),
	})
end

local function KindLoadFailure(props)
	local onRetryCatalogSource = props.page.onRetryCatalogSource
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-small size-full-0 auto-y padding-medium radius-medium bg-surface-100",
		testId = `monetization-catalog-source-{props.kind}`,
	}, {
		Message = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.page.labels.loadErrorDescription,
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
		}),
		Retry = if onRetryCatalogSource ~= nil
			then React.createElement(Button, {
				LayoutOrder = 2,
				onActivated = function()
					onRetryCatalogSource(props.kind)
				end,
				size = InputSize.Medium,
				text = props.page.labels.retry,
				variant = ButtonVariant.Standard,
				testId = `monetization-button-retry-{props.kind}`,
			})
			else nil,
	})
end

local function hasLoadingSource(catalogSources): boolean -- 1 equivalent call inferred from this helper
	for _, catalogSource in catalogSources do
		if catalogSource.status == "NotReady" then
			return true
		end
	end
	return false
end

local function createEmptyKindSection(_, catalogSource, layoutOrder: number) -- 2 equivalent calls inferred from this helper
	return React.createElement(EmptyKindSection, {
		kind = catalogSource.kind,
		label = catalogSource.label,
		LayoutOrder = layoutOrder,
	})
end

local function GroupedCatalogContent(props)
	local children = {}
	local count = 0
	local catalogSources = {}
	if props.catalogSources ~= nil then
		local loadingSource = FFlagBuildExperienceMonetizationPageFixes and hasLoadingSource(props.catalogSources) -- inferred equivalent call
		for k, catalogSource in props.catalogSources do
			local kind = catalogSource.kind
			local kindProducts = getKindProducts(props.products, kind)

			local isNotReady = FFlagBuildExperienceMonetizationPageFixes
				and #kindProducts == 0
				and catalogSource.status == "NotReady"
			local isFailed = FFlagBuildExperienceMonetizationPageFixes and catalogSource.status == "Failed"
			if #kindProducts == 0 and not isNotReady and not isFailed then
				if catalogSource.status == "Ready" and not catalogSource.isIncomplete then
					if loadingSource then
						children[`empty-section-{kind}`] = createEmptyKindSection(nil, catalogSource, k) -- inferred equivalent call
					else
						table.insert(catalogSources, catalogSource)
					end
				end
			else
				count += 1
				local children2 = {}
				children2.Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = catalogSource.label,
					tag = "size-full-0 auto-y text-title-large text-align-x-left content-emphasis",
					testId = `monetization-section-title-{kind}`,
				})
				if FFlagBuildExperienceMonetizationPageFixes and #kindProducts == 0 then
					children2.Products = if isNotReady
						then React.createElement(KindLoadingTiles, { kind = kind, LayoutOrder = 2 })
						else nil
				else
					children2.Products = React.createElement(ProductCarousel, {
						LayoutOrder = 2,
						onProductActivated = props.onProductActivated,
						products = kindProducts,
						testId = `monetization-section-products-{kind}`,
					})
				end
				if isFailed then
					children2.Failure = React.createElement(KindLoadFailure, {
						page = props,
						kind = kind,
						LayoutOrder = 3,
					})
				else
					children2.Failure = nil
				end

				children[`section-{kind}`] = React.createElement(View, {
					LayoutOrder = if loadingSource then k else count,
					tag = "col gap-medium size-full-0 auto-y",
					testId = `monetization-section-{kind}`,
				}, children2)
			end
		end
		for _, catalogSource in catalogSources do
			count += 1
			children[`empty-section-{catalogSource.kind}`] = createEmptyKindSection(nil, catalogSource, count) -- inferred equivalent call
		end
	end

	return React.createElement(
		View,
		{ tag = "col gap-large size-full-0 auto-y padding-top-medium", testId = "MonetizationPageView" },
		children
	)
end

local function CatalogContent(props)
	if FFlagBuildExperienceMonetizationMultiKind and props.catalogSources ~= nil and #props.catalogSources > 0 then
		return React.createElement(GroupedCatalogContent, props)
	end

	local children = {}
	local layoutOrder = 0
	for i = 1, #props.products, 3 do
		layoutOrder += 1
		children[`row-{layoutOrder}`] = React.createElement(ProductRow, {
			LayoutOrder = layoutOrder,
			onProductActivated = props.onProductActivated,
			products = props.products,
			startIndex = i,
		})
	end

	return React.createElement(
		View,
		{
			tag = FFlagBuildExperienceMonetizationNativeUI and "col gap-large size-full-0 auto-y padding-top-medium"
				or "col gap-large size-full-0 auto-y padding-y-medium",
			testId = "MonetizationPageView",
		},
		children
	)
end

local function EmptyContent(props)
	local tokens = if FFlagBuildExperienceMonetizationNativeUI then useTokens() else nil
	local emphasis = if FFlagBuildExperienceMonetizationNativeUI then tokens.Color.Content.Emphasis else nil
	local scale = if FFlagBuildExperienceMonetizationNativeUI then tokens.Config.UI.Scale else 1
	local content = React.createElement(
		View,
		{
			tag = FFlagBuildExperienceMonetizationNativeUI and "col align-x-center align-y-center size-full auto-y"
				or "col align-x-center gap-xxlarge size-full-0 auto-y padding-y-medium",
			testId = "MonetizationPageView",
		},
		{
			Illustration = React.createElement(Image, {
				Image = if FFlagBuildExperienceMonetizationNativeUI
					then assetId
					else "rbxasset://textures/ui/LuaApp/graphic/BuildExperience/NativeMonetization/EmptyCatalog.png",
				imageStyle = emphasis,
				LayoutOrder = 1,
				ScaleType = Enum.ScaleType.Fit,
				Size = if FFlagBuildExperienceMonetizationNativeUI
					then UDim2.fromOffset(320 * scale, 180 * scale)
					else UDim2.fromOffset(298, 168),
				testId = "monetization-empty-illustration",
			}),
			Copy = React.createElement(
				View,
				{
					LayoutOrder = 2,
					tag = FFlagBuildExperienceMonetizationNativeUI
						and "col align-x-center size-full-0 auto-y padding-large"
						or "col align-x-center size-full-0 auto-y",
				},
				{
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = props.emptyTitle,
						tag = FFlagBuildExperienceMonetizationNativeUI
							and "size-full-0 auto-y text-heading-medium text-wrap text-align-x-center content-emphasis"
							or "size-full-0 auto-y text-title-medium text-wrap text-align-x-center content-emphasis",
					}),

					Description = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.emptyDescription,
						tag = FFlagBuildExperienceMonetizationNativeUI
							and "size-full-0 auto-y text-body-large text-wrap text-align-x-center content-default"
							or "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
					}),
				}
			),
		}
	)

	if FFlagBuildExperienceMonetizationNativeUI then
		return React.createElement(ScrollView, {
			tag = "size-full",
			testId = "monetization-empty-scroll",
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(1, 0, 0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
		}, { Content = content })
	end
	return content
end

local function CatalogStatusContent(props)
	if props.catalogStatus == "NotReady" then
		return React.createElement(Text, {
			Text = props.labels.loading,
			tag = "size-full-0 auto-y padding-large text-body-medium text-align-x-center content-muted",
			testId = "monetization-catalog-loading",
		})
	end

	return React.createElement(
		View,
		{ tag = "col align-x-center gap-large size-full-0 auto-y padding-large", testId = "monetization-catalog-error" },
		{
			Copy = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "col align-x-center gap-small size-full-0 auto-y" },
				{
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = props.labels.loadErrorTitle,
						tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-center content-emphasis",
					}),
					Description = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.labels.loadErrorDescription,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
					}),
				}
			),
			Retry = React.createElement(Button, {
				LayoutOrder = 2,
				onActivated = props.onRetryCatalog,
				size = InputSize.Medium,
				text = props.labels.retry,
				variant = ButtonVariant.Standard,
			}),
		}
	)
end

local function CatalogRefreshWarning(props)
	return React.createElement(
		View,
		{
			tag = "col align-x-center gap-medium size-full-0 auto-y padding-medium radius-medium bg-surface-100",
			testId = "monetization-catalog-refresh-error",
		},
		{
			Message = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.labels.loadErrorDescription,
				tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
			}),
			Retry = React.createElement(Button, {
				LayoutOrder = 2,
				onActivated = props.onRetryCatalog,
				size = InputSize.Medium,
				text = props.labels.retry,
				variant = ButtonVariant.Standard,
			}),
		}
	)
end

local function CatalogSourcesStatus(props)
	local children = {}
	local catalogSources = props.catalogSources
	if catalogSources == nil then
		return nil
	end
	for layoutOrder, catalogSource in catalogSources do
		if catalogSource.status ~= "Ready" then
			children[catalogSource.kind] = React.createElement(View, {
				LayoutOrder = layoutOrder,
				tag = "col gap-small size-full-0 auto-y padding-medium radius-medium bg-surface-100",
				testId = `monetization-catalog-source-{catalogSource.kind}`,
			}, {
				Label = React.createElement(Text, {
					LayoutOrder = 1,
					Text = catalogSource.label,
					tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
				}),
				Message = React.createElement(Text, {
					LayoutOrder = 2,
					Text = if catalogSource.status == "Failed"
						then props.labels.loadErrorDescription
						else props.labels.loading,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
				}),
				Retry = if catalogSource.status == "Failed" and props.onRetryCatalogSource ~= nil
					then React.createElement(Button, {
						LayoutOrder = 3,
						onActivated = function()
							props.onRetryCatalogSource(catalogSource.kind)
						end,
						size = InputSize.Medium,
						text = props.labels.retry,
						variant = ButtonVariant.Standard,
					})
					else nil,
			})
		end
	end

	return React.createElement(
		View,
		{ tag = "col gap-medium size-full-0 auto-y", testId = "monetization-catalog-sources-status" },
		children
	)
end

local function DetailContent(props)
	local emphasis = if FFlagBuildExperienceMonetizationNativeUI then useTokens().Color.Content.Emphasis else nil
	local selectedProduct = props.selectedProduct
	if selectedProduct == nil then
		return React.createElement(View, {
			tag = "size-full",
			testId = "MonetizationPageView",
		})
	end

	return React.createElement(
		View,
		{ tag = "col gap-xxlarge size-full-0 auto-y padding-y-large", testId = "MonetizationPageView" },
		{
			Media = React.createElement(
				View,
				{
					LayoutOrder = 1,
					tag = FFlagBuildExperienceMonetizationNativeUI
						and "row align-x-center size-full-0 auto-y padding-y-xlarge radius-medium bg-surface-200"
						or "row align-x-center size-full-0 auto-y padding-y-medium",
				},
				{
					Image = if selectedProduct.image ~= nil or FFlagBuildExperienceMonetizationNativeUI
						then React.createElement(Image, {
							Image = selectedProduct.image or assetId,
							imageStyle = if selectedProduct.image == nil then emphasis else nil,
							ScaleType = Enum.ScaleType.Fit,
							Size = UDim2.fromOffset(195, 196),
							testId = "monetization-detail-image",
						})
						else nil,
				}
			),

			Summary = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col gap-xxlarge size-full-0 auto-y" },
				{
					Title = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "col size-full-0 auto-y" },
						{
							Name = React.createElement(Text, {
								LayoutOrder = 1,
								Text = selectedProduct.name,
								tag = {
									["size-full-0 auto-y text-heading-small text-align-x-left content-emphasis"] = true,
									["text-wrap"] = FFlagBuildExperienceMonetizationNativeUI,
								},
							}),
							Kind = if FFlagBuildExperienceMonetizationMultiKind and selectedProduct.kind ~= nil
								then React.createElement(Text, {
									LayoutOrder = 2,
									Text = selectedProduct.kind,
									tag = "size-full-0 auto-y padding-top-xsmall text-body-medium text-wrap text-align-x-left content-muted",
									testId = "monetization-detail-kind",
								})
								else nil,

							Price = React.createElement(
								View,
								{ LayoutOrder = 3, tag = "row align-y-center gap-xsmall size-full-0 auto-y" },
								{
									Icon = if not FFlagBuildExperienceMonetizationMultiKind or selectedProduct.showRobuxIcon ~= false
										then React.createElement(Icon, {
											LayoutOrder = 1,
											name = IconName.Robux,
											size = IconSize.Small,
										})
										else nil,

									Value = React.createElement(Text, {
										LayoutOrder = 2,
										Text = selectedProduct.price,
										tag = "auto-xy text-body-medium content-default",
									}),
								}
							),
							Status = if selectedProduct.canManage == false and selectedProduct.saleStatus ~= nil and props.canChangeSaleStatus ~= true
								then React.createElement(Text, {
									LayoutOrder = 4,
									Text = selectedProduct.saleStatus,
									tag = "size-full-0 auto-y padding-top-xsmall text-body-medium text-wrap text-align-x-left content-muted",
									testId = "monetization-detail-sale-status",
								})
								else nil,
						}
					),

					Description = React.createElement(Text, {
						LayoutOrder = 2,
						Text = selectedProduct.description,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
					}),
					SaleStatus = if props.canManageProduct or props.canChangeSaleStatus == true
						then React.createElement(
							View,
							{ LayoutOrder = 3, tag = "col gap-small size-full-0 auto-y" },
							{
								Row = React.createElement(
									View,
									{
										LayoutOrder = 1,
										tag = "row align-y-center gap-large size-full-0 auto-y padding-y-large",
									},
									{
										Label = React.createElement(Text, {
											LayoutOrder = 1,
											Text = props.labels.availableForPurchase,
											tag = "fill auto-y text-body-medium text-align-x-left content-default",
										}),
										Toggle = React.createElement(Toggle, {
											LayoutOrder = 2,
											isChecked = selectedProduct.isForSale == true,
											isDisabled = props.isProductDisabled
												or props.isProductSaleStatusPending
												or props.isProductManagedPricingPending,
											label = "",
											onActivated = props.onProductSaleStatusChanged,
											size = InputSize.Medium,
											testId = "monetization-detail-sale-status",
										}),
									}
								),
								Error = if props.productSaleStatusError
									then React.createElement(Text, {
										LayoutOrder = 2,
										Text = props.productSaleStatusErrorLabel
											or (if selectedProduct.priceInRobux == nil then props.labels.priceRequiredForSale else props.labels.updateError),
										tag = "size-full-0 auto-y text-body-small content-alert",
										testId = "monetization-sale-status-error",
									})
									else nil,
							}
						)
						else nil,

					Pricing = if selectedProduct.productKind == nil or selectedProduct.productKind == "DeveloperProduct" or props.canChangeKindManagedPricing == true
						then React.createElement(
							View,
							{ LayoutOrder = 4, tag = "col size-full-0 auto-y" },
							{
								Title = React.createElement(Text, {
									LayoutOrder = 1,
									Text = props.labels.pricing,
									tag = "size-full-0 auto-y padding-bottom-small text-heading-small text-align-x-left content-emphasis",
								}),
								Regional = React.createElement(
									View,
									{
										LayoutOrder = 2,
										tag = "row align-y-center gap-large size-full-0 auto-y padding-y-large",
									},
									{
										Label = React.createElement(Text, {
											LayoutOrder = 1,
											Text = props.labels.regionalPricing,
											tag = "fill auto-y text-body-medium text-align-x-left content-default",
										}),
										Toggle = React.createElement(Toggle, {
											LayoutOrder = 2,
											isChecked = selectedProduct.isManagedPricingEnabled == true,
											isDisabled = props.isProductDisabled
												or props.isProductManagedPricingPending
												or props.isProductSaleStatusPending
												or not props.canUpdateProductManagedPricing,
											label = "",
											onActivated = props.onProductManagedPricingChanged,
											size = InputSize.Medium,
											testId = "monetization-detail-managed-pricing",
										}),
									}
								),
								UpdateError = if props.productManagedPricingError
									then React.createElement(Text, {
										LayoutOrder = 3,
										Text = props.productManagedPricingErrorLabel
											or (if selectedProduct.priceInRobux == nil then props.labels.priceRequiredForSale else props.labels.updateError),
										tag = "size-full-0 auto-y text-body-small content-alert",
										testId = "monetization-managed-pricing-error",
									})
									else nil,
							}
						)
						else nil,
				}
			),
		}
	)
end

local function EditContent(props)
	local tokens = if FFlagBuildExperienceMonetizationNativeUI then useTokens() else nil
	local selectedProduct = props.selectedProduct
	return React.createElement(
		View,
		{ tag = "col gap-xlarge size-full-0 auto-y padding-y-large", testId = "monetization-product-edit" },
		{
			Media = if FFlagBuildExperienceMonetizationNativeUI and selectedProduct ~= nil
				then React.createElement(
					View,
					{
						LayoutOrder = 0,
						tag = "row align-x-center size-full-0 auto-y padding-y-xlarge radius-medium bg-surface-200",
					},
					{
						Image = React.createElement(Image, {
							Image = selectedProduct.image or assetId,
							imageStyle = if selectedProduct.image == nil then tokens.Color.Content.Emphasis else nil,
							ScaleType = Enum.ScaleType.Fit,
							Size = UDim2.fromOffset(tokens.Size.Size_3000, tokens.Size.Size_3000),
							testId = "monetization-edit-image",
						}),
					}
				)
				else nil,

			Name = if props.canEditName ~= false
				then React.createElement(TextInput, {
					LayoutOrder = 1,
					isDisabled = props.isProductEditPending,
					label = props.labels.name,
					onChanged = props.onEditNameChanged,
					text = props.editName,
					testId = "monetization-edit-name",
					width = UDim.new(1, 0),
				})
				else nil,

			Description = React.createElement(TextArea, {
				LayoutOrder = 2,
				isDisabled = props.isProductEditPending,
				label = props.labels.description,
				numLines = 4,
				onChanged = props.onEditDescriptionChanged,
				text = props.editDescription,
				testId = "monetization-edit-description",
				width = UDim.new(1, 0),
			}),
			Price = if props.canEditPrice ~= false
				then React.createElement(TextInput, {
					LayoutOrder = 3,
					isDisabled = props.isProductEditPending,
					label = props.labels.price,
					onChanged = props.onEditPriceChanged,
					text = props.editPrice,
					textInputType = Enum.TextInputType.Number,
					testId = "monetization-edit-price",
					width = UDim.new(1, 0),
				})
				else nil,

			Error = if props.productEditError ~= nil
				then React.createElement(Text, {
					LayoutOrder = 4,
					Text = props.productEditError,
					tag = "size-full-0 auto-y text-body-small text-wrap content-alert",
					testId = "monetization-product-edit-error",
				})
				else nil,
		}
	)
end

local function showsPageCreate(props, flag: boolean): boolean -- 1 equivalent call inferred from this helper
	return not flag and (props.mode == "empty" or props.mode == "catalog")
end

local function MonetizationPageView(props)
	local isDetail = props.mode == "detail"
	local isEdit = props.mode == "edit"
	local isOptions = props.mode == "options"
	local hasProducts = #props.products > 0
	local hasCatalogSources = props.catalogSources ~= nil
	local flag = true
	if hasCatalogSources then
		for _, catalogSource in props.catalogSources do
			if catalogSource.status ~= "Ready" then
				flag = false
				break
			end
		end
	end
	local flag2 = not isDetail and not isEdit and not isOptions
	if flag2 then
		if hasCatalogSources then
			flag2 = not flag and not hasProducts
		else
			flag2 = props.catalogStatus ~= "Ready" and not (props.catalogStatus == "Failed" and hasProducts)
		end
	end
	local flag3 = props.mode == "empty" and not flag2

	local hasCatalogSources2 = FFlagBuildExperienceMonetizationPageFixes
		and FFlagBuildExperienceMonetizationMultiKind
		and hasCatalogSources
		and #props.catalogSources > 0
	local v = not hasCatalogSources
		and not isDetail
		and not isEdit
		and not isOptions
		and props.catalogStatus == "Failed"
		and hasProducts

	local headerTrailing
	if isDetail and (props.canManageProduct or props.canEditKindProduct == true) then
		headerTrailing = if FFlagBuildExperienceMonetizationNativeUI
			then React.createElement(ProductActionsMenu, {
				isDisabled = props.isProductDisabled
					or props.isProductSaleStatusPending
					or props.isProductManagedPricingPending,
				editLabel = props.labels.edit,
				onEdit = props.onOpenProductEdit,
			})
			else React.createElement(Button, {
				isDisabled = props.isProductDisabled
					or props.isProductSaleStatusPending
					or props.isProductManagedPricingPending,
				onActivated = props.onOpenProductEdit,
				size = InputSize.Medium,
				testId = "monetization-edit-product",
				text = props.labels.edit,
				variant = ButtonVariant.Standard,
			})
	elseif not isDetail and not isEdit and not isOptions and not flag2 and props.showOptions then
		headerTrailing = React.createElement(IconButton, {
			icon = if FFlagBuildExperienceMonetizationNativeUI
				then IconName.TwoSwitchesHorizontal
				else IconName.ThreeSlidersHorizontal,
			isCircular = true,
			onActivated = props.onOpenOptions,
			size = InputSize.Medium,
			testId = "monetization-open-options",
			variant = ButtonVariant.Utility,
		})
	end

	local element
	if props.isProductDisabled then
		element = React.createElement("CanvasGroup", {
			[React.Tag] = "data-testid=monetization-disabled-detail",
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			GroupTransparency = 0.55,
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			Content = React.createElement(DetailContent, props),
		})
	else
		element = React.createElement(DetailContent, props)
	end

	local content
	if flag2 then
		content = if hasCatalogSources2 then React.createElement(GroupedCatalogContent, props)
			elseif hasCatalogSources then React.createElement(CatalogSourcesStatus, props)
			else React.createElement(CatalogStatusContent, props)
	elseif isDetail then
		content = element
	elseif isEdit then
		content = React.createElement(EditContent, props)
	elseif isOptions then
		content = React.createElement(OptionsContent, props)
	elseif props.mode == "empty" then
		content = React.createElement(EmptyContent, props)
	else
		content = React.createElement(CatalogContent, props)
	end

	if
		hasCatalogSources
		and not hasCatalogSources2
		and not flag
		and hasProducts
		and not isDetail
		and not isEdit
		and not isOptions
	then
		content = React.createElement(
			View,
			{ tag = "col gap-large size-full-0 auto-y" },
			{
				Status = React.createElement(CatalogSourcesStatus, props),
				Content = content,
			}
		)
	end

	if v then
		content = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y" },
			{
				Warning = React.createElement(CatalogRefreshWarning, props),
				Content = content,
			}
		)
	end
	local result = showsPageCreate(props, flag2) -- inferred equivalent call

	local footer
	if isEdit then
		footer = React.createElement(View, {
			tag = {
				["row gap-medium size-full-0 auto-y"] = true,
				["padding-y-medium"] = FFlagBuildExperienceMonetizationNativeUI,
			},
		}, {
			Cancel = React.createElement(Button, {
				LayoutOrder = 1,
				fillBehavior = FillBehavior.Fill,
				isDisabled = props.isProductEditPending,
				onActivated = props.onCancelProductEdit,
				size = InputSize.Large,
				testId = "monetization-cancel-product-edit",
				text = props.labels.cancel,
				variant = ButtonVariant.Standard,
				width = UDim.new(0.5, -6),
			}),
			Save = React.createElement(Button, {
				LayoutOrder = 2,
				fillBehavior = FillBehavior.Fill,
				isLoading = props.isProductEditPending,
				onActivated = props.onSaveProductEdit,
				size = InputSize.Large,
				testId = "monetization-save-product-edit",
				text = props.labels.save,
				variant = ButtonVariant.Emphasis,
				width = UDim.new(0.5, -6),
			}),
		})
	elseif result then
		footer = React.createElement(View, {
			tag = {
				["row align-x-center size-full-0 auto-y"] = true,
				["padding-y-medium"] = FFlagBuildExperienceMonetizationNativeUI,
			},
		}, {
			Create = React.createElement(Button, {
				isDisabled = if FFlagBuildExperienceMonetizationMultiKind or FFlagBuildCheckGamePermissions
					then not props.canCreateProduct
					else nil,

				onActivated = props.onOpenCreate,
				size = if FFlagBuildExperienceMonetizationNativeUI then InputSize.Large else InputSize.Medium,
				testId = "monetization-create",
				text = props.labels.emptyCreateProduct,
				variant = ButtonVariant.Emphasis,
				width = if FFlagBuildExperienceMonetizationNativeUI then UDim.new(1, 0) else UDim.new(0, 240),
			}),
		})
	end

	if FFlagBuildExperienceDeveloperProductContext and isDetail and props.chatActions ~= nil then
		footer = React.createElement(
			View,
			{ tag = "size-full-0 auto-y padding-y-medium", testId = "monetization-detail-composer" },
			{
				Composer = React.createElement(ChatActions, props.chatActions),
			}
		)
	end

	local page = React.createElement(OverflowMenuPageShell, {
		closeIcon = IconName.ChevronLargeLeft,
		content = content,
		footer = footer,
		footerDivider = false,
		disableScrolling = FFlagBuildExperienceMonetizationNativeUI and flag3,
		headerTrailing = headerTrailing,
		onClose = props.onClose,
		testId = "MonetizationPage",
		title = if isDetail
			then (if props.selectedProduct ~= nil then props.selectedProduct.name else props.labels.title)
			elseif isEdit then props.labels.editProduct
			elseif isOptions then props.labels.options
			else props.labels.title,
	})
	if FFlagBuildExperienceDeveloperProductContext then
		return React.createElement(View, {
			tag = "size-full",
			padding = { bottom = UDim.new(0, props.keyboardHeight or 0) },
		}, { Page = page })
	end
	return page
end

return MonetizationPageView