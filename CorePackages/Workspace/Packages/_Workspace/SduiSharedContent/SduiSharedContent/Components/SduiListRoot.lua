local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local addSduiErrorContextFields = SduiCoreSystem.addSduiErrorContextFields

local List = Foundation.List
local InputSize = Foundation.Enums.InputSize

local v = table.freeze({})

local function SduiListRoot(props)
	local children = {}
	for k, componentConfig in props.items or v do
		local componentType = SduiBuilder.getComponentType(componentConfig, props.sduiContext)
		if componentType then
			local sduiComponentWrapper = getSduiComponentWrapper(componentConfig)

			children[`Item_{k}_{componentType}`] = React.createElement(sduiComponentWrapper, {
				LayoutOrder = k,
				componentConfig = componentConfig,
				sduiContext = props.sduiContext,
				extraLocalProps = {
					index = k,
					layoutOrder = k,
				},
				debugName = if props.debugName then `{props.debugName}.Item_{k}` else `Item_{k}`,
				localAnalyticsData = {
					itemPosition = k,
					itemComponentType = componentType,
					componentType = componentType,
				},
			})
		else
			local v2 = {
				name = props.debugName,
				message = `Nil componentType in SduiListRoot at index {k}`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v2, componentConfig.errorContext)
			end
			props.sduiContext.dependencies.logger.reportError(
				SduiErrors.SduiErrorType.NilComponentType,
				v2,
				props.sduiContext.appPage
			)
		end
	end

	local hasDivider = props.hasDivider ~= false and {
		hasDivider = true,
		isInset = props.isInset ~= false,
	}
	local isContained
	if props.isContained then
		isContained = true
	else
		isContained = {
			isContained = false,
			hasMargin = props.hasMargin ~= false,
		}
	end

	return React.createElement(List.Root, {
		size = props.size or InputSize.Medium,
		hasDivider = hasDivider,
		isContained = isContained,
		LayoutOrder = props.layoutOrder,
		testId = props.testId,
	}, children)
end

return React.memo(SduiListRoot)