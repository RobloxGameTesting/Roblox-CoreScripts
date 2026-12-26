local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Enums = require(ProfilePlatform.Common.Enums)
local CollectionCarousel = require(parent.CollectionViews).CollectionCarousel
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useScreenSize2 = require(parent.CoreScriptsRoactCommon).useScreenSize
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local formFactor = require(parent.FormFactor).Enums.FormFactor

local Responsive = require(parent.Responsive)
local useBreakpointX = Responsive.useBreakpointX
local useIsSpatial = require(parent.Responsive).useIsSpatial
local usePreferredInput = Responsive.usePreferredInput
local Foundation = require(parent.Foundation)

local AssetTile = require(script.Parent.AssetTile)
local MarketplaceAssetTile = require(script.Parent.MarketplaceAssetTile)
local AssetInfo = require(ProfilePlatform.Common.AssetInfo)

local TextKeys = require(ProfilePlatform.Common.TextKeys)
local FFlagProfilePlatformEnableInventory = require(parent.SharedFlags).FFlagProfilePlatformEnableInventory
local FFlagProfilePlatformEnableVR = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableVR)

local FFlagProfilePlatformDisableCurrentlyWearingOnConsole = require(ProfilePlatform.Flags.FFlagProfilePlatformDisableCurrentlyWearingOnConsole)
local FFlagAddIEMProfilePage = require(parent.SharedFlags).FFlagAddIEMProfilePage

local FFlagProfilePlatformFixResaleLimitedPrice = require(ProfilePlatform.Flags.FFlagProfilePlatformFixResaleLimitedPrice)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagSplitPaneProfileMaxWidth = require(parent.SharedFlags).FFlagSplitPaneProfileMaxWidth
local defineFastFlag = game:DefineFastFlag("SeeMoreCurrentlyWearingCompact", false)
local defineFastFlag2 = game:DefineFastFlag("SeeMoreCurrentlyWearingWide", false)

local useTokens = Foundation.Hooks.useTokens

local v = 2

local function AssetsCarousel(props)
	local isMeTab = FFlagAXEnableProfileTab and props.tileVariant == Enums.ProfileTabVariants.MeTab

	local isWide
	if FFlagAXEnableProfileTab then
		isWide = useProfileFormFactor().formFactor == Enums.ProfileFormFactor.Wide
	end

	local source = if FFlagAddIEMProfilePage then useProfileWrapperContext().sourceInfo.source else nil
	local tokens = useTokens()
	local isSpatial = if FFlagProfilePlatformEnableVR then useIsSpatial() else nil

	local isDirectional
	if FFlagProfilePlatformDisableCurrentlyWearingOnConsole then
		isDirectional = usePreferredInput() == Responsive.Input.Directional
	else
		isDirectional = false
	end

	local isSpatial2 = FFlagProfilePlatformEnableVR and isSpatial
		or FFlagProfilePlatformDisableCurrentlyWearingOnConsole and isDirectional

	local screenSize = useScreenSize()
	local screenSize2 = if FFlagAddIEMProfilePage then useScreenSize2() else nil
	if FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile then
		screenSize = screenSize2
	end

	local sideMargin, v2 = useDynamicSizeMargin()
	local state, setState = React.useState(0)

	local v3
	if FFlagProfilePlatformEnableInventory then
		v3 = props.title
	else
		v3 = useLocalization({ currentlyWearing = TextKeys.CurrentlyWearing })
	end

	if defineFastFlag or defineFastFlag2 then
		local result = useSelector(function(p)
			return p.FormFactor == formFactor.WIDE
		end)

		if defineFastFlag2 and result then
			v = 4
		elseif defineFastFlag and not result then
			v = 3
		end
	end

	local breakpointX = if FFlagAddIEMProfilePage then useBreakpointX() else nil
	if FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile then
		if breakpointX == Responsive.Keys.XSmall then
			v = 2
		elseif breakpointX == Responsive.Keys.Small then
			v = 3
		else
			v = 5
		end
	end

	local v4 = v
	if FFlagAXEnableProfileTab and isMeTab and isWide then
		v4 = 5
	end

	local renderItem = React.useCallback(
		function(props2, layoutOrder, size)
			return React.createElement(
				"Frame",
				{
					Size = size,
					BackgroundTransparency = 1,
					LayoutOrder = layoutOrder,
				},
				{
					[`{props2.name}`] = React.createElement(
						if isMeTab then MarketplaceAssetTile else AssetTile,
						{
							name = props2.name,
							price = props2.price,
							isOffSale = if props2.isOffSale then true else nil,
							lowestResalePrice =
								if FFlagProfilePlatformFixResaleLimitedPrice then props2.lowestResalePrice else nil,

							assetId = props2.id,
							itemType = props2.itemType,
							onActivated = function()
								if isSpatial2 then
									return
								end
								props.openItemDetails(props2.id, props2.itemType, nil, nil, layoutOrder)
							end,
						}
					),
				}
			), "CW_Tile"
		end,
		{ props.openItemDetails, isSpatial2, if FFlagAXEnableProfileTab then isMeTab else nil }
	)

	local getItemHeight = React.useCallback(function(p: number)
		setState(p)
		return p + 42 + (FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile and 16 or 0)
	end, {})

	local flag = v4 < #props.assets

	return React.createElement("Frame", {
		Size = UDim2.new(
			1,
			0,
			0,
			state
				+ 42
				+ (FFlagAddIEMProfilePage and source == Enums.Sources.InExperienceProfile and 16 or 0)
				+ (flag and 0 or 60 + screenSize.Y * 0.01)
		),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		[React.Change.AbsoluteSize] = v2,
	}, {
		ConstrainedCarousel = if FFlagSplitPaneProfileMaxWidth
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
			}, {
				MaxWidthConstraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(850, math.huge),
				}),
				CollectionCarousel = React.createElement(CollectionCarousel, {
					LayoutOrder = props.layoutOrder,
					title = if FFlagProfilePlatformEnableInventory then props.title else v3.currentlyWearing,
					items = props.assets,
					renderItem = renderItem,
					getItemHeight = getItemHeight,
					numColumns = if FFlagAXEnableProfileTab then v4 else v,
					fractionalItemAmount = 0.8,
					columnGap = if FFlagAXEnableProfileTab and isMeTab and isWide then 12 else tokens.Gap.Medium,
					sideMargin = sideMargin,
					onActivateHeader = props.onActivateHeader,
				}),
			})
			else nil,

		CollectionCarousel = if not FFlagSplitPaneProfileMaxWidth
			then React.createElement(CollectionCarousel, {
				LayoutOrder = props.layoutOrder,
				title = if FFlagProfilePlatformEnableInventory then props.title else v3.currentlyWearing,
				items = props.assets,
				renderItem = renderItem,
				getItemHeight = getItemHeight,
				numColumns = if FFlagAXEnableProfileTab then v4 else v,
				fractionalItemAmount = 0.8,
				columnGap = if FFlagAXEnableProfileTab and isMeTab and isWide then 12 else tokens.Gap.Medium,
				sideMargin = sideMargin,
				onActivateHeader = props.onActivateHeader,
			})
			else nil,
	})
end

return AssetsCarousel