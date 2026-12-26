local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiComponentType = SduiCoreSystem.SduiComponentType
local SduiParsers = SduiCoreSystem.SduiParsers
local t = require(parent.t)

local parseBooleanProp_ = SduiParsers.parseBooleanProp_
local parseCallbackProp_ = SduiParsers.parseCallbackProp_
local parseColorTokenProp_ = SduiParsers.parseColorTokenProp_
local parseIconProp_ = SduiParsers.parseIconProp_
local parseIntegerProp_ = SduiParsers.parseIntegerProp_
local parseNumberProp_ = SduiParsers.parseNumberProp_
local parseStringProp_ = SduiParsers.parseStringProp_
local parseUDimProp_ = SduiParsers.parseUDimProp_
local parseUDim2Prop_ = SduiParsers.parseUDim2Prop_
local parseVector2Prop_ = SduiParsers.parseVector2Prop_
local getLuaTableEnumParser = SduiParsers.getLuaTableEnumParser

local FFlagSduiCheckboxComponent = require(SduiFoundation.Flags.FFlagSduiCheckboxComponent)
local FFlagSduiFoundationFloatingBanner = require(SduiFoundation.Flags.FFlagSduiFoundationFloatingBanner)
local FFlagSduiFoundationRating = require(SduiFoundation.Flags.FFlagSduiFoundationRating)
local FFlagSduiFoundationStatusBadge = require(SduiFoundation.Flags.FFlagSduiFoundationStatusBadge)
local FFlagSduiFoundationStatusIndicator = require(SduiFoundation.Flags.FFlagSduiFoundationStatusIndicator)
local FFlagMigrateSduiButton = require(parent.SharedFlags).FFlagMigrateSduiButton
local FFlagMigrateSduiChip = require(parent.SharedFlags).FFlagMigrateSduiChip
local FFlagMigrateSduiIcon = require(parent.SharedFlags).FFlagMigrateSduiIcon
local FFlagMigrateSduiSkeleton = require(parent.SharedFlags).FFlagMigrateSduiSkeleton
local FFlagSduiChipAccessoryProps = require(parent.SharedFlags).FFlagSduiChipAccessoryProps
local FFlagSduiTabs = require(parent.SharedFlags).FFlagSduiTabs

local function getComponentDefinitions()
	local componentDefinitions = {}
	componentDefinitions[SduiComponentType.Button] = if FFlagMigrateSduiButton
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiButton)
			end,

			propParsers = {
				anchorPoint = parseVector2Prop_,
				cursorType = getLuaTableEnumParser(Foundation.Enums.CursorType, "string"),
				fillBehavior = getLuaTableEnumParser(Foundation.Enums.FillBehavior, "string"),
				icon = parseIconProp_,
				inputDelay = parseNumberProp_,
				isDisabled = parseBooleanProp_,
				isLoading = parseBooleanProp_,
				layoutOrder = parseIntegerProp_,
				onActivated = parseCallbackProp_,
				position = parseUDim2Prop_,
				selectable = parseBooleanProp_,
				size = getLuaTableEnumParser(Foundation.Enums.InputSize, "string"),
				tag = parseStringProp_,
				testId = parseStringProp_,
				text = parseStringProp_,
				variant = getLuaTableEnumParser(Foundation.Enums.ButtonVariant, "string"),
				visible = parseBooleanProp_,
				width = parseUDimProp_,
				zIndex = parseNumberProp_,
			},
		}
		else nil

	componentDefinitions[SduiComponentType.Checkbox] = if FFlagSduiCheckboxComponent
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiCheckbox)
			end,
		}
		else nil

	local chip = SduiComponentType.Chip
	local componentDefinition

	if FFlagMigrateSduiChip then
		componentDefinition = {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiChip)
			end,

			propParsers = {
				anchorPoint = parseVector2Prop_,
				layoutOrder = parseIntegerProp_,
				position = parseUDim2Prop_,
				text = parseStringProp_,
				leadingIconName = parseStringProp_,
				leadingIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
				leadingIsCircular = parseBooleanProp_,
				leadingOnActivated = parseCallbackProp_,
				trailingIconName = parseStringProp_,
				trailingIconVariant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
				trailingIsCircular = parseBooleanProp_,
				trailingOnActivated = parseCallbackProp_,
				onActivated = parseCallbackProp_,
				isChecked = parseBooleanProp_,
				size = getLuaTableEnumParser(Foundation.Enums.ChipSize, "string"),
			},
			propInterface = if FFlagSduiChipAccessoryProps
				then {
					leading = t.optional(t.table),
					trailing = t.optional(t.table),
				}
				else nil,
		}
	else
		componentDefinition = nil
	end

	componentDefinitions[chip] = componentDefinition

	componentDefinitions[SduiComponentType.FloatingBanner] = if FFlagSduiFoundationFloatingBanner
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiFloatingBanner)
			end,
		}
		else nil

	componentDefinitions[SduiComponentType.Icon] = if FFlagMigrateSduiIcon
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiIcon)
			end,

			propParsers = {
				name = getLuaTableEnumParser(Foundation.Enums.IconName, "string"),
				style = parseColorTokenProp_,
				size = getLuaTableEnumParser(Foundation.Enums.IconSize, "string"),
				variant = getLuaTableEnumParser(Foundation.Enums.IconVariant, "string"),
				anchorPoint = parseVector2Prop_,
				layoutOrder = parseIntegerProp_,
				position = parseUDim2Prop_,
				visible = parseBooleanProp_,
				zIndex = parseNumberProp_,
				testId = parseStringProp_,
			},
		}
		else nil

	componentDefinitions[SduiComponentType.Rating] = if FFlagSduiFoundationRating
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiRating)
			end,
		}
		else nil

	componentDefinitions[SduiComponentType.Skeleton] = if FFlagMigrateSduiSkeleton
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiSkeleton)
			end,
		}
		else nil

	componentDefinitions[SduiComponentType.StatusBadge] = if FFlagSduiFoundationStatusBadge
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiStatusBadge)
			end,
		}
		else nil

	componentDefinitions[SduiComponentType.StatusIndicator] = if FFlagSduiFoundationStatusIndicator
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiStatusIndicator)
			end,
		}
		else nil

	componentDefinitions[SduiComponentType.Tabs] = if FFlagSduiTabs
		then {
			getLazyComponent = function()
				return require(SduiFoundation.Components.SduiTabs)
			end,
		}
		else nil
	return componentDefinitions
end

return getComponentDefinitions