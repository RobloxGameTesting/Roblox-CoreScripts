local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local getGroupSduiPageConfig = require(script.Parent.getGroupSduiPageConfig)
local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane

local presentations = table.freeze({
	expanded = "GROUP_SIDEBAR_PRESENTATION_EXPANDED",
	compactTouch = "GROUP_SIDEBAR_PRESENTATION_COMPACT_TOUCH",
})

local functions = table.freeze({
	getDecodedResponse = function()
		return nil
	end,
})

local function fetchGroupSduiPage(data, loadTimer, flag: boolean?, staleTimeSec: number?)
	local page = getGroupSduiPageConfig.pages[data.page]

	local ServiceContractsProto = require(parent.ServiceContractsProto)

	local group = ServiceContractsProto.apppageplatform.groups[page.protoModule]
	local protoMessage = group[`{page.protoMessage}Request`]
	local state = {
		group_id = data.groupId,
		client_capabilities = SduiSharedUtilities.SduiCapabilities.buildClientCapabilities(),

		cached_roblox_component_to_template_id = SduiSharedUtilities.getSduiTemplateStore().getCachedRobloxComponentToTemplateId(data.surfaceKey),
	}
	if page.hasPresentation then
		state.presentation = presentations[data.presentation or "expanded"]
	end
	if page.pagesMembers then
		state.role_set_id = data.roleSetId

		state.config_key = data.configKey
		state.surface_key = data.surfaceKey
	end

	local sduiApiStorePostConfigContentType = SduiSharedUtilities.SduiApiStorePostConfigContentType
	local body = protoMessage.new(state)

	local postConfig
	if page.requestContentType == sduiApiStorePostConfigContentType.Proto then
		postConfig = { contentType = sduiApiStorePostConfigContentType.Proto, protoMessage = protoMessage, body = body }
	else
		postConfig = { contentType = sduiApiStorePostConfigContentType.Json, body = protoMessage.jsonEncode(body) }
	end

	local function readInputData(input, p: string) -- 3 equivalent calls inferred from this helper
		local kind = input and input.input_data and input.input_data.kind
		return if kind and kind.type == p then kind.value else nil
	end

	local function readExperiencesPageToken(p) -- 2 equivalent calls inferred from this helper
		local inputData = readInputData(p and p.page_entries[1], "group_overview_pane") -- inferred equivalent call
		local inputData2 = readInputData(inputData and inputData.entry_map.groupExperiences, "group_experiences") -- inferred equivalent call
		local next_page_token = inputData2 and inputData2.carousel and inputData2.carousel.next_page_token
		return if next_page_token and next_page_token ~= "" then next_page_token else nil
	end

	local function readNextMembersPage(p) -- 2 equivalent calls inferred from this helper
		local inputData = readInputData(p and p.page_entries[1], "group_members") -- inferred equivalent call
		local next_cursor = inputData and inputData.next_cursor
		if next_cursor == nil or next_cursor == "" then
			return nil, nil
		end
		return next_cursor, inputData and inputData.selected_role_set_id
	end

	local function buildPageBody(data2) -- 1 equivalent call inferred from this helper
		local clone = table.clone(state)
		clone.cached_roblox_component_to_template_id = SduiSharedUtilities.getSduiTemplateStore().getCachedRobloxComponentToTemplateId(data.surfaceKey)
		if data2 then
			clone.cursor = data2.cursor
			clone.role_set_id = data2.role_set_id or clone.role_set_id
			clone.experiences_page_token = data2.experiences_page_token
		end
		local object = protoMessage.new(clone)
		if page.requestContentType == sduiApiStorePostConfigContentType.Proto then
			return object
		end
		return (protoMessage.jsonEncode(object))
	end

	local pagesExperiences = FFlagEnableGroupOverviewPane and page.pagesExperiences
	return SduiSharedUtilities.getSduiApiStore().fetchIfNeeded({
		responseType = SduiSharedUtilities.SduiResponseType.Protobuf,
		url = data.url,
		surfaceKey = data.surfaceKey,
		configKey = data.configKey,
		loadTimer = loadTimer,
		apiProto = group[`{page.protoMessage}Response`],
		postConfig = postConfig,
		enableTemplateCache = true,
		allowNoConfigsBuilt = page.allowNoConfigsBuilt,

		cacheSingleEntryWithIdentifier = page.cacheSingleEntryWithIdentifier,
		recoverFromError = if page.keepsSavedPage then functions else nil,

		replaceOnFetch = page.replacesSavedEntries,
		clearOnEmptyResponse = page.clearsSavedPageWhenEmpty,
		staleTimeSec = staleTimeSec,
		buildNextPageUrl = if page.pagesMembers
			then function(p)
				if readNextMembersPage(p) then -- inferred equivalent call
					return data.url
				end
				return nil
			end
			elseif pagesExperiences then function(p)
				if readExperiencesPageToken(p) then -- inferred equivalent call
					return data.url
				end
				return nil
			end
			else nil,

		buildNextPagePostBody = if page.pagesMembers
			then function(p)
				local cursor, role_set_id = readNextMembersPage(p) -- inferred equivalent call
				if cursor then
					return buildPageBody({ cursor = cursor, role_set_id = role_set_id or data.roleSetId })
				end
				return nil
			end
			elseif pagesExperiences then function(p)
				local experiences_page_token = readExperiencesPageToken(p) -- inferred equivalent call
				if experiences_page_token then
					return buildPageBody({ experiences_page_token = experiences_page_token })
				end
				return nil
			end
			else nil,

		buildRefreshUrl = if pagesExperiences
			then function()
				return data.url
			end
			else nil,

		buildRefreshPostBody = if pagesExperiences
			then function()
				return buildPageBody() -- inferred equivalent call
			end
			else nil,
	}, flag)
end

return fetchGroupSduiPage