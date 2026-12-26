local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local Navigation = require(parent.Navigation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local AppAttention = require(parent.AppAttention)
local GetAppAttentionStore = require(parent.AppAttention.GetAppAttentionStore)
local GroupSidebarContext = require(Groups.Contexts.GroupSidebarContext)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local useGroupSidebarAnalytics = require(Groups.Hooks.useGroupSidebarAnalytics)

local computed = Signals.createComputed(function()
	return true
end)

local function useGroupSidebarPageAnalytics(loaded: boolean)
	local groupSidebar = React.useContext(GroupSidebarContext)
	assert(groupSidebar, "Community sidebar analytics requires its page provider")

	local current = useGroupSidebarAnalytics()
	local ref = React.useRef(current)
	ref.current = current
	local groupsWrapperContext = useGroupsWrapperContext()
	local onTop = SignalsReact.useSignalState(groupsWrapperContext.getIsFocused or computed)

	local focused = Navigation.useEarlyIsFocused() == true

	local ref2 = React.useRef({ onTop = onTop, focused = focused, loaded = loaded })
	ref2.current.onTop = onTop
	ref2.current.focused = focused
	ref2.current.loaded = loaded

	local callback = React.useCallback(function()
		local current = ref2.current
		local onTop = not GetAppAttentionStore(false).getIsAway(false) and current.onTop
		if onTop then
			ref.current.sessionStarted()
		else
			ref.current.sessionEnded()
		end
		local loaded = onTop and current.focused and current.loaded
		groupSidebar.setPageActive(loaded)
		if loaded then
			ref.current.pageShown()
		end
	end, { groupSidebar })

	React.useEffect(function()
		local current = ref.current
		return function()
			groupSidebar.setPageActive(false)
			current.sessionEnded()
		end
	end, { groupSidebar })
	React.useEffect(callback, { onTop, focused, loaded, callback })

	React.useEffect(function()
		return AppAttention.observeAway(GetAppAttentionStore(false).getIsAway, {
			onLeave = callback,
			onReturn = callback,
		})
	end, { callback })
end

return useGroupSidebarPageAnalytics