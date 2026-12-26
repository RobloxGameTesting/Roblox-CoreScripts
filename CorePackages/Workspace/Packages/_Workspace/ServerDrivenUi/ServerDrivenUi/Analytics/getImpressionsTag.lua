local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local UnifiedLogging = require(parent.UnifiedLogging)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors

local function getImpressionsTag(p: number, p2, data, name: string?): string
	local v
	local collectionComponentType
	if p2 then
		v = p2.collectionId
		collectionComponentType = p2.collectionComponentType
		if not collectionComponentType then
			data.dependencies.logger.reportError(
				SduiErrors.SduiErrorType.GetImpressionsTagMissingCollectionComponentType,
				{ name = name },
				data.appPage
			)
		end
		if not v then
			data.dependencies.logger.reportError(
				SduiErrors.SduiErrorType.GetImpressionsTagMissingCollectionId,
				{ name = name },
				data.appPage
			)
		end
	else
		data.dependencies.logger.reportError(
			SduiErrors.SduiErrorType.GetImpressionsTagMissingCollectionData,
			{ name = name },
			data.appPage
		)
	end

	v = v or -1

	local routeName = data.routeName or data.appPage

	return `{name}_{collectionComponentType}_{routeName}_{v}_{p}`
end

return getImpressionsTag