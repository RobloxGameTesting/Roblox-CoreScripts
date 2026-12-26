local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")

local parent = SduiCoreSystem.Parent

local buildDefaultProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildDefaultProp)
local buildStringProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildStringProp)
local buildTableProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildTableProp)
local buildRepeatedProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildRepeatedProp)
local buildContainerProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildContainerProp)
local buildNestedComponentProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildNestedComponentProp)
local buildLazyNestedComponentProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildLazyNestedComponentProp)

local buildLazyNestedComponentListProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildLazyNestedComponentListProp)
local buildNestedComponentListProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildNestedComponentListProp)
local buildActionProp = require(SduiCoreSystem.ClientBinding.PropBuilder.buildActionProp)
local SduiParsers = require(SduiCoreSystem.SduiParsers)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiClientBindingParsers = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiClientBindingParsers)
local ProtoVariableMapper = require(SduiCoreSystem.ClientBinding.ProtoVariableMapper)

local FFlagSduiMarketplaceCatalogCategorySupport = require(parent.SharedFlags).FFlagSduiMarketplaceCatalogCategorySupport
local FFlagSduiMarketplaceCatalogSortSupport = require(parent.SharedFlags).FFlagSduiMarketplaceCatalogSortSupport
local FFlagSduiCatalogItemCard = require(parent.SharedFlags).FFlagSduiCatalogItemCard
local FFlagSduiSheetComponent = require(parent.SharedFlags).FFlagSduiSheetComponent
local FFlagSduiTabs = require(parent.SharedFlags).FFlagSduiTabs
local FFlagSduiSystemBannerComponent = require(parent.SharedFlags).FFlagSduiSystemBannerComponent
local FFlagLuaAppSduiHomePageSupport = require(parent.SharedFlags).FFlagLuaAppSduiHomePageSupport
local FFlagSduiExperimentalComponent = require(parent.SharedFlags).FFlagSduiExperimentalComponent
local FFlagSduiListComponents = require(parent.SharedFlags).FFlagSduiListComponents

local function applyParser(prop, callback) -- 18 equivalent calls inferred from this helper
	return function(p, p2, p3, p4, p5, p6)
		local v, v2 = prop(
			p,
			p2,
			p3,
			p4,
			p5,
			p6,
			callback
		)
		return v, v2
	end
end

local function createEngineEnumProtoBuilder(p, p2: string) -- 10 equivalent calls inferred from this helper
	return applyParser(buildDefaultProp, function(p3) -- inferred equivalent call
		local engineEnumParser = SduiParsers.getEngineEnumParser(p)
		return ProtoVariableMapper.mapProtoEngineEnumToLua(p3, p2, engineEnumParser)
	end)
end

local dict = {
	StringProp = buildStringProp,
	BoolProp = buildDefaultProp,
	FloatProp = buildDefaultProp,
	DoubleProp = buildDefaultProp,
	Int32Prop = buildDefaultProp,
	Int64Prop = buildDefaultProp,
	StructProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseStruct), -- inferred equivalent call
	ImageStringProp = applyParser(buildStringProp, SduiParsers.parseImageStringProp_), -- inferred equivalent call
	ImageSetProp = applyParser(buildStringProp, SduiParsers.parseImageSetOrImageProp_), -- inferred equivalent call
	ColorProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseColorPropLegacy), -- inferred equivalent call
	Color3Prop = applyParser(buildDefaultProp, SduiClientBindingParsers.parseColor3), -- inferred equivalent call
	TypographyProp = buildDefaultProp,
	TypographyFontProp = buildDefaultProp,
	UDimProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseUDim), -- inferred equivalent call
	UDim2Prop = applyParser(buildDefaultProp, SduiClientBindingParsers.parseUDim2), -- inferred equivalent call
	Vector2Prop = applyParser(buildDefaultProp, SduiParsers.parseVector2Prop_), -- inferred equivalent call
	NestedComponentProp = buildNestedComponentProp,
	LazyNestedComponentProp = buildLazyNestedComponentProp,
	NestedComponentListProp = buildNestedComponentListProp,
	LazyNestedComponentListProp = buildLazyNestedComponentListProp,
	StringArrayProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseStringArray), -- inferred equivalent call
	IconProp = applyParser(buildDefaultProp, SduiParsers.parseIconProp_), -- inferred equivalent call
	GradientProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseGradient), -- inferred equivalent call
	ArrayOfStructProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseArrayOfStruct), -- inferred equivalent call
	ArrayOfFloatProp = if FFlagSduiSheetComponent then buildRepeatedProp else nil,
	ArrayOfPymkItemDataProp = if FFlagLuaAppSduiHomePageSupport
		then applyParser(buildDefaultProp, SduiClientBindingParsers.parsePymkItems) -- inferred equivalent call
		else nil,

	ActionProp = buildActionProp,
	TableProp = buildTableProp,
	ContainerProp = buildContainerProp,
	ArrayOfMenuItemProp = buildRepeatedProp,
	ArrayOfTabItemDataProp = if FFlagSduiTabs then buildRepeatedProp else nil,
	TabItemData = if FFlagSduiTabs then buildTableProp else nil,
	MenuItemProp = buildTableProp,
	MenuItem = buildTableProp,
	GenericShareLinkData = buildTableProp,
	ShareLinkFetchData = buildTableProp,
	ExperienceShareLinkPayload = buildTableProp,
	EventShareLinkPayload = buildTableProp,
	LandingPageShareLinkPayload = buildTableProp,
	MediaGallerySchema_MediaItemArrayProp = buildRepeatedProp,
	ArrayOfSystemBannerActionsProp = if FFlagSduiSystemBannerComponent then buildRepeatedProp else nil,
	SystemBannerActionProp = if FFlagSduiSystemBannerComponent then buildTableProp else nil,
	FoundationInternalNoticeLinkProp = buildTableProp,
	FoundationInternalNoticeLink = buildTableProp,
	FoundationIconConfigProp = buildTableProp,
	HoldActionConfigProp = buildTableProp,
	HoldActionConfig = buildTableProp,
	OpenPurchasePromptAction_ProductPayload = buildTableProp,
	OpenPurchasePromptAction_DisplayInfo = buildTableProp,
	OpenPurchasePromptAction_PurchaseOptions = buildTableProp,
	OpenPurchasePromptAction_PurchaseAnalyticsMetadata = buildTableProp,
	ArrayOfCatalogCategoryMenuItemProp = if FFlagSduiMarketplaceCatalogCategorySupport then buildRepeatedProp else nil,

	CatalogCategoryMenuItem = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,
	ArrayOfCategoryMenuButtonProp = if FFlagSduiMarketplaceCatalogCategorySupport then buildRepeatedProp else nil,

	CategoryMenuButtonProp = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,
	CategoryMenuButton = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,
	ArrayOfCatalogCategoryMenuTooltipInfoProp =
		if FFlagSduiMarketplaceCatalogCategorySupport then buildRepeatedProp else nil,

	CatalogCategoryMenuTooltipInfoProp = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,

	CatalogCategoryMenuTooltipInfo = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,

	ArrayOfTooltipInfoActionsProp = if FFlagSduiMarketplaceCatalogCategorySupport then buildRepeatedProp else nil,

	TooltipInfoActionPropsProp = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,
	TooltipInfoActionProps = if FFlagSduiMarketplaceCatalogCategorySupport then buildTableProp else nil,
	ArrayOfCatalogSortContentProp = if FFlagSduiMarketplaceCatalogSortSupport then buildRepeatedProp else nil,
	ArrayOfItemFooterProp = if FFlagSduiMarketplaceCatalogSortSupport then buildRepeatedProp else nil,
	CardStyleProp = if FFlagSduiMarketplaceCatalogSortSupport or FFlagSduiCatalogItemCard then buildTableProp else nil,

	AnalyticsDataField = buildDefaultProp,
	AutomaticSizeProp = createEngineEnumProtoBuilder(Enum.AutomaticSize, "AUTOMATIC_SIZE_"), -- inferred equivalent call
	TextTruncateProp = createEngineEnumProtoBuilder(Enum.TextTruncate, "TEXT_TRUNCATE_"), -- inferred equivalent call
	TextXAlignmentProp = createEngineEnumProtoBuilder(Enum.TextXAlignment, "TEXT_X_ALIGNMENT_"), -- inferred equivalent call
	TextYAlignmentProp = createEngineEnumProtoBuilder(Enum.TextYAlignment, "TEXT_Y_ALIGNMENT_"), -- inferred equivalent call
	UIFlexModeProp = createEngineEnumProtoBuilder(Enum.UIFlexMode, "UI_FLEX_MODE_"), -- inferred equivalent call
	ScaleTypeProp = createEngineEnumProtoBuilder(Enum.ScaleType, "SCALE_TYPE_"), -- inferred equivalent call
	ResamplerModeProp = createEngineEnumProtoBuilder(Enum.ResamplerMode, "RESAMPLER_MODE_"), -- inferred equivalent call
	SizeConstraintProp = createEngineEnumProtoBuilder(Enum.SizeConstraint, "SIZE_CONSTRAINT_"), -- inferred equivalent call
	SelectionBehaviorProp = createEngineEnumProtoBuilder(Enum.SelectionBehavior, "SELECTION_BEHAVIOR_"), -- inferred equivalent call
	KeyCodeProp = createEngineEnumProtoBuilder(Enum.KeyCode, "KEY_CODE_"), -- inferred equivalent call
	FocusNavActionsProp = applyParser(buildTableProp, SduiClientBindingParsers.parseFocusNavActions), -- inferred equivalent call
	ColorStyleProp = buildDefaultProp,
	UiScaledUDim2Prop = applyParser(buildDefaultProp, SduiClientBindingParsers.parseUiScaledUDim2), -- inferred equivalent call
	UiScaledUDimProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseUiScaledUDim), -- inferred equivalent call
	UiScaledFloatProp = applyParser(buildDefaultProp, SduiClientBindingParsers.parseUiScaledNumber), -- inferred equivalent call

	FillBehaviorProp = buildDefaultProp,
	InputSizeProp = buildDefaultProp,
	ListItemInputControlProp = if FFlagSduiListComponents then buildTableProp else nil,
	LaunchExperienceAction_ExperienceJoinData = buildTableProp,
	AvatarConfigProp = buildTableProp,
	ArrayOfAvatarProp = buildRepeatedProp,
}

local function getPropBuilder(key: string, flag: boolean?)
	if not key then
		error("Failed to find prop builder -- missing propDescriptorName")
	end
	local propBuilder = dict[key]
	if not propBuilder then
		if FFlagSduiExperimentalComponent and flag then
			error(`No prop builder registered under the name '{key}'`)
		end
		warn(`Could not find propBuilder for propDescriptorName {key}. Using default.`)
		propBuilder = buildDefaultProp
	end
	return propBuilder
end

return getPropBuilder