local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Foundation = require(parent.Foundation)
local httpCanceller = require(parent.Http).NetworkLayers.HttpCanceller
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiPageEntrySnackbarStore = require(parent.SduiSharedUtilities).getSduiPageEntrySnackbarStore
local UserSignals = require(parent.UserSignals)

local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getSduiClientPageScope = SduiCoreSystem.getSduiClientPageScope
local getStringParam = SduiCoreSystem.SduiActionParams.getStringParam
local PostSendUserSignals = UserSignals.PostSendUserSignals
local UserSignalTypes = UserSignals.UserSignalTypes

local byConfigKey = {}
local currentSession = httpCanceller.currentSession()

local function showErrorSnackbar(data, configKey: string)
	getSduiPageEntrySnackbarStore().show(configKey, {
		title = data.dependencies.localization:Format("Feature.Toast.NetworkingError.SomethingIsWrong"),
		icon = Foundation.Enums.IconName.TriangleExclamation,
	})
end

local function reportError(data, p, message: string, propName: string?) -- 6 equivalent calls inferred from this helper
	data.dependencies.logger.reportError(p, {
		name = SduiActionType.SubmitInterestTags,
		message = message,
		propName = propName,
	}, data.appPage)
end

local function getTagIds(tagIds)
	local tagIds2 = {}
	if typeof(tagIds) ~= "table" then
		return tagIds2
	end

	for _, tagId in ipairs(tagIds) do
		if typeof(tagId) == "string" and tagId ~= "" then
			table.insert(tagIds2, tagId)
		end
	end
	return tagIds2
end

local function withoutTagIds(tagIds, tagIdSet)
	local tagIds2 = {}
	for _, tagId in tagIds do
		if not tagIdSet[tagId] then
			table.insert(tagIds2, tagId)
		end
	end
	return tagIds2
end

local function isAllSuccess(p, count: number): boolean
	local responseBody = if typeof(p) == "table" then p.responseBody else nil
	local userSignalEventsResponse
	if typeof(responseBody) == "table" then
		userSignalEventsResponse = responseBody.userSignalEventsResponse
	end

	if typeof(userSignalEventsResponse) ~= "table" then
		return false
	end

	if #userSignalEventsResponse ~= count then
		return false
	end
	for i = 1, count do
		local entry = userSignalEventsResponse[i]
		if typeof(entry) ~= "table" or entry.statusCode ~= "Success" then
			return false
		end
	end
	return true
end

local function SduiSubmitInterestTagsAction(p, _, data)
	local actionParams = if p then p.actionParams else nil
	if actionParams == nil then
		reportError(data, SduiErrorType.InvalidActionParams, "Missing actionParams") -- inferred equivalent call
		return
	end

	local stringParam = getStringParam(actionParams, "formId")
	if stringParam == nil or stringParam == "" then
		reportError(data, SduiErrorType.InvalidActionParams, "Missing actionParam: formId", "formId") -- inferred equivalent call
		return
	end

	local configKey = data.configKey
	if configKey == nil then
		reportError(data, SduiErrorType.FailedToExecuteAction, "Missing sduiContext.configKey") -- inferred equivalent call
		return
	end

	local currentSession2 = httpCanceller.currentSession()
	if currentSession ~= currentSession2 then
		byConfigKey = {}
		currentSession = currentSession2
	end
	local entry = byConfigKey[configKey]
	if entry and entry[stringParam] then
		return
	end

	local tagIds = getTagIds(actionParams.likedTagIds)
	local tagIds2 = getTagIds(actionParams.dislikedTagIds)

	if #tagIds == 0 and #tagIds2 == 0 then
		return
	end

	local appPage = data.appPage
	if appPage == nil or appPage == "" then
		reportError(data, SduiErrorType.FailedToExecuteAction, "Missing sduiContext.appPage") -- inferred equivalent call
		showErrorSnackbar(data, configKey)
		return
	end

	local tagIdSet = {}
	for _, tagId in tagIds2 do
		tagIdSet[tagId] = true
	end
	local tagIdSet2 = {}
	for _, tagId in tagIds do
		if tagIdSet[tagId] then
			tagIdSet2[tagId] = true
		end
	end
	if next(tagIdSet2) ~= nil then
		reportError(data, SduiErrorType.InvalidActionParams, "Interest tags are both liked and disliked") -- inferred equivalent call
		tagIds = withoutTagIds(tagIds, tagIdSet2)
		tagIds2 = withoutTagIds(tagIds2, tagIdSet2)
	end

	local signalEntity = {
		id = stringParam,
		assetType = UserSignalTypes.AssetType.InterestTag,
		signalOrigin = { productSurface = appPage },
	}
	local list = {}
	local function addEvent(listStringValue, signalType)
		if #listStringValue > 0 then
			table.insert(list, {
				signalValue = { listStringValue = listStringValue },
				signalEntity = signalEntity,
				signalValueType = UserSignalTypes.SignalValueType.ListString,
				signalType = signalType,
			})
		end
	end
	addEvent(tagIds, UserSignalTypes.SignalType.InterestTagLike)
	addEvent(tagIds2, UserSignalTypes.SignalType.InterestTagDislike)

	if #list == 0 then
		return
	end

	local sduiClientPageScope = getSduiClientPageScope(configKey)
	local stringParam2 = getStringParam(actionParams, "successFieldName")
	local function setSuccess(success: string?) -- 2 equivalent calls inferred from this helper
		if stringParam2 ~= nil and stringParam2 ~= "" then
			sduiClientPageScope.set(stringParam2, success)
		end
	end

	local v = entry or {}
	byConfigKey[configKey] = v
	v[stringParam] = true
	local function clearPending() -- 2 equivalent calls inferred from this helper
		v[stringParam] = nil
		if next(v) == nil then
			byConfigKey[configKey] = nil
		end
	end

	local function onFailure(result) -- 2 equivalent calls inferred from this helper
		if currentSession2 ~= httpCanceller.currentSession() then
			return
		end
		clearPending() -- inferred equivalent call
		showErrorSnackbar(data, configKey)
		reportError(data, SduiErrorType.ActionNetworkRequestFailed, tostring(result)) -- inferred equivalent call
	end
	setSuccess(nil) -- inferred equivalent call

	local success, result = pcall(function()
		PostSendUserSignals(data.dependencies.networking, list):andThen(function(p)
			if currentSession2 ~= httpCanceller.currentSession() then
				return
			end
			if isAllSuccess(p, #list) then
				setSuccess("true") -- inferred equivalent call
				clearPending() -- inferred equivalent call
			else
				onFailure("User signal response was incomplete or an event was rejected") -- inferred equivalent call
			end
		end):catch(onFailure)
	end)

	if not success then
		onFailure(result) -- inferred equivalent call
	end
end

return SduiSubmitInterestTagsAction