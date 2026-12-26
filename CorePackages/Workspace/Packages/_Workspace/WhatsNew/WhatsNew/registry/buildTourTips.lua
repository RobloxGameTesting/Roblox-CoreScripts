local WhatsNew = script:FindFirstAncestor("WhatsNew")
local Constants = require(WhatsNew.Constants)
local FFlagWhatsNewCompleteOnOpenAction = require(WhatsNew.Flags.FFlagWhatsNewCompleteOnOpenAction)
local Types = require(WhatsNew.Types)
local DeriveResolvedFields = require(script.Parent.DeriveResolvedFields)

local function appendWarning(warnings, p: string, p2: string) -- 2 equivalent calls inferred from this helper
	if warnings == nil then
		return
	end
	table.insert(warnings, `{p}:{p2}`)
end

local function createBuildContext(document, deps, screenScopeId: string, tourType, warnings) -- 1 equivalent call inferred from this helper
	return {
		document = document,
		deps = deps,
		screenScopeId = screenScopeId,
		tourType = tourType,
		warnings = warnings,
		constants = document.constants,
		scopeTours = document.scopeTours,
	}
end

local function filterEntriesInSubtree(items, buildContext)
	local result = {}
	for _, item in items do
		if DeriveResolvedFields.isEntryInScopeSubtree(item, buildContext.screenScopeId, buildContext.scopeTours) then
			table.insert(result, item)
		end
	end
	return result
end

local function groupEntriesByScopeId(filteredEntries)
	local result = {}
	for _, filteredEntry in filteredEntries do
		local list = result[filteredEntry.scopeId]
		if list == nil then
			list = {}
			result[filteredEntry.scopeId] = list
		end
		table.insert(list, filteredEntry)
	end
	return result
end

local function collectRelevantScopeIds(screenScopeId: string, items, scopeTours)
	local set = { [screenScopeId] = true }

	local function addAncestorChain(p: string)
		local v = p
		while v ~= nil and not set[v] do
			set[v] = true
			if v == screenScopeId then
				break
			end
			local scopeTour = scopeTours[v]
			v = if scopeTour then scopeTour.parentScopeId else nil
		end
	end

	for k in items do
		addAncestorChain(k)
	end

	local relevantScopeIds = {}
	for relevantScopeId in set do
		table.insert(relevantScopeIds, relevantScopeId)
	end
	return relevantScopeIds
end

local function buildEmptyScopeTree(relevantScopeIds, scopeTours)
	local emptyScopeTree = {}
	for _, id in relevantScopeIds do
		local scopeTour = scopeTours[id]
		emptyScopeTree[id] = {
			id = id,
			parentScopeId = if scopeTour then scopeTour.parentScopeId else nil,
			tourTips = {},
		}
	end
	return emptyScopeTree
end

local function tryConsumeSteps(p, amount: number): boolean -- 2 equivalent calls inferred from this helper
	if p.globalRemaining < amount then
		return false
	end
	p.globalRemaining -= amount
	return true
end

local function markTruncated(p, warnings, screenScopeId: string) -- 2 equivalent calls inferred from this helper
	if p.truncated then
		return
	end
	p.truncated = true
	appendWarning(warnings, Constants.WarningCodes.TOUR_TIPS_TRUNCATED, screenScopeId) -- inferred equivalent call
end

local function getScopePathFromScreen(scopeId: string, screenScopeId: string, scopeTours)
	local scopePath = {}
	local currentScopeId = scopeId
	while currentScopeId ~= nil do
		table.insert(scopePath, 1, currentScopeId)
		if currentScopeId == screenScopeId then
			break
		end
		local scopeTour = scopeTours[currentScopeId]
		currentScopeId = if scopeTour then scopeTour.parentScopeId else nil
	end
	return scopePath
end

local function entryToTourTip(entryDisplay, filteredEntry)
	return {
		id = entryDisplay.id,
		scopeId = entryDisplay.scopeId,
		title = entryDisplay.title,
		text = entryDisplay.text,
		icon = entryDisplay.icon,
		enabled = entryDisplay.enabled,
		publishedTime = entryDisplay.publishedTime,
		disabledTime = entryDisplay.disabledTime,
		expired = entryDisplay.expired,
		seen = entryDisplay.seen,
		optOutCount = entryDisplay.optOutCount,
		adopted = entryDisplay.adopted,
		toShow = entryDisplay.toShow,
		anchorId = filteredEntry.anchorId,
		completeOnOpenActionKey =
			if FFlagWhatsNewCompleteOnOpenAction then filteredEntry.completeOnOpenActionKey else nil,
		stepCount = 1,
		side = filteredEntry.side,
		align = filteredEntry.align,
	}
end

local function buildNestedGatewayTip(scopeTour, scope, labels)
	local openActionKey = scopeTour.openActionKey or ""
	local closeActionKey = scopeTour.closeActionKey or ""
	local anchorId = scopeTour.anchorId or ""

	return {
		id = `gateway:{scopeTour.id}`,
		scopeId = scopeTour.parentScopeId or scopeTour.id,
		title = labels.title,
		text = labels.text,
		icon = nil,
		enabled = true,
		publishedTime = nil,
		disabledTime = nil,
		expired = false,
		seen = nil,
		optOutCount = 0,
		adopted = false,
		toShow = true,
		anchorId = anchorId,
		stepCount = 1,
		side = scopeTour.side,
		align = scopeTour.align,
		gateway = {
			openActionKey = openActionKey,
			closeActionKey = closeActionKey,
			scope = scope,
		},
	}
end

local function addPlainTipToScope(scopeId: string, tourTip, emptyScopeTree, _, p, buildContext): boolean -- 1 equivalent call inferred from this helper
	if not tryConsumeSteps(p, 1) then -- inferred equivalent call
		markTruncated(p, buildContext.warnings, buildContext.screenScopeId) -- inferred equivalent call
		return false
	end

	table.insert(emptyScopeTree[scopeId].tourTips, tourTip)
	return true
end

local function ensureNestedGateway(parentScopeId: string, key: string, emptyScopeTree, dict, p, data): boolean
	if dict[key] ~= nil then
		return true
	end

	local scopeTour = data.scopeTours[key]
	if scopeTour == nil then
		return false
	elseif not tryConsumeSteps(p, 1) then -- inferred equivalent call
		markTruncated(p, data.warnings, data.screenScopeId) -- inferred equivalent call
		return false
	end

	local labels = DeriveResolvedFields.getLabels(scopeTour, data.tourType)
	if not DeriveResolvedFields.hasLabels(labels) then
		appendWarning(data.warnings, Constants.WarningCodes.GATEWAY_COPY_FALLBACK, key) -- inferred equivalent call
	end

	local scope = emptyScopeTree[key]
	local nestedGatewayTip = buildNestedGatewayTip(scopeTour, scope, labels)
	table.insert(emptyScopeTree[parentScopeId].tourTips, nestedGatewayTip)
	dict[key] = {
		parentScopeId = parentScopeId,
		tip = nestedGatewayTip,
	}
	return true
end

local function ensureScopeChainForEntry(scopeId: string, emptyScopeTree, p, p2, buildContext): boolean
	local scopePath = getScopePathFromScreen(scopeId, buildContext.screenScopeId, buildContext.scopeTours)
	for i = 1, #scopePath - 1 do
		local parentScopeId = scopePath[i]
		local entry = scopePath[i + 1]
		if not ensureNestedGateway(parentScopeId, entry, emptyScopeTree, p, p2, buildContext) then
			return false
		end
	end
	return true
end

local function buildScopeTourForScreen(buildContext, items)
	local scopeTour = buildContext.scopeTours[buildContext.screenScopeId]
	local parentScopeId = if scopeTour then scopeTour.parentScopeId else nil
	local maxTourTips = buildContext.constants.maxTourTips

	local filteredEntries = filterEntriesInSubtree(items, buildContext)
	local result = groupEntriesByScopeId(filteredEntries)
	local relevantScopeIds = collectRelevantScopeIds(buildContext.screenScopeId, result, buildContext.scopeTours)
	local emptyScopeTree = buildEmptyScopeTree(relevantScopeIds, buildContext.scopeTours)
	local v = {
		globalRemaining = maxTourTips,
		truncated = false,
	}
	local v2 = {}

	for _, filteredEntry in filteredEntries do
		local entryDisplay = DeriveResolvedFields.deriveEntryDisplay(
			filteredEntry,
			buildContext.tourType,
			buildContext.deps
		)
		if not entryDisplay.toShow then
			continue
		end
		if not ensureScopeChainForEntry(filteredEntry.scopeId, emptyScopeTree, v2, v, buildContext) then
			continue
		end

		local tourTip = entryToTourTip(entryDisplay, filteredEntry)
		addPlainTipToScope(filteredEntry.scopeId, tourTip, emptyScopeTree, nil, v, buildContext) -- inferred equivalent call
	end

	local scope = emptyScopeTree[buildContext.screenScopeId]
	if scope == nil then
		return {
			scope = {
				id = buildContext.screenScopeId,
				parentScopeId = parentScopeId,
				tourTips = {},
			},
			truncated = false,
			globalTotalSteps = 0,
		}
	end

	return {
		scope = scope,
		truncated = v.truncated,
		globalTotalSteps = DeriveResolvedFields.countScopeSteps(scope),
	}
end

local function buildTourTips(document, deps, screenScopeId: string, tourType, items, warnings)
	local buildContext = createBuildContext(document, deps, screenScopeId, tourType, warnings) -- inferred equivalent call
	return buildScopeTourForScreen(buildContext, items)
end

return buildTourTips