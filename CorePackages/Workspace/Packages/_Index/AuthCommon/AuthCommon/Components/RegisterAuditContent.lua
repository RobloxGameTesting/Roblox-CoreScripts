local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)

local useMemo = React.useMemo

local AuditContentContext = require(AuthCommon.Stores.AuditContentContext.AuditContentContext)
local useCapturedAuditContent = AuditContentContext.useCapturedAuditContent

local GetFFlagEnableAuditSystem = require(AuthCommon.Flags.GetFFlagEnableAuditSystem)

local function parseTranslationKey(translationKey: string)
	if not translationKey or translationKey == "" then
		return "", ""
	end
	local parts = string.split(translationKey, ".")
	if #parts >= 3 then
		local text = parts[1] .. "." .. parts[2]
		local parts2 = {}
		for i = 3, #parts do
			table.insert(parts2, parts[i])
		end
		local text2 = table.concat(parts2, ".")
		return text, text2
	end

	return "", translationKey
end

local function RegisterAuditContent(node)
	if not GetFFlagEnableAuditSystem() then
		return nil
	end

	local translationKey = node.translationKey
	local translatedSourceString = node.translatedSourceString
	local parameters = node.parameters

	local result = useMemo(function()
		if not translationKey or not translatedSourceString then
			return nil
		end

		local translationNamespace, translationKey2 = parseTranslationKey(translationKey)

		if translationNamespace == "" then
			return nil
		end

		return {
			translationKey = translationKey2,
			translationNamespace = translationNamespace,
			translatedSourceString = translatedSourceString,
			parameters = parameters,
		}
	end, { translationKey, translatedSourceString, parameters })

	useCapturedAuditContent(translationKey, result)

	return nil
end

return RegisterAuditContent