local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local GetSearchResultsPageRequest = {}
GetSearchResultsPageRequest.__index = GetSearchResultsPageRequest

function GetSearchResultsPageRequest.new(data)
	return setmetatable({
		search_query = (data == nil or data.search_query == nil) and "" or data.search_query,
		session_id = (data == nil or data.session_id == nil) and "" or data.session_id,
		vertical_type = if data == nil or data.vertical_type == nil
			then assert(v.SearchResultsPageVerticalType.fromNumber(0), "Enum has no 0 default")
			else data.vertical_type,
		global_session_id = (data == nil or data.global_session_id == nil) and "" or data.global_session_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		guided_search_context =
			if data == nil or data.guided_search_context == nil then nil else data.guided_search_context,
	}, GetSearchResultsPageRequest)
end

function GetSearchResultsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.search_query ~= nil and self.search_query ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.search_query)
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.session_id)
	end

	if
		self.vertical_type ~= nil
		and (
			self.vertical_type ~= nil and self.vertical_type ~= 0
			or self.vertical_type ~= v.SearchResultsPageVerticalType.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			v.SearchResultsPageVerticalType.toNumber(self.vertical_type)
		)
	end

	if self.global_session_id ~= nil and self.global_session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.global_session_id)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.guided_search_context ~= nil then
		local buf = self.guided_search_context:encode()
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetSearchResultsPageRequest.decode(buf: buffer)
	local getSearchResultsPageRequest = GetSearchResultsPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				getSearchResultsPageRequest.vertical_type = v.SearchResultsPageVerticalType.fromNumber(varIntI32)
					or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageRequest.search_query = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageRequest.session_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageRequest.global_session_id = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageRequest.guided_search_context = v.GuidedSearchContext.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return getSearchResultsPageRequest
end

function GetSearchResultsPageRequest:jsonEncode()
	local v2 = {}

	if self.search_query ~= nil and self.search_query ~= "" then
		v2.searchQuery = self.search_query
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		v2.sessionId = self.session_id
	end

	if
		self.vertical_type ~= nil
		and (
			self.vertical_type ~= nil and self.vertical_type ~= 0
			or self.vertical_type ~= v.SearchResultsPageVerticalType.fromNumber(0)
		)
	then
		if typeof(self.vertical_type) == "number" then
			v2.verticalType = self.vertical_type
		else
			v2.verticalType = v.SearchResultsPageVerticalType.toNumber(self.vertical_type)
		end
	end

	if self.global_session_id ~= nil and self.global_session_id ~= "" then
		v2.globalSessionId = self.global_session_id
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	if self.guided_search_context ~= nil then
		v2.guidedSearchContext = self.guided_search_context:jsonEncode()
	end

	return v2
end

function GetSearchResultsPageRequest:jsonDecode()
	local getSearchResultsPageRequest = GetSearchResultsPageRequest.new()

	if self.search_query ~= nil then
		getSearchResultsPageRequest.search_query = self.search_query
	end

	if self.searchQuery ~= nil then
		getSearchResultsPageRequest.search_query = self.searchQuery
	end

	if self.session_id ~= nil then
		getSearchResultsPageRequest.session_id = self.session_id
	end

	if self.sessionId ~= nil then
		getSearchResultsPageRequest.session_id = self.sessionId
	end

	if self.vertical_type ~= nil then
		if typeof(self.vertical_type) == "number" then
			getSearchResultsPageRequest.vertical_type = v.SearchResultsPageVerticalType.fromNumber(self.vertical_type)
				or self.vertical_type
		else
			getSearchResultsPageRequest.vertical_type = v.SearchResultsPageVerticalType.fromName(self.vertical_type)
				or self.vertical_type
		end
	end

	if self.verticalType ~= nil then
		if typeof(self.verticalType) == "number" then
			getSearchResultsPageRequest.vertical_type = v.SearchResultsPageVerticalType.fromNumber(self.verticalType)
				or self.verticalType
		else
			getSearchResultsPageRequest.vertical_type = v.SearchResultsPageVerticalType.fromName(self.verticalType)
				or self.verticalType
		end
	end

	if self.global_session_id ~= nil then
		getSearchResultsPageRequest.global_session_id = self.global_session_id
	end

	if self.globalSessionId ~= nil then
		getSearchResultsPageRequest.global_session_id = self.globalSessionId
	end

	if self.client_capabilities ~= nil then
		getSearchResultsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		getSearchResultsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.guided_search_context ~= nil then
		getSearchResultsPageRequest.guided_search_context = v.GuidedSearchContext.jsonDecode(self.guided_search_context)
	end

	if self.guidedSearchContext ~= nil then
		getSearchResultsPageRequest.guided_search_context = v.GuidedSearchContext.jsonDecode(self.guidedSearchContext)
	end

	return getSearchResultsPageRequest
end

GetSearchResultsPageRequest.descriptor = {
	name = "GetSearchResultsPageRequest",
	fullName = "roblox.apppageplatform.search.v1beta1.GetSearchResultsPageRequest",
}

v.GetSearchResultsPageRequest = GetSearchResultsPageRequest

typeRegistry.default:register(v.GetSearchResultsPageRequest)

local GuidedSearchContext = {}
GuidedSearchContext.__index = GuidedSearchContext

function GuidedSearchContext.new(p)
	return setmetatable({
		selected_option = (p == nil or p.selected_option == nil) and "" or p.selected_option,
		suggestions = if p == nil or p.suggestions == nil then {} else p.suggestions,
	}, GuidedSearchContext)
end

function GuidedSearchContext:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.selected_option ~= nil and self.selected_option ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.selected_option)
	end

	if self.suggestions ~= nil and #self.suggestions > 0 then
		for _, suggestion in self.suggestions do
			local buf = suggestion:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GuidedSearchContext.decode(buf: buffer)
	local guidedSearchContext = GuidedSearchContext.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				guidedSearchContext.selected_option = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(guidedSearchContext.suggestions, v.GuidedSearchSuggestion.decode(buf2))
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return guidedSearchContext
end

function GuidedSearchContext:jsonEncode()
	local v2 = {}

	if self.selected_option ~= nil and self.selected_option ~= "" then
		v2.selectedOption = self.selected_option
	end

	if self.suggestions ~= nil and #self.suggestions > 0 then
		local suggestions = {}
		for _, suggestion in self.suggestions do
			table.insert(suggestions, suggestion:jsonEncode())
		end
		v2.suggestions = suggestions
	end

	return v2
end

function GuidedSearchContext:jsonDecode()
	local guidedSearchContext = GuidedSearchContext.new()

	if self.selected_option ~= nil then
		guidedSearchContext.selected_option = self.selected_option
	end

	if self.selectedOption ~= nil then
		guidedSearchContext.selected_option = self.selectedOption
	end

	if self.suggestions ~= nil then
		local suggestions = {}
		for _, suggestion in self.suggestions do
			table.insert(suggestions, v.GuidedSearchSuggestion.jsonDecode(suggestion))
		end

		guidedSearchContext.suggestions = suggestions
	end

	return guidedSearchContext
end

GuidedSearchContext.descriptor = {
	name = "GuidedSearchContext",
	fullName = "roblox.apppageplatform.search.v1beta1.GuidedSearchContext",
}

v.GuidedSearchContext = GuidedSearchContext

typeRegistry.default:register(v.GuidedSearchContext)

local GuidedSearchSuggestion = {}
GuidedSearchSuggestion.__index = GuidedSearchSuggestion

function GuidedSearchSuggestion.new(p)
	return setmetatable({
		id = (p == nil or p.id == nil) and "" or p.id,
		query = (p == nil or p.query == nil) and "" or p.query,
	}, GuidedSearchSuggestion)
end

function GuidedSearchSuggestion:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.query ~= nil and self.query ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.query)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GuidedSearchSuggestion.decode(buf: buffer)
	local guidedSearchSuggestion = GuidedSearchSuggestion.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				guidedSearchSuggestion.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				guidedSearchSuggestion.query = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return guidedSearchSuggestion
end

function GuidedSearchSuggestion:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.query ~= nil and self.query ~= "" then
		v2.query = self.query
	end

	return v2
end

function GuidedSearchSuggestion:jsonDecode()
	local guidedSearchSuggestion = GuidedSearchSuggestion.new()

	if self.id ~= nil then
		guidedSearchSuggestion.id = self.id
	end

	if self.query ~= nil then
		guidedSearchSuggestion.query = self.query
	end

	return guidedSearchSuggestion
end

GuidedSearchSuggestion.descriptor = {
	name = "GuidedSearchSuggestion",
	fullName = "roblox.apppageplatform.search.v1beta1.GuidedSearchSuggestion",
}

v.GuidedSearchSuggestion = GuidedSearchSuggestion

typeRegistry.default:register(v.GuidedSearchSuggestion)

local GetSearchResultsPageResponse = {}
GetSearchResultsPageResponse.__index = GetSearchResultsPageResponse

function GetSearchResultsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GetSearchResultsPageResponse)
end

function GetSearchResultsPageResponse:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_entries ~= nil and #self.page_entries > 0 then
		for _, page_entry in self.page_entries do
			local buf = page_entry:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.hydration_data ~= nil then
		local buf = self.hydration_data:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		for k, template in self.templates do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local templateBuf = template:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, templateBuf, buffer.len(templateBuf))
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		for k, localized_literal in self.localized_literals do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, localized_literal)
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetSearchResultsPageResponse.decode(buf: buffer)
	local getSearchResultsPageResponse = GetSearchResultsPageResponse.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					getSearchResultsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetSearchResultsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				getSearchResultsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetSearchResultsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				getSearchResultsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return getSearchResultsPageResponse
end

function GetSearchResultsPageResponse:jsonEncode()
	local v2 = {}

	if self.page_entries ~= nil and #self.page_entries > 0 then
		local pageEntries = {}
		for _, page_entry in self.page_entries do
			table.insert(pageEntries, page_entry:jsonEncode())
		end
		v2.pageEntries = pageEntries
	end

	if self.hydration_data ~= nil then
		v2.hydrationData = self.hydration_data:jsonEncode()
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template:jsonEncode()
		end
		v2.templates = templates
	end

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		local localizedLiterals = {}
		for k, localized_literal in self.localized_literals do
			localizedLiterals[k] = localized_literal
		end
		v2.localizedLiterals = localizedLiterals
	end

	return v2
end

function GetSearchResultsPageResponse:jsonDecode()
	local getSearchResultsPageResponse = GetSearchResultsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		getSearchResultsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		getSearchResultsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		getSearchResultsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		getSearchResultsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		getSearchResultsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		getSearchResultsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		getSearchResultsPageResponse.localized_literals = localized_literals
	end

	return getSearchResultsPageResponse
end

GetSearchResultsPageResponse.descriptor = {
	name = "GetSearchResultsPageResponse",
	fullName = "roblox.apppageplatform.search.v1beta1.GetSearchResultsPageResponse",
}

v.GetSearchResultsPageResponse = GetSearchResultsPageResponse

typeRegistry.default:register(v.GetSearchResultsPageResponse)

local GetSearchResultsPageResponse_TemplatesEntry = {}
GetSearchResultsPageResponse_TemplatesEntry.__index = GetSearchResultsPageResponse_TemplatesEntry

function GetSearchResultsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GetSearchResultsPageResponse_TemplatesEntry)
end

function GetSearchResultsPageResponse_TemplatesEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetSearchResultsPageResponse_TemplatesEntry.decode(buf: buffer)
	local getSearchResultsPageResponse_TemplatesEntry = GetSearchResultsPageResponse_TemplatesEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return getSearchResultsPageResponse_TemplatesEntry
end

function GetSearchResultsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GetSearchResultsPageResponse_TemplatesEntry:jsonDecode()
	local getSearchResultsPageResponse_TemplatesEntry = GetSearchResultsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		getSearchResultsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		getSearchResultsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return getSearchResultsPageResponse_TemplatesEntry
end

GetSearchResultsPageResponse_TemplatesEntry.descriptor = {
	name = "GetSearchResultsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.search.v1beta1.TemplatesEntry",
}

v.GetSearchResultsPageResponse_TemplatesEntry = GetSearchResultsPageResponse_TemplatesEntry

typeRegistry.default:register(v.GetSearchResultsPageResponse_TemplatesEntry)

local GetSearchResultsPageResponse_LocalizedLiteralsEntry = {}
GetSearchResultsPageResponse_LocalizedLiteralsEntry.__index = GetSearchResultsPageResponse_LocalizedLiteralsEntry

function GetSearchResultsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetSearchResultsPageResponse_LocalizedLiteralsEntry)
end

function GetSearchResultsPageResponse_LocalizedLiteralsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetSearchResultsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local getSearchResultsPageResponse_LocalizedLiteralsEntry = GetSearchResultsPageResponse_LocalizedLiteralsEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchResultsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return getSearchResultsPageResponse_LocalizedLiteralsEntry
end

function GetSearchResultsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetSearchResultsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local getSearchResultsPageResponse_LocalizedLiteralsEntry = GetSearchResultsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		getSearchResultsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		getSearchResultsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return getSearchResultsPageResponse_LocalizedLiteralsEntry
end

GetSearchResultsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GetSearchResultsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.search.v1beta1.LocalizedLiteralsEntry",
}

v.GetSearchResultsPageResponse_LocalizedLiteralsEntry = GetSearchResultsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GetSearchResultsPageResponse_LocalizedLiteralsEntry)

v.SearchResultsPageVerticalType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_INVALID"
		elseif value == 1 then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_BLENDED"
		elseif value == 2 then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_GAME"
		elseif value == 3 then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_USER"
		end
		return nil
	end,

	toNumber = function(vertical_type)
		if vertical_type == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_INVALID" then
			return 0
		elseif vertical_type == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_BLENDED" then
			return 1
		elseif vertical_type == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_GAME" then
			return 2
		elseif vertical_type == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_USER" then
			return 3
		end
		return vertical_type
	end,

	fromName = function(kind: string): string?
		if kind == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_INVALID" then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_INVALID"
		elseif kind == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_BLENDED" then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_BLENDED"
		elseif kind == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_GAME" then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_GAME"
		elseif kind == "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_USER" then
			return "SEARCH_RESULTS_PAGE_VERTICAL_TYPE_USER"
		end
		return nil
	end,
}

return {
	GetSearchResultsPageRequest = v.GetSearchResultsPageRequest,
	GuidedSearchContext = v.GuidedSearchContext,
	GuidedSearchSuggestion = v.GuidedSearchSuggestion,
	GetSearchResultsPageResponse = v.GetSearchResultsPageResponse,
	SearchResultsPageVerticalType = v.SearchResultsPageVerticalType,
}