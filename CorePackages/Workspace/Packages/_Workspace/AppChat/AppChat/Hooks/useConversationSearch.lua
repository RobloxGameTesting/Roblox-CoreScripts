local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local GetConversationSearchDataHydration = require(AppChat.Stores.GetConversationSearchDataHydration)

local v = { query = "", items = {}, status = "Idle", nextCursor = nil }
local options = { query = "", pages = {} }

local function normalizeQuery(text: string?, flag: boolean)
	if not flag or text == nil then
		return ""
	end

	local text2 = string.match(text, "^%s*(.-)%s*$") or ""
	local v = utf8.len(text2) or #text2
	if v < 1 then
		return ""
	end

	if v > 200 then
		local result = utf8.offset(text2, 201)
		if result ~= nil then
			return string.sub(text2, 1, result - 1)
		end
	end

	return text2
end

local function useConversationSearch(text: string?, flag: boolean?, p: string?)
	local conversationSearchDataHydration = GetConversationSearchDataHydration(false)
	local conversationStore = GetConversationStore(false)
	local query = normalizeQuery(text, flag ~= false)

	local state, setState = React.useState("")

	React.useEffect(function()
		if query == "" then
			setState("")
			return
		end

		local thread = task.delay(0.15, function()
			setState(query)
		end)

		return function()
			task.cancel(thread)
		end
	end, { query })

	local state2, setState2 = React.useState(options)
	local current = SignalsReact.useSignalState(conversationSearchDataHydration.getInvalidationGeneration)

	React.useEffect(function()
		if state == "" then
			setState2(options)
			return
		end

		local page = conversationSearchDataHydration.fetchPage(state, nil, p)
		if page == nil then
			setState2({ query = state, pages = {} })
			return
		end

		setState2({ query = state, pages = { { result = page } } })
	end, { state, conversationSearchDataHydration, p })

	local ref = React.useRef(current)
	React.useEffect(function()
		if ref.current == current then
			return
		end
		ref.current = current
		for _, page in state2.pages do
			conversationSearchDataHydration.fetchPage(state2.query, page.cursor, p)
		end
	end, { state2, conversationSearchDataHydration, current, p })

	local loadNext = React.useCallback(function()
		local pages = state2.pages
		local page = pages[#pages]
		if page == nil then
			return
		end
		if page.result.status(false) ~= "Ready" then
			return
		end

		local data = page.result.data(false)
		local nextCursor = if data ~= nil then data.nextCursor else nil
		if nextCursor == nil then
			return
		end

		local page2 = conversationSearchDataHydration.fetchPage(state2.query, nextCursor, p)
		if page2 == nil then
			return
		end

		setState2(function(p)
			if p.query ~= state2.query then
				return p
			end
			local clone = table.clone(p.pages)
			table.insert(clone, { result = page2, cursor = nextCursor })
			return { query = p.query, pages = clone }
		end)
	end, { state2, conversationSearchDataHydration, p })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local function collectItems(pages)
				local matchedConversationIds = {}
				local matchedConversationIdSet = {}
				for _, page in pages do
					local data = page.result.data(p)
					if data ~= nil and data.matchedConversationIds ~= nil then
						for _, matchedConversationId in data.matchedConversationIds do
							if not matchedConversationIdSet[matchedConversationId] then
								matchedConversationIdSet[matchedConversationId] = true
								table.insert(matchedConversationIds, matchedConversationId)
							end
						end
					end
				end

				local conversations = {}
				for _, matchedConversationId in matchedConversationIds do
					local conversation = conversationStore.getConversation(matchedConversationId, p)
					if conversation ~= nil then
						table.insert(conversations, conversation)
					end
				end
				return conversations
			end

			local pages = state2.pages
			if state2.query == "" or #pages == 0 then
				return v
			end

			local page = pages[#pages]
			local data = page.result.data(p)
			return {
				query = state2.query,
				items = collectItems(pages),
				status = page.result.status(p),
				nextCursor = if data ~= nil then data.nextCursor else nil,
			}
		end)
	end, { state2, conversationStore })

	local signalState = SignalsReact.useSignalState(computed)

	return {
		items = signalState.items,
		status = signalState.status,
		isActive = query ~= "",
		debouncedQuery = state,
		isFetching = signalState.status == "NotReady",

		isAwaitingResults = query ~= ""
			and (signalState.query ~= query or signalState.status == "NotReady" or signalState.status == "Idle"),
		hasError = signalState.status == "Failed",
		hasSearched = signalState.query ~= "",
		nextCursor = signalState.nextCursor,
		loadNext = loadNext,
	}
end

return useConversationSearch