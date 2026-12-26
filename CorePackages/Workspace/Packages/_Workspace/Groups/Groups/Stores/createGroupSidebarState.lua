local HttpService = game:GetService("HttpService")
local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local Signals = require(parent.Signals)
local foldSearchText = require(Groups.Common.foldSearchText)

local function createGroupSidebarState(groupId: string?, p, p2: string?, enterFrom: string?)
	local sidebarChangeCounts = require(Groups.Common.sidebarChangeCounts)
	local function overview(groupId: string?) -- 2 equivalent calls inferred from this helper
		return if groupId then { groupId = groupId, section = "overview" } else nil
	end

	local signal, fn = Signals.createSignal(overview(groupId)) -- inferred equivalent call
	local function selectedGroupId(p)
		local result = signal(p)
		return if result then result.groupId else nil
	end
	local signal2, fn2 = Signals.createSignal("")
	local signal3, setSearchVisible = Signals.createSignal(false)
	local signal4, fn3 = Signals.createSignal("")

	local signal5, fn4 = Signals.createSignal(if p then table.clone(p) else {})
	local signal6, setScrollPosition = Signals.createSignal(Vector2.zero)
	local signal7, fn5 = Signals.createSignal({})

	local signal8, fn6 = Signals.createSignal(p2)
	local sectionFrames = {}
	local thread

	local sessionId = HttpService:GenerateGUID(false)

	local now
	local flag = false

	local dict = {}
	local flag2 = false
	local signal9, setPageActive = Signals.createSignal(false)

	local function cancelSearch() -- 1 equivalent call inferred from this helper
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end

	local function applyQuery(p: string) -- 2 equivalent calls inferred from this helper
		if p ~= signal4(false) then
			fn3(p)
		end
	end

	return {
		activeDestination = signal,
		selectedGroupId = selectedGroupId,
		selectGroup = function(groupId: string?)
			fn(overview(groupId)) -- inferred equivalent call
		end,
		searchText = signal2,
		searchVisible = signal3,
		setSearchVisible = setSearchVisible,
		query = signal4,
		expanded = signal5,
		hasEntryExpansion = p ~= nil,
		scrollPosition = signal6,
		setScrollPosition = setScrollPosition,
		revealTarget = signal8,
		reveal = function(p: string)
			fn6(p)
		end,
		clearReveal = function()
			fn6(nil)
		end,

		setSectionFrame = function(key: string, sectionFrame)
			sectionFrames[key] = sectionFrame
		end,
		getSectionFrame = function(key: string)
			return sectionFrames[key]
		end,
		isVisiting = function(key: string, p): boolean
			return signal7(p)[key] == true
		end,
		setVisitingGroups = function(items)
			local set = {}
			for _, item in items do
				set[item] = true
			end
			fn5(set)
		end,

		sectionRefreshCount = sidebarChangeCounts.getRefreshCount,
		refreshSections = sidebarChangeCounts.markRefreshed,

		missedRefresh = sidebarChangeCounts.missedRefresh,

		countForLoad = sidebarChangeCounts.countForLoad,
		markLoaded = sidebarChangeCounts.markLoaded,
		setExpanded = function(key: string, expanded: boolean)
			local clone = table.clone(signal5(false))
			clone[key] = expanded
			fn4(clone)
		end,
		setSearchText = function(searchText: string)
			cancelSearch() -- inferred equivalent call
			fn6(nil)
			fn2(searchText)
			if searchText == "" then
				applyQuery("") -- inferred equivalent call
			else
				thread = task.delay(0.4, function()
					thread = nil
					applyQuery(foldSearchText(searchText)) -- inferred equivalent call
				end)
			end
		end,

		pageActive = signal9,
		setPageActive = setPageActive,
		sessionId = function()
			return sessionId
		end,

		startSession = function()
			if now ~= nil then
				return nil
			end
			if flag then
				sessionId = HttpService:GenerateGUID(false)
			end
			flag = true
			now = os.clock()
			flag2 = false
			return { sessionId = sessionId, enterFrom = enterFrom }
		end,

		exposePage = function(): boolean
			if now == nil or flag2 then
				return false
			end
			flag2 = true
			return true
		end,

		endSession = function()
			local startTime = now
			if startTime == nil then
				return nil
			end
			now = nil
			return { sessionId = sessionId, sessionDuration = math.round((os.clock() - startTime) * 1000) }
		end,

		registerRowImpression = function(key: string, p: string)
			dict[key] = p
			return function()
				if dict[key] == p then
					dict[key] = nil
				end
			end
		end,
		rowImpressionId = function(key: string)
			return dict[key]
		end,
		dispose = cancelSearch,
	}
end

return createGroupSidebarState