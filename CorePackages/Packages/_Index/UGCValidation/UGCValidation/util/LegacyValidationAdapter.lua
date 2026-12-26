local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local ValidationManager = require(Package.validationSystem.ValidationManager)

local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local LegacyValidationAdapter = {}

LegacyValidationAdapter.LegacyValidator = "LegacyValidator"

local function fallbackLocalizationFunction(p, relevantSourceStrings)
	local text = if relevantSourceStrings then relevantSourceStrings[p.key] else nil

	if text == nil then
		local parts = p.key:split(".")
		local part = parts[#parts]
		text = ErrorSourceStrings.Values[part]
	end

	if text == nil then
		return p.key
	end

	local list = {}
	local chars
	for i = 1, #text do
		local char = string.sub(text, i, i)
		if char == "{" then
			chars = {}
		elseif char == "}" then
			if chars ~= nil then
				local text2 = table.concat(chars)

				if p.params[text2] ~= nil then
					table.insert(list, tostring(p.params[text2]))
				end
				chars = nil
			end
		elseif chars ~= nil then
			table.insert(chars, char)
		else
			table.insert(list, char)
		end
	end

	return table.concat(list)
end

function LegacyValidationAdapter.getPrecomputedEditables(editableMeshes, editableImages)
	local list = { {}, {} }
	local list2 = { editableMeshes, editableImages }
	for k, item in list2 do
		for k2, v in item do
			for k3, v2 in v do
				pcall(function()
					local entry = k2[k3]
					if entry ~= nil and entry ~= "" then
						list[k][entry] = v2.instance
					end
				end)
			end
		end
	end

	return list[1], list[2]
end

local function fetchString(localizationCallback, p, relevantSourceStrings)
	if p.key == LegacyValidationAdapter.LegacyValidator then
		return p.params.Message or ""
	end

	local success, result
	if localizationCallback then
		success, result = pcall(function()
			return localizationCallback(p)
		end)
	end

	if success and result ~= p.key then
		return result
	end
	return fallbackLocalizationFunction(p, relevantSourceStrings)
end

function LegacyValidationAdapter.combineResultsIntoLegacy(flag: boolean, p, data, localizationCallback)
	local list = p
	local pass = flag and data.pass

	if next(data.failureMap) ~= nil then
		if list == nil then
			list = {}
		end
		for _, failure in data.failureMap do
			for _, v in failure do
				table.insert(
					list,
					fetchString(localizationCallback, {
						key = v.failureStringKey,
						params = v.failureStringParams,
					}, data.relevantSourceStrings)
				)
			end
		end
	end

	if not pass and (list == nil or #list == 0) then
		if list == nil then
			list = {}
		end

		table.insert(
			list,
			fetchString(localizationCallback, {
				key = ErrorSourceStrings.Keys.InternalError,
				params = { ValidationJobId = data.validationJobId },
			}, data.relevantSourceStrings)
		)
	end

	return pass, list
end

function LegacyValidationAdapter.mergeLegacyIntoModern(flag: boolean, messages, state)
	state.pass = state.pass and flag

	if messages and #messages > 0 then
		local list = {}
		for _, message in messages do
			if message ~= "" then
				table.insert(list, {
					failureStringKey = LegacyValidationAdapter.LegacyValidator,
					failureStringParams = { Message = message },
					instancePath = "",
				})
			end
		end
		if #list > 0 then
			state.failureMap[LegacyValidationAdapter.LegacyValidator] = list
			state.numFailures += #list
		end
	end
end

function LegacyValidationAdapter.studioRFUAssetValidation(data, telemetryBundleId: string, flag: boolean, p)
	local studioPluginName = "Toolbox"
	local enforceShadowValidations = data.bypassFlags and data.bypassFlags.enforceShadowValidations or false

	if data.bypassFlags and data.bypassFlags.studioPluginName then
		studioPluginName = data.bypassFlags.studioPluginName
	end

	local precomputedEditables, preloadedEditableImages = LegacyValidationAdapter.getPrecomputedEditables(
		data.editableMeshes or {},
		data.editableImages or {}
	)
	local data2 = ValidationManager.ValidateAsset(data.instances, data.assetTypeEnum, {
		source = studioPluginName,
		enforceR15FolderStructure = data.requireAllFolders or false,
		enforceShadowValidations = enforceShadowValidations,
		telemetryBundleId = telemetryBundleId,
		preloadedEditableMeshes = precomputedEditables,
		preloadedEditableImages = preloadedEditableImages,
		backendConfigs = if data.restrictedUserIds then { restrictedUserIds = data.restrictedUserIds } else nil,

		iecConfigs = if data.token
			then {
				token = data.token,
				universeId = data.universeId,
			}
			else nil,
	})

	return LegacyValidationAdapter.combineResultsIntoLegacy(
		flag,
		p,
		data2,
		if data.bypassFlags ~= nil then data.bypassFlags.localizationCallback else nil
	)
end

function LegacyValidationAdapter.studioRFUBundleValidation(p, p2, data, telemetryBundleId: string, flag: boolean, p3)
	local studioPluginName = "Toolbox"
	if data.bypassFlags and data.bypassFlags.studioPluginName then
		studioPluginName = data.bypassFlags.studioPluginName
	end

	local enforceShadowValidations = data.bypassFlags and data.bypassFlags.enforceShadowValidations or false

	local precomputedEditables, preloadedEditableImages = LegacyValidationAdapter.getPrecomputedEditables(
		data.editableMeshes or {},
		data.editableImages or {}
	)
	local data2 = ValidationManager.ValidateFinalizedBundle(p, p2, {
		source = studioPluginName,
		enforceR15FolderStructure = data.requireAllFolders or false,
		enforceShadowValidations = enforceShadowValidations,
		telemetryBundleId = telemetryBundleId,
		preloadedEditableMeshes = precomputedEditables,
		preloadedEditableImages = preloadedEditableImages,
		backendConfigs = if data.restrictedUserIds then { restrictedUserIds = data.restrictedUserIds } else nil,

		iecConfigs = if data.token
			then {
				token = data.token,
				universeId = data.universeId,
			}
			else nil,
	})

	assert(data.bypassFlags)
	assert(data.bypassFlags.localizationCallback)
	return LegacyValidationAdapter.combineResultsIntoLegacy(
		flag,
		p3,
		data2,
		if data.bypassFlags ~= nil then data.bypassFlags.localizationCallback else nil
	)
end

return LegacyValidationAdapter