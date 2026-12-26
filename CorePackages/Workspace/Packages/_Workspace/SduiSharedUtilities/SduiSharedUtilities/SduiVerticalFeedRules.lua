local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local AppNavBar = require(parent.AppNavBar)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local addSduiErrorContextFields = SduiCoreSystem.addSduiErrorContextFields
local SharedFlags = require(parent.SharedFlags)
local FFlagSduiErrorPaths = SharedFlags.FFlagSduiErrorPaths
local FFlagSduiFeedDebugNameWithImpressionsTag = SharedFlags.FFlagSduiFeedDebugNameWithImpressionsTag
local FFlagSduiPageListContent = SharedFlags.FFlagSduiPageListContent

local v = {}

local SduiVerticalFeedRules = {}

SduiVerticalFeedRules.DEFAULT_BOTTOM_PADDING = 80

function SduiVerticalFeedRules.getChildComponentType(p, p2)
	local childComponentType = findAnalyticsField("componentType", p.analyticsData or v)
	if not childComponentType then
		if p2.templateRegistry ~= nil or not FFlagSduiPageListContent then
			childComponentType = SduiBuilder.getComponentType(p, p2)
		else
			childComponentType = p.componentType
		end
	end

	return childComponentType
end

function SduiVerticalFeedRules.reportChildWithoutComponentType(p, componentType: string, name: string, p2: number, p3)
	local v = {
		componentType = componentType,
		name = name,
		message = `Nil componentType in {componentType} at index {p2}`,
	}
	if FFlagSduiErrorPaths then
		addSduiErrorContextFields(v, p3.errorContext)
	end
	p.dependencies.logger.reportError(
		SduiErrors.SduiErrorType.NilComponentType,
		v,
		p.appPage
	)
end

function SduiVerticalFeedRules.getChildKey(p: string, p2: number, p3): string
	return `{p}{p2}_{p3}`
end

function SduiVerticalFeedRules.getChildDebugName(message: string, kind: string?): string
	if FFlagSduiFeedDebugNameWithImpressionsTag and kind ~= nil and kind ~= "" then
		return `{message}_{kind}`
	end
	return message
end

function SduiVerticalFeedRules.getChildLocalAnalyticsData(p: number, p2)
	return {
		feedItemPosition = p,
		itemComponentType = p2,
		componentType = p2,
		collectionPosition = p,
	}
end

function SduiVerticalFeedRules.getChildLayoutOrder(p, p2: number)
	return if p.props and p.props.layoutOrder ~= nil then p.props.layoutOrder else p2
end

function SduiVerticalFeedRules.getChildZIndex(p, p2: number)
	return if p.props and p.props.zIndex ~= nil then p.props.zIndex else -p2
end

function SduiVerticalFeedRules.getSelectionBehaviors(p, p2, p3)
	local v = p2
	if not v then
		if p == AppNavBar.Placement.Left then
			v = Enum.SelectionBehavior.Escape
		else
			v = Enum.SelectionBehavior.Stop
		end
	end

	return v, p3 or Enum.SelectionBehavior.Stop
end

return SduiVerticalFeedRules