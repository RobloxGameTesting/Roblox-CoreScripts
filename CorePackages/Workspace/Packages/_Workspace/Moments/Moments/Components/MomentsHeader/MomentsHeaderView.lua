local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local HeaderBar = UIBlox.App.Bar.HeaderBar
local Chip = Foundation.Chip
local Coachmark = Foundation.Coachmark
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local InputSize = Foundation.Enums.InputSize

local PlusLarge = BuilderIcons.Icon.PlusLarge
local ChevronLargeLeft = BuilderIcons.Icon.ChevronLargeLeft
local CirclePerson = BuilderIcons.Icon.CirclePerson

local GradientBackdrop = MomentsCommon.Components.GradientBackdrop
local flyoutLeftHeader = require(parent.FlyoutSidePanel).Components.FlyoutLeftHeader
local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP
local CreationMenuContainer = require(Moments.Components.CreationMenuContainer)
local NavigationMenu = require(Moments.Components.NavigationMenu)

local Constants = require(Moments.Constants)
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts
local FFlagMomentsFixFeedForDeviceSafeInsets = require(Moments.Flags.FFlagMomentsFixFeedForDeviceSafeInsets)
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets

local function renderFeedTypeChips(feedTypeChips)
	local children = {}
	for layoutOrder, feedTypeChip in feedTypeChips do
		children[`Chip_{feedTypeChip.id}`] = React.createElement(Chip, {
			LayoutOrder = layoutOrder,
			text = feedTypeChip.text,
			isChecked = feedTypeChip.isChecked,
			onActivated = feedTypeChip.onActivated,
			size = ChipSize.Medium,
			variant = ChipVariant.Standard,
			testId = `--moments-header--feed-chip--{feedTypeChip.id}`,
		})
	end
	return React.createElement(
		View,
		{ LayoutOrder = 2, tag = "row align-y-center gap-small auto-xy", testId = "--moments-header--feed-chips" },
		children
	)
end

local function renderAction(p: string, icon, onActivated, layoutOrder: number?) -- 5 equivalent calls inferred from this helper
	return React.createElement(IconButton, {
		LayoutOrder = layoutOrder,
		icon = icon,
		onActivated = onActivated,
		variant = ButtonVariant.Utility,
		size = InputSize.Medium,
		isCircular = true,
		Selectable = true,
		testId = `--moments-header--actions--{p}`,
	})
end

local function renderCreateAction(props, layoutOrder: number)
	if props.onCreateAvatarMomentPressed ~= nil then
		return React.createElement(CreationMenuContainer, {
			layoutOrder = layoutOrder,
			testId = "--moments-menu-creation",
			buttonTestId = "--moments-header--actions--create",
			buttonVariant = ButtonVariant.Utility,
			onCreateFromCaptures = props.onCreateMomentButtonPressed,
			onCreateFromAvatar = props.onCreateAvatarMomentPressed,
			onTriggerActivated = if props.showFtuxTooltip then props.onFtuxTooltipClosed else nil,
		})
	end
	return renderAction("create", PlusLarge, props.onCreateMomentButtonPressed, layoutOrder)
end

local function MomentsHeaderView(props)
	local renderLeft
	local renderRight
	local feedTypeChips

	if props.variant == "back" then
		renderLeft = function()
			return renderAction("back", ChevronLargeLeft, props.onBack, 1)
		end
		if props.showInteractiveButtons and props.showNavigationMenu then
			local children = {}
			if props.showCreateButton then
				if FFlagMomentsCreateAvatarPosts then
					children.CreateMomentButton = renderCreateAction(props, 1)
				else
					children.CreateMomentButton = renderAction( -- inferred equivalent call
						"create",
						PlusLarge,
						props.onCreateMomentButtonPressed,
						1
					)
				end
			end
			children.NavigationMenu = React.createElement(NavigationMenu, {
				layoutOrder = 2,
				buttonTestId = "--moments-header--actions--more",
				buttonVariant = ButtonVariant.Utility,
				onNavigateToTrending = props.onNavigateToTrending,
				onNavigateToMyMoments = props.onNavigateToMyMoments,
			})

			renderRight = function()
				return React.createElement(
					View,
					{ tag = "row align-y-center gap-xsmall auto-xy" },
					children
				)
			end
		elseif props.showInteractiveButtons and props.showCreateButton then
			renderRight = function()
				if FFlagMomentsCreateAvatarPosts then
					return (renderCreateAction(props, 1))
				end
				return (renderAction("create", PlusLarge, props.onCreateMomentButtonPressed, 1)) -- inferred equivalent call
			end
		end
	elseif props.variant == "base" then
		if props.feedTypeChips ~= nil then
			feedTypeChips = renderFeedTypeChips(props.feedTypeChips)
		end
		local flyoutSidePanelEnabled = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled()
		local v = props.showInteractiveButtons and props.showHamburger and flyoutSidePanelEnabled

		renderLeft = function()
			if v then
				return React.createElement(flyoutLeftHeader, {
					titleText = props.title,
					isRobloxLogoEnabled = false,
					isFlyoutEntrypointEnabled = flyoutSidePanelEnabled,
					isAlternateEntryPointEnabled = FlyoutSidePanelIXP.isAlternateEntryPointEnabled(),
				})
			end

			return React.createElement(
				View,
				{ tag = "row align-x-left align-y-center auto-xy" },
				{
					Title = React.createElement(Text, {
						Text = props.title,
						textStyle = props.titleTextStyle,
						tag = "auto-xy text-heading-large",
					}),
				}
			)
		end

		local searchButton = if FFlagMomentsSearchInterface and props.onSearch ~= nil
			then renderAction("search", BuilderIcons.Icon.MagnifyingGlass, props.onSearch, 0) -- inferred equivalent call
			else nil

		if props.showInteractiveButtons then
			local createMomentButton
			if props.showCreateButton then
				local action
				if FFlagMomentsCreateAvatarPosts then
					action = renderCreateAction(props, 1)
				else
					action = renderAction("create", PlusLarge, props.onCreateMomentButtonPressed, 1) -- inferred equivalent call
				end
				if FFlagMomentsCreateAvatarPosts or props.showFtuxTooltip then
					local props2 = {
						LayoutOrder = 1,
						isOpen = props.showFtuxTooltip,
						onClose = props.onFtuxTooltipClosed,
						side = Foundation.Enums.PopoverSide.Bottom,
						title = props.ftuxTooltipTitle,
						text = props.ftuxTooltipText,
						align = Foundation.Enums.PopoverAlign.End,
					}
					createMomentButton = React.createElement(Coachmark, props2, action)
				else
					createMomentButton = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "auto-xy" },
						{ Action = action }
					)
				end
			end

			renderRight = function()
				return React.createElement(
					View,
					{ tag = "row align-y-center gap-xsmall auto-xy" },
					{
						SearchButton = searchButton,
						CreateMomentButton = createMomentButton,
						MyMomentsButton = if props.showMyMomentsButton
							then renderAction("my-moments", CirclePerson, props.onNavigateToMyMoments, 2) -- inferred equivalent call
							else nil,

						NavigationMenu = if props.showMyMomentsButton
							then nil
							else React.createElement(NavigationMenu, {
								layoutOrder = 2,
								buttonTestId = "--moments-header--actions--more",
								buttonVariant = ButtonVariant.Utility,
								onNavigateToTrending = props.onNavigateToTrending,
								onNavigateToMyMoments = props.onNavigateToMyMoments,
							}),
					}
				)
			end
		elseif searchButton ~= nil then
			renderRight = function()
				return searchButton
			end
		end
	elseif props.variant == "close" then
		renderRight = function()
			return renderAction("close", "icons/navigation/close_small", props.onClose, 1)
		end
	end

	local children = {
		HeaderContent = React.createElement(
			View,
			{ tag = "size-full-0 auto-y", testId = "--moments-header-content", ZIndex = 2 },
			{
				SafeAreaContent = React.createElement(View, {
					padding = props.headerPadding,
					tag = {
						["size-full-0 auto-y"] = true,
						col = feedTypeChips ~= nil,
					},
					testId = "--moments-header-safe-area",
				}, {
					FeedTypeChips = feedTypeChips,
					HeaderBarContainer = React.createElement(View, {
						LayoutOrder = 1,
						tag = "size-full-0 auto-y",
						Size = UDim2.new(1, 0, 0, props.headerHeight),
						testId = "--moments-header",
					}, {
						HeaderBar = React.createElement(HeaderBar, {
							barHeight = props.headerHeight,
							isTitleCentered = false,
							isOnMedia = false,
							backgroundTransparency = 1,
							paddingLeft = UDim.new(0, 0),
							paddingRight = UDim.new(0, 0),
							renderLeft = renderLeft,
							renderRight = renderRight,
							zIndex = 2,
						}),
					}),
				}),
			}
		),
	}
	if props.showTopScrim then
		children.GradientScrim = React.createElement(GradientBackdrop, {
			color3 = Color3.new(0, 0, 0),
			startingTransparency = 0.4,
			endingTransparency = 1,
			rotation = 90,
			position = if FFlagMomentsFixFeedForDeviceSafeInsets and shouldUseDeviceSafeInsets
				then UDim2.fromOffset(0, props.scrimTopOffset or 0)
				else UDim2.fromScale(0, 0),
			size = UDim2.new(1, 0, 0, props.scrimHeight),
			zIndex = 1,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "size-full-0",
		testId = "--moments-header-root",
		ZIndex = Constants.DisplayOrder.FeedTopBar,
	}, children)
end

return MomentsHeaderView