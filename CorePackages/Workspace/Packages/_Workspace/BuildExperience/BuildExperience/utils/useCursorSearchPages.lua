local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local Promise = require(parent.Promise)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local UniverseSearch = require(parent.DataHydration.UniverseSearch)

local DataStatus = DataHydration.DataStatus
local useSignalState = SignalsReact.useSignalState

local v = {}

local function keyForSources(sources): string? -- 1 equivalent call inferred from this helper
	if sources == nil then
		return nil
	end

	local list = table.create(#sources)
	for k, source in sources do
		list[k] = source.key
	end
	return table.concat(list, ";")
end

local function firstPages(sources)
	local result = {}
	local sources2 = sources or {}
	for sourceIndex in sources2 do
		table.insert(result, {
			sourceIndex = sourceIndex,
			cursor = "",
		})
	end
	return result
end

local function isPageRequested(pages, p): boolean -- 2 equivalent calls inferred from this helper
	for _, page in pages do
		if page.sourceIndex == p.sourceIndex and page.cursor == p.cursor then
			return true
		end
	end
	return false
end

local function paramsForPage(source, cursor: string) -- 3 equivalent calls inferred from this helper
	local clone = table.clone(source.params)
	clone.cursor = if cursor ~= "" then cursor else nil
	return clone
end

local function refreshFirstPages(searchStore, sources)
	local list = table.create(#sources)
	for _, source in sources do
		table.insert(list, searchStore.refreshSearch(paramsForPage(source, ""))) -- inferred equivalent call
	end
	return Promise.all(list)
end

local function ignorePromiseRejection() end

local function useCursorSearchPages(p)
	local searchStore = p.searchStore
	local sources = p.sources
	local keyForSources2 = keyForSources(sources) -- inferred equivalent call
	local state, setState = React.useState({
		sourcesKey = keyForSources2,
		pages = firstPages(sources),
	})

	local currentState = state
	if state.sourcesKey ~= keyForSources2 then
		currentState = {
			sourcesKey = keyForSources2,
			pages = firstPages(sources),
		}
		setState(currentState)
	end

	local searches = React.useMemo(function()
		local searches = {}
		if sources ~= nil then
			for _, page in currentState.pages do
				local clone = paramsForPage(sources[page.sourceIndex], page.cursor) -- inferred equivalent call
				table.insert(searches, (searchStore.getSearch(clone)))
			end
		end
		return searches
	end, { currentState, searchStore, sources })

	local ref = React.useRef({ sources = sources, sourcesKey = keyForSources2 })
	ref.current = { sources = sources, sourcesKey = keyForSources2 }

	local ref2 = React.useRef(keyForSources2)

	local ref3 = React.useRef(nil)

	React.useEffect(function()
		local sources = ref.current.sources
		if sources == nil then
			ref2.current = nil
			return
		end
		if ref2.current == keyForSources2 then
			return
		end

		ref2.current = keyForSources2

		local current = { sourcesKey = keyForSources2, load = refreshFirstPages(searchStore, sources) }
		ref3.current = current

		current.load:catch(ignorePromiseRejection):finally(function()
			if ref3.current == current then
				ref3.current = nil
			end
		end)
	end, { searchStore, keyForSources2 })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local pages = currentState.pages
			local idSet = {}
			local valuesByKey = {}
			local sources2 = sources or {}
			for k, _ in sources2 do
				valuesByKey[k] = {
					items = {},
					seen = {},
					lastResponse = nil,
					lastPageIndex = nil,
					newItemCount = 0,
				}
			end
			local isLoadingMore = false
			local failedPage
			local status = if #pages == 0 then DataStatus.Ready else DataStatus.NotReady
			local count = 0

			for lastPageIndex, search in searches do
				local page = pages[lastPageIndex]
				local status2 = search.status(p)
				local flag = page.cursor == ""
				if status2 == DataStatus.NotReady then
					isLoadingMore = isLoadingMore or not flag
				elseif status2 == DataStatus.Failed then
					if flag then
						status = DataStatus.Failed
					else
						failedPage = page
					end
				elseif flag then
					count += 1
				end

				local lastResponse = search.data(p)
				if lastResponse == nil then
					continue
				end

				local value = valuesByKey[page.sourceIndex]
				value.lastResponse = lastResponse
				value.lastPageIndex = lastPageIndex

				local newItemCount = 0
				for _, item in lastResponse.data or v do
					if not value.seen[item.id] then
						value.seen[item.id] = true
						newItemCount += 1
					end
					if not idSet[item.id] then
						idSet[item.id] = true
						table.insert(value.items, item)
					end
				end
				value.newItemCount = newItemCount
			end
			if status ~= DataStatus.Failed and #pages > 0 and count == #(sources or {}) then
				status = DataStatus.Ready
			end

			local items = {}
			local nextPage
			for sourceIndex, value in valuesByKey do
				for _, item in value.items do
					table.insert(items, item)
				end

				local lastPageIndex = value.lastPageIndex
				local lastResponse = value.lastResponse
				local nextCursor = if lastResponse ~= nil then lastResponse.nextCursor else nil
				if
					nextPage == nil
					and lastPageIndex ~= nil
					and searches[lastPageIndex].status(p) == DataStatus.Ready
					and nextCursor ~= nil
					and nextCursor ~= ""
					and value.newItemCount > 0
					and not isPageRequested(pages, { sourceIndex = sourceIndex, cursor = nextCursor }) -- inferred equivalent call
				then
					nextPage = {
						sourceIndex = sourceIndex,
						cursor = nextCursor,
					}
				end
			end

			return {
				sourcesKey = currentState.sourcesKey,
				items = items,
				status = status,
				nextPage = nextPage,
				isLoadingMore = isLoadingMore,
				failedPage = failedPage,
			}
		end)
	end, { searches, currentState, sources })

	local signalState = useSignalState(computed)

	local flag = sources ~= nil and signalState.sourcesKey ~= keyForSources2

	local ref4 = React.useRef({})

	local loadMore = React.useCallback(function()
		if sources == nil or flag or ref.current.sourcesKey ~= keyForSources2 then
			return
		end

		local function loadPage(page)
			local text = `{page.sourceIndex}|{page.cursor}|{keyForSources2}`
			if ref4.current[text] then
				return
			end
			ref4.current[text] = true

			local clone = paramsForPage(sources[page.sourceIndex], page.cursor) -- inferred equivalent call
			searchStore.getSearch(clone)
			searchStore.refreshSearch(clone):catch(ignorePromiseRejection):finally(function()
				ref4.current[text] = nil
			end)
		end

		local failedPage = signalState.failedPage
		if failedPage ~= nil then
			loadPage(failedPage)
			return
		end

		local nextPage = signalState.nextPage
		if signalState.isLoadingMore or nextPage == nil then
			return
		end

		loadPage(nextPage)
		setState(function(p)
			if p.sourcesKey ~= keyForSources2 or isPageRequested(p.pages, nextPage) then -- inferred equivalent call
				return p
			end
			local clone = table.clone(p.pages)
			table.insert(clone, nextPage)
			return {
				sourcesKey = keyForSources2,
				pages = clone,
			}
		end)
	end, { flag, signalState, searchStore, sources, keyForSources2 })

	local refresh = React.useCallback(function()
		local current = ref.current
		local sources = current.sources
		if sources == nil then
			return Promise.resolve()
		end

		setState({
			sourcesKey = current.sourcesKey,
			pages = firstPages(sources),
		})

		local refCurrent = ref3.current
		if refCurrent ~= nil and refCurrent.sourcesKey == current.sourcesKey then
			return refCurrent.load
		end

		return refreshFirstPages(searchStore, sources)
	end, { searchStore })

	return {
		items = if flag then v else signalState.items,
		status = if sources == nil then DataStatus.NotReady elseif flag then DataStatus.NotReady else signalState.status,
		isLoadingMore = signalState.isLoadingMore,
		failedLoadMore = signalState.failedPage ~= nil,
		refresh = refresh,
		loadMore = loadMore,
	}
end

return useCursorSearchPages